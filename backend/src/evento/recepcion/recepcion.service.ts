import { createHash } from 'node:crypto';
import { isDeepStrictEqual } from 'node:util';
import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  Inject,
  Injectable,
  Logger,
  ServiceUnavailableException,
} from '@nestjs/common';
import { Prisma, type RecepcionEvento } from '@backend/generated/prisma/client';
import {
  AccionHistorialEvento,
  AnomaliaEventoSucursal,
  EstadoEventoSucursal,
  EstadoRecepcionEvento,
  TipoEventoSucursal,
} from '@backend/generated/prisma/enums';
import db from '@backend/libs/db';
import { estadosEventosAbiertos } from '@src/sucursal/eventos-abiertos';
import { EventosGateway } from '@src/websocket/eventos.gateway';
import type { EventoNormalizadoDto } from './recepcion.dto';
import { normalizarNumero, vincularSenal } from './vinculacion';

export interface ResultadoRecepcion {
  recepcionId: number;
  eventoId: number | null;
  estado: EstadoRecepcionEvento;
  error: string | null;
  reintento: boolean;
}

interface Procesamiento {
  estado: EstadoRecepcionEvento;
  eventoSucursalId?: number;
  eventoCreadoId?: number;
  claveDeduplicacion?: string;
  error?: string;
}

type ContextoEvento = { sucursalId: number; zonaParticionId: number };
const ventanaReenvioMs = 5000;

function accionEsperada({
  formato,
  original,
}: EventoNormalizadoDto): EventoNormalizadoDto['accion'] {
  if (formato === 'SIA-DCS' && original.calificador === 'N') {
    if (original.codigo === 'BA') return 'activacion';
    if (original.codigo === 'BH') return 'restauracion';
  }
  if (formato === 'ADM-CID' && original.codigo === '130') {
    if (original.calificador === '1') return 'activacion';
    if (original.calificador === '3') return 'restauracion';
  }
  return null;
}

function validarCoherencia(datos: EventoNormalizadoDto) {
  const { formato, original } = datos;
  const accion = accionEsperada(datos);
  const tipo =
    formato === 'NULL' ? 'supervision' : accion ? 'intrusion' : 'desconocida';
  if (
    datos.cuenta !== original.cuenta.toUpperCase() ||
    datos.particion !== normalizarNumero(original.particion, 2) ||
    datos.zona !== (accion ? normalizarNumero(original.referencia, 3) : null) ||
    datos.tipoSenal !== tipo ||
    datos.accion !== accion ||
    (formato === 'NULL'
      ? original.contenido !== ''
      : original.contenido === '') ||
    (formato === 'NULL' &&
      [
        original.particion,
        original.referencia,
        original.codigo,
        original.calificador,
      ].some((campo) => campo !== null)) ||
    (datos.ocurrido !== null && original.marcaTiempo === null)
  ) {
    throw new BadRequestException(
      'La señal normalizada no coincide con sus campos originales.',
    );
  }
}

function presentar(
  recepcion: RecepcionEvento,
  reintento: boolean,
): ResultadoRecepcion {
  return {
    recepcionId: recepcion.id,
    eventoId: recepcion.eventoSucursalId,
    estado: recepcion.estado,
    error: recepcion.error,
    reintento,
  };
}

function claveEvento(datos: EventoNormalizadoDto): string {
  const identidad = datos.ocurrido
    ? datos.original.tramaHex.toLowerCase()
    : datos.idRecepcion;
  return createHash('sha256')
    .update(
      JSON.stringify([
        datos.origen,
        datos.ocurrido ? 'trama' : 'recepcion',
        identidad,
      ]),
    )
    .digest('hex');
}

function esObjeto(
  valor: Prisma.JsonValue | undefined,
): valor is Prisma.JsonObject {
  return (
    valor !== undefined &&
    valor !== null &&
    typeof valor === 'object' &&
    !Array.isArray(valor)
  );
}

@Injectable()
export class RecepcionService {
  private readonly logger = new Logger(RecepcionService.name);

