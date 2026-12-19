import {
  ConflictException,
  ForbiddenException,
  Inject,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { EstadoSucursal } from '@backend/generated/prisma/enums';
import db from '@backend/libs/db';
import type { SolicitudAutenticada } from '@src/autorizacion/solicitud-autenticada';
import { ConexionesEventosService } from '@src/websocket/conexiones-eventos.service';
import type {
  ActualizarSucursalDto,
  CrearSucursalDto,
  ListarSucursalesDto,
} from './dto/sucursal.dto';
import { estadosEventosAbiertos } from './eventos-abiertos';
import { presentarHorario } from './horario/horario.service';
import {
  comprobarSucursal,
  transaccionSucursal,
  verificarAlcanceSucursal,
} from './sucursal-acceso';

const zonaHorariaPermitida = 'America/Mexico_City';
const ubicacion = { municipio: { include: { estado: true } } } as const;

@Injectable()
export class SucursalService {
  constructor(
    @Inject(ConexionesEventosService)
    private readonly conexiones: ConexionesEventosService,
  ) {}

  async crear(
    { zonaHoraria, estado = EstadoSucursal.activa, ...datos }: CrearSucursalDto,
    solicitud: SolicitudAutenticada,
  ) {
    this.verificarAlcanceGlobal(solicitud);
    this.validarZonaHoraria(zonaHoraria);
    await this.comprobarMunicipio(datos.municipioId);

    return db.sucursal.create({
      data: { ...datos, estado, zonaHoraria: zonaHorariaPermitida },
      include: ubicacion,
    });
  }

  listar(filtros: ListarSucursalesDto, solicitud: SolicitudAutenticada) {
    this.verificarAlcanceGlobal(solicitud);
    return db.sucursal.findMany({
      where: {
        nombre:
          filtros.nombre === undefined
            ? undefined
            : { contains: filtros.nombre },
        estado: filtros.estado,
      },
      include: ubicacion,
      orderBy: [{ nombre: 'asc' }, { id: 'asc' }],
    });
  }

  async consultar(id: number, solicitud: SolicitudAutenticada) {
    verificarAlcanceSucursal(solicitud, id);
    const sucursal = await db.sucursal.findUnique({
      where: { id },
      include: { ...ubicacion, horarios: true },
    });
    if (!sucursal) throw new NotFoundException('La sucursal no existe.');

    const { horarios, ...detalle } = sucursal;
    return { ...detalle, horario: presentarHorario(horarios) };
  }

  async actualizar(
    id: number,
    { zonaHoraria, ...datos }: ActualizarSucursalDto,
    solicitud: SolicitudAutenticada,
  ) {
    verificarAlcanceSucursal(solicitud, id);
    this.validarZonaHoraria(zonaHoraria);
    await comprobarSucursal(id);
    if (datos.municipioId !== undefined)
      await this.comprobarMunicipio(datos.municipioId);

    return db.sucursal.update({
      where: { id },
      data: {
        ...datos,
        zonaHoraria:
          zonaHoraria === undefined ? undefined : zonaHorariaPermitida,
      },
      include: ubicacion,
    });
  }

  async actualizarEstado(
    id: number,
    estado: EstadoSucursal,
    solicitud: SolicitudAutenticada,
  ) {
    this.verificarAlcanceGlobal(solicitud);
    const resultado = await transaccionSucursal(id, async (tx) => {
      const sucursal = await tx.sucursal.update({
        where: { id },
        data: { estado },
        include: ubicacion,
      });
      const eventosAbiertos =
        estado === EstadoSucursal.inactiva
          ? await tx.eventoSucursal.count({
              where: { sucursalId: id, estado: { in: estadosEventosAbiertos } },
            })
          : 0;

      return {
        ...sucursal,
        advertencia:
          eventosAbiertos > 0 ? 'La sucursal conserva eventos abiertos.' : null,
        eventosAbiertos,
      };
    });
    if (estado === EstadoSucursal.inactiva) {
      this.conexiones.desconectarSucursal(id);
    }
    return resultado;
  }

  private verificarAlcanceGlobal(solicitud: SolicitudAutenticada) {
    if (solicitud.permisoAutorizado.alcance !== 'global') {
      throw new ForbiddenException('La operación requiere alcance global.');
    }
  }

  private validarZonaHoraria(zonaHoraria: unknown) {
    if (zonaHoraria !== undefined && zonaHoraria !== zonaHorariaPermitida) {
      throw new ConflictException(
        `La única zona horaria permitida es ${zonaHorariaPermitida}.`,
      );
    }
  }

  private async comprobarMunicipio(id: number) {
    const municipio = await db.municipio.findUnique({
      where: { id },
      select: { id: true },
    });
    if (!municipio) throw new NotFoundException('El municipio no existe.');
  }
}
