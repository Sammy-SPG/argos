import {
  ConflictException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import {
  EstadoCamaraZona,
  EstadoSensorZona,
} from '@backend/generated/prisma/enums';
import db from '@backend/libs/db';
import type { SolicitudAutenticada } from '@src/autorizacion/solicitud-autenticada';
import { verificarAlcanceSucursal } from '@src/sucursal/sucursal-acceso';
import { estadosEventosAbiertos } from '@src/sucursal/eventos-abiertos';
import {
  fechaLocal,
  presentarResumen,
  seleccionarResumen,
  seleccionarSucursal,
} from '../resumen-evento';

@Injectable()
export class ConsultaEventoService {
  async listarEnCurso(solicitud: SolicitudAutenticada) {
    const global = solicitud.permisoAutorizado.alcance === 'global';
    const sucursalId = solicitud.sesion.sucursalId;
    if (!global && sucursalId === null)
      throw new ForbiddenException(
        'El usuario no tiene una sucursal asignada.',
      );
    const sucursal =
      !global && sucursalId !== null
        ? await db.sucursal.findUnique({
            where: { id: sucursalId },
            select: seleccionarSucursal,
          })
        : null;
    const eventos = await db.eventoSucursal.findMany({
      where: {
        estado: { in: estadosEventosAbiertos },
        ...(!global && sucursalId !== null ? { sucursalId } : {}),
      },
      select: seleccionarResumen,
      orderBy: [{ creado: 'desc' }, { id: 'desc' }],
    });
    return {
      sucursal,
      eventos: eventos
        .filter(
          (evento) => evento.zonaParticion.sucursalId === evento.sucursal.id,
        )
        .map(presentarResumen),
    };
  }

  async contexto(id: number, solicitud: SolicitudAutenticada) {
    const evento = await db.eventoSucursal.findUnique({
      where: { id },
      select: {
        ...seleccionarResumen,
        recepciones: {
          ...seleccionarResumen.recepciones,
          select: {
            ...seleccionarResumen.recepciones.select,
            codigoExterno: true,
            contenido: true,
          },
        },
        zonaParticion: {
          select: {
            ...seleccionarResumen.zonaParticion.select,
            particion: {
              select: {
                id: true,
                numero: true,
                codigoCuenta: true,
                sucursalId: true,
              },
            },
            sensores: {
              where: { estado: { not: EstadoSensorZona.eliminado } },
              select: {
                id: true,
                etiqueta: true,
                tipo: true,
                descripcion: true,
                estado: true,
              },
              orderBy: { id: 'asc' },
            },
            camaras: {
              where: { estado: EstadoCamaraZona.activa },
              select: { id: true, prioridad: true, estado: true },
              orderBy: [{ prioridad: 'asc' }, { id: 'asc' }],
            },
          },
        },
        historial: {
          select: { id: true, accion: true, fecha: true, observacion: true },
          orderBy: [{ fecha: 'asc' }, { id: 'asc' }],
        },
      },
    });
    if (!evento) throw new NotFoundException('Evento no encontrado.');
    verificarAlcanceSucursal(solicitud, evento.sucursal.id);
    if (evento.zonaParticion.sucursalId !== evento.sucursal.id)
      throw new ConflictException('El evento tiene una zona inconsistente.');

    const { particion, sensores, camaras } = evento.zonaParticion;
    const primera = evento.recepciones[0];
    const contenido = primera?.contenido;
    const senal =
      contenido && typeof contenido === 'object' && !Array.isArray(contenido)
        ? contenido
        : null;
    return {
      evento: presentarResumen(evento),
      particion:
        particion?.sucursalId === evento.sucursal.id
          ? {
              id: particion.id,
              numero: particion.numero,
              codigoCuenta: particion.codigoCuenta,
            }
          : null,
      senal: primera
        ? {
            codigo: primera.codigoExterno,
            formato: typeof senal?.formato === 'string' ? senal.formato : null,
            accion: typeof senal?.accion === 'string' ? senal.accion : null,
          }
        : null,
      sensores,
      camaras,
      historial: evento.historial.map((registro) => ({
        ...registro,
        fechaHora: fechaLocal(registro.fecha, evento.sucursal.zonaHoraria),
      })),
    };
  }
}