  constructor(
    @Inject(EventosGateway) private readonly eventos: EventosGateway,
  ) {}

  async recibir(
    datos: EventoNormalizadoDto,
    origen: string,
  ): Promise<ResultadoRecepcion> {
    if (datos.origen !== origen)
      throw new ForbiddenException('Origen de servicio no autorizado.');
    validarCoherencia(datos);
    const contenido = {
      ...datos,
      original: { ...datos.original },
    } satisfies Prisma.InputJsonObject;

    // SERIALIZABLE protege la vinculación y la deduplicación incluso con recepciones concurrentes.
    for (let intento = 0; intento < 3; intento++) {
      let persistencia: {
        resultado: ResultadoRecepcion;
        eventoCreadoId: number | null;
      };
      try {
        persistencia = await db.$transaction(
          async (tx) => {
            const existente = await tx.recepcionEvento.findUnique({
              where: {
                origen_idRecepcionExterna: {
                  origen,
                  idRecepcionExterna: datos.idRecepcion,
                },
              },
            });
            if (existente) {
              if (!isDeepStrictEqual(existente.contenido, contenido)) {
                throw new ConflictException(
                  'El identificador de recepción ya fue utilizado para otra señal.',
                );
              }
              return {
                resultado: presentar(existente, true),
                eventoCreadoId: null,
              };
            }

            const ahora = new Date();
            const { eventoCreadoId, ...procesamiento } = await this.procesar(
              tx,
              datos,
              ahora,
            );
            const recepcion = await tx.recepcionEvento.create({
              data: {
                origen,
                idRecepcionExterna: datos.idRecepcion,
                codigoExterno: datos.original.codigo,
                contenido,
                ocurrido: datos.ocurrido ? new Date(datos.ocurrido) : null,
                recibido: ahora,
                procesado: ahora,
                ...procesamiento,
              },
            });
            return {
              resultado: presentar(recepcion, false),
              eventoCreadoId: eventoCreadoId ?? null,
            };
          },
          { isolationLevel: 'Serializable' },
        );
      } catch (error) {
        if (
          !(error instanceof Prisma.PrismaClientKnownRequestError) ||
          !['P2002', 'P2034'].includes(error.code)
        ) {
          throw error;
        }
        continue;
      }

      // El resultado del commit determina el ACK, independientemente de la entrega WebSocket.
      if (persistencia.eventoCreadoId !== null) {
        const id = persistencia.eventoCreadoId;
        void this.eventos.publicarEventoCreado(id).catch(() => {
          this.logger.warn(
            `No se pudo publicar el evento ${id} por WebSocket.`,
          );
        });
      }
      return persistencia.resultado;
    }
    throw new ServiceUnavailableException(
      'No se pudo confirmar la recepción. Intenta nuevamente con el mismo identificador.',
    );
  }

  private async procesar(
    tx: Prisma.TransactionClient,
    datos: EventoNormalizadoDto,
    ahora: Date,
  ): Promise<Procesamiento> {
    if (datos.tipoSenal === 'desconocida') {
      return {
        estado: EstadoRecepcionEvento.error,
        error: 'Código de señal no reconocido.',
      };
    }
    const vinculacion = await vincularSenal(tx, datos);
    if ('error' in vinculacion) {
      return { estado: EstadoRecepcionEvento.error, error: vinculacion.error };
    }
    if (vinculacion.zonaId === null)
      return { estado: EstadoRecepcionEvento.procesada };

    const contexto = {
      sucursalId: vinculacion.sucursalId,
      zonaParticionId: vinculacion.zonaId,
    };
    if (datos.accion === 'restauracion')
      return this.registrarRestauracion(tx, contexto);
    return this.registrarActivacion(tx, contexto, datos, ahora);
  }

  private async registrarRestauracion(
    tx: Prisma.TransactionClient,
    contexto: ContextoEvento,
  ): Promise<Procesamiento> {
    const eventos = await tx.eventoSucursal.findMany({
      where: {
        ...contexto,
        anomalia: AnomaliaEventoSucursal.intrusión,
        estado: { in: estadosEventosAbiertos },
      },
      select: { id: true, claveDeduplicacion: true },
      take: 2,
    });
    if (eventos.length > 1) {
      return {
        estado: EstadoRecepcionEvento.error,
        error: 'La restauración coincide con varios eventos abiertos.',
      };
    }
    const evento = eventos[0];
    return {
      estado: EstadoRecepcionEvento.procesada,
      eventoSucursalId: evento?.id,
      claveDeduplicacion: evento?.claveDeduplicacion,
    };
  }

  private async registrarActivacion(
    tx: Prisma.TransactionClient,
    contexto: ContextoEvento,
    datos: EventoNormalizadoDto,
    ahora: Date,
  ): Promise<Procesamiento> {
    const claveDeduplicacion = claveEvento(datos);
    const existente = await tx.eventoSucursal.findUnique({
      where: { claveDeduplicacion },
      select: { id: true },
    });
    if (existente) {
      return {
        estado: EstadoRecepcionEvento.duplicada,
        eventoSucursalId: existente.id,
        claveDeduplicacion,
      };
    }

    if (!datos.ocurrido) {
      const duplicada = await this.buscarReenvioSinMarcaTiempo(
        tx,
        contexto,
        datos,
        ahora,
      );
      if (duplicada) return duplicada;
    }

    const evento = await tx.eventoSucursal.create({
      data: {
        ...contexto,
        tipo: TipoEventoSucursal.alerta,
        anomalia: AnomaliaEventoSucursal.intrusión,
        estado: EstadoEventoSucursal.pendiente,
        claveDeduplicacion,
        creado: ahora,
        actualizado: ahora,
        historial: {
          create: {
            accion: AccionHistorialEvento.registrado,
            estado: EstadoEventoSucursal.pendiente,
            observacion: `Activación ${datos.formato} ${datos.original.codigo}. Regla inicial: alerta de intrusión.`,
            fecha: ahora,
          },
        },
      },
      select: { id: true },
    });
    return {
      estado: EstadoRecepcionEvento.procesada,
      eventoSucursalId: evento.id,
      eventoCreadoId: evento.id,
      claveDeduplicacion,
    };
  }

  private async buscarReenvioSinMarcaTiempo(
    tx: Prisma.TransactionClient,
    contexto: ContextoEvento,
    datos: EventoNormalizadoDto,
    ahora: Date,
  ): Promise<Procesamiento | undefined> {
    // Una secuencia puede repetirse al reiniciar el emisor. Solo se considera reenvío
    // la última señal vinculada de la zona si conserva la trama y llega en la ventana de reintento.
    const anterior = await tx.recepcionEvento.findFirst({
      where: {
        origen: datos.origen,
        recibido: { gte: new Date(ahora.getTime() - ventanaReenvioMs) },
        estado: {
          in: [
            EstadoRecepcionEvento.procesada,
            EstadoRecepcionEvento.duplicada,
          ],
        },
        eventoSucursal: {
          is: { ...contexto, anomalia: AnomaliaEventoSucursal.intrusión },
        },
      },
      orderBy: { id: 'desc' },
      select: {
        contenido: true,
        eventoSucursalId: true,
        claveDeduplicacion: true,
      },
    });
    if (
      !anterior?.eventoSucursalId ||
      !anterior.claveDeduplicacion ||
      !esObjeto(anterior.contenido)
    )
      return;
    const { accion, original } = anterior.contenido;
    if (
      accion !== 'activacion' ||
      !esObjeto(original) ||
      typeof original.tramaHex !== 'string' ||
      original.tramaHex.toLowerCase() !== datos.original.tramaHex.toLowerCase()
    )
      return;
    return {
      estado: EstadoRecepcionEvento.duplicada,
      eventoSucursalId: anterior.eventoSucursalId,
      claveDeduplicacion: anterior.claveDeduplicacion,
    };
  }
}
