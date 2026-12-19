import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  Inject,
  Injectable,
  Logger,
  NotFoundException,
} from '@nestjs/common';
import db from '@backend/libs/db';
import { Prisma } from '@backend/generated/prisma/client';
import {
  AlcancePermisoUsuario,
  EstadoUsuario,
  RolUsuario,
} from '@backend/generated/prisma/enums';
import { obtenerPermisosPorRol } from '@src/autorizacion/matriz-permisos';
import { PermisosService } from '@src/autorizacion/permisos.service';
import type { SolicitudAutenticada } from '@src/autorizacion/solicitud-autenticada';
import { ConexionesEventosService } from '@src/websocket/conexiones-eventos.service';
import * as bcrypt from 'bcryptjs';
import type { ActualizarUsuarioDto } from './dto/actualizar-usuario.dto';
import { CrearAdministradorDto } from './dto/crear-administrador.dto';
import { CrearGerenteDto } from './dto/crear-gerente.dto';
import { CrearOperadorDto } from './dto/crear-operador.dto';
import { ListarUsuariosDto } from './dto/listar-usuarios.dto';

const RONDAS_BCRYPT = 12;
const seleccionDetalle = {
  id: true,
  nombre: true,
  apellido: true,
  numeroControl: true,
  rol: true,
  estado: true,
  sucursal: { select: { sucursalId: true } },
  bloqueos: {
    orderBy: { fecha: 'desc' },
    take: 1,
    select: {
      fecha: true,
      vencimientoPrevisto: true,
      finalizacionEfectiva: true,
    },
  },
} as const satisfies Prisma.UsuarioSelect;

@Injectable()
export class UsuarioService {
  private readonly logger = new Logger(UsuarioService.name);

  constructor(
    @Inject(PermisosService) private readonly permisos: PermisosService,
    @Inject(ConexionesEventosService)
    private readonly conexiones: ConexionesEventosService,
  ) {}

  private validarActorYAlcance(
    solicitud: any,
    requiereSucursal: boolean,
  ): {
    rol: RolUsuario;
    alcance: AlcancePermisoUsuario;
    sucursalId: number | null;
  } {
    const rol: RolUsuario | undefined = solicitud?.sesion?.rol;
    const alcance: AlcancePermisoUsuario | undefined =
      solicitud?.permisoAutorizado?.alcance;
    const sucursalId: number | null = solicitud?.sesion?.sucursalId ?? null;

    if (!rol || !alcance || rol === RolUsuario.operador) {
      throw new ForbiddenException(
        'No tienes permisos para realizar esta acciÃ³n.',
      );
    }

    if (alcance === AlcancePermisoUsuario.asignado) {
      if (
        requiereSucursal &&
        (typeof sucursalId !== 'number' ||
          !Number.isInteger(sucursalId) ||
          sucursalId < 1)
      ) {
        throw new ForbiddenException(
          'La cuenta con alcance asignado no tiene una sucursal asignada.',
        );
      }
    }

    return { rol, alcance, sucursalId };
  }

  private async persistirNuevaCuenta(params: {
    nombre: string;
    apellido: string;
    numeroControl: string;
    contrasena: string;
    rol: RolUsuario;
    sucursalId: number | null;
  }) {
    const duplicado = await db.usuario.findUnique({
      where: { numeroControl: params.numeroControl },
      select: { id: true },
    });

    if (duplicado) {
      throw new ConflictException(
        'Ya existe una cuenta con ese nÃºmero de control.',
      );
    }

    if (params.sucursalId !== null) {
      const sucursal = await db.sucursal.findUnique({
        where: { id: params.sucursalId },
        select: { id: true },
      });
      if (!sucursal) {
        throw new BadRequestException('La sucursal indicada no existe.');
      }
    }

    const contrasenaHash = await bcrypt.hash(params.contrasena, RONDAS_BCRYPT);
    const permisos = obtenerPermisosPorRol(params.rol);
    const ahora = new Date();

    const usuarioCreado = await db.$transaction(async (tx) => {
      const usuario = await tx.usuario.create({
        data: {
          nombre: params.nombre,
          apellido: params.apellido,
          numeroControl: params.numeroControl,
          contrasenaHash,
          rol: params.rol,
          estado: EstadoUsuario.activo,
          intentosFallidos: 0,
          creado: ahora,
          actualizado: ahora,
        },
      });

      if (params.sucursalId !== null) {
        await tx.usuarioSucursal.create({
          data: {
            usuarioId: usuario.id,
            sucursalId: params.sucursalId,
            creado: ahora,
            actualizado: ahora,
          },
        });
      }

      if (permisos.length > 0) {
        await tx.permisoUsuario.createMany({
          data: permisos.map((permiso) => ({
            usuarioId: usuario.id,
            modulo: permiso.modulo,
            accion: permiso.accion,
            alcance: permiso.alcance,
            creado: ahora,
            actualizado: ahora,
          })),
        });
      }

      return usuario;
    });

    return {
      id: usuarioCreado.id,
      nombre: usuarioCreado.nombre,
      apellido: usuarioCreado.apellido,
      numeroControl: usuarioCreado.numeroControl,
      rol: usuarioCreado.rol,
      estado: usuarioCreado.estado,
      sucursalId: params.sucursalId,
    };
  }

  async crearAdministrador(dto: CrearAdministradorDto, solicitud: any) {
    this.validarActorYAlcance(solicitud, false);

    return this.persistirNuevaCuenta({
      nombre: dto.nombre,
      apellido: dto.apellido,
      numeroControl: dto.numeroControl,
      contrasena: dto.contrasena,
      rol: RolUsuario.administrador,
      sucursalId: null,
    });
  }

  async crearGerente(dto: CrearGerenteDto, solicitud: any) {
    this.validarActorYAlcance(solicitud, false);

    return this.persistirNuevaCuenta({
      nombre: dto.nombre,
      apellido: dto.apellido,
      numeroControl: dto.numeroControl,
      contrasena: dto.contrasena,
      rol: RolUsuario.gerente,
      sucursalId: dto.sucursalId,
    });
  }

  async crearOperador(dto: CrearOperadorDto, solicitud: any) {
    const actor = this.validarActorYAlcance(solicitud, true);

    let sucursalIdFinal: number;

    if (actor.alcance === AlcancePermisoUsuario.asignado) {
      if (dto.sucursalId !== undefined && dto.sucursalId !== actor.sucursalId) {
        throw new ForbiddenException(
          'No puedes asignar un operador a una sucursal distinta a la de tu sesiÃ³n.',
        );
      }
      sucursalIdFinal = actor.sucursalId!;
    } else {
      if (
        typeof dto.sucursalId !== 'number' ||
        !Number.isInteger(dto.sucursalId) ||
        dto.sucursalId < 1
      ) {
        throw new BadRequestException(
          'El identificador de sucursal debe ser un entero positivo.',
        );
      }
      sucursalIdFinal = dto.sucursalId;
    }

    return this.persistirNuevaCuenta({
      nombre: dto.nombre,
      apellido: dto.apellido,
      numeroControl: dto.numeroControl,
      contrasena: dto.contrasena,
      rol: RolUsuario.operador,
      sucursalId: sucursalIdFinal,
    });
  }

  private construirCondicionAlcance(
    alcance: AlcancePermisoUsuario,
    sucursalId: number | null,
  ) {
    if (alcance === AlcancePermisoUsuario.global) {
      return {};
    }

    return {
      rol: RolUsuario.operador,
      sucursal: {
        is: { sucursalId: sucursalId! },
      },
    };
  }

  async listar(filtros: ListarUsuariosDto, solicitud: any) {
    const actor = this.validarActorYAlcance(solicitud, true);
    const condicionAlcance = this.construirCondicionAlcance(
      actor.alcance,
      actor.sucursalId,
    );

    const where: any = {
      AND: [condicionAlcance],
    };

    if (filtros.nombre) {
      where.AND.push({
        OR: [
          { nombre: { contains: filtros.nombre } },
          { apellido: { contains: filtros.nombre } },
        ],
      });
    }

    if (filtros.numeroControl) {
      where.AND.push({ numeroControl: filtros.numeroControl });
    }

    if (filtros.estado) {
      where.AND.push({ estado: filtros.estado });
    }

    const registros = await db.usuario.findMany({
      where,
      orderBy: { id: 'asc' },
      select: {
        id: true,
        nombre: true,
        apellido: true,
        numeroControl: true,
        rol: true,
        estado: true,
        sucursal: {
          select: { sucursalId: true },
        },
      },
    });

    return registros.map((u: any) => ({
      id: u.id,
      nombre: u.nombre,
      apellido: u.apellido,
      numeroControl: u.numeroControl,
      rol: u.rol,
      estado: u.estado,
      sucursalId: u.sucursal?.sucursalId ?? null,
    }));
  }

  async obtenerPorId(id: number, solicitud: any) {
    const actor = this.validarActorYAlcance(solicitud, true);
    const condicionAlcance = this.construirCondicionAlcance(
      actor.alcance,
      actor.sucursalId,
    );

    const usuario = await db.usuario.findFirst({
      where: {
        AND: [{ id }, condicionAlcance],
      },
      select: seleccionDetalle,
    });

    if (!usuario) {
      throw new NotFoundException('Cuenta de usuario no encontrada.');
    }

    return this.presentarDetalle(usuario);
  }

  private presentarDetalle(
    usuario: Prisma.UsuarioGetPayload<{ select: typeof seleccionDetalle }>,
  ) {
    const ahora = new Date();
    const ultimoBloqueo = usuario.bloqueos?.[0];
    const bloqueoVigente = Boolean(
      ultimoBloqueo &&
      ultimoBloqueo.finalizacionEfectiva === null &&
      new Date(ultimoBloqueo.vencimientoPrevisto) > ahora,
    );

    return {
      id: usuario.id,
      nombre: usuario.nombre,
      apellido: usuario.apellido,
      numeroControl: usuario.numeroControl,
      rol: usuario.rol,
      estado: usuario.estado,
      sucursalId: usuario.sucursal?.sucursalId ?? null,
      bloqueo: bloqueoVigente
        ? {
            vigente: true,
            inicio: ultimoBloqueo.fecha,
            vencimientoPrevisto: ultimoBloqueo.vencimientoPrevisto,
          }
        : {
            vigente: false,
          },
    };
  }

  async actualizar(
    id: number,
    dto: ActualizarUsuarioDto,
    solicitud: SolicitudAutenticada,
  ) {
    const actor = this.validarActorYAlcance(solicitud, true);
    const { nombre, apellido, numeroControl, rol, sucursalId } = dto;
    if (
      actor.rol !== RolUsuario.administrador &&
      (rol !== undefined || sucursalId !== undefined)
    ) {
      throw new ForbiddenException(
        'Solo el administrador puede cambiar el rol o asignar una sucursal.',
      );
    }
    if (
      nombre === undefined &&
      apellido === undefined &&
      numeroControl === undefined &&
      rol === undefined
    ) {
      throw new BadRequestException(
        'Envía al menos un dato de usuario para actualizar.',
      );
    }

    const alcance = this.construirCondicionAlcance(
      actor.alcance,
      actor.sucursalId,
    );
    const ahora = new Date();
    const { usuario, cambiaRol } = await db.$transaction(async (tx) => {
      const anterior = await tx.usuario.findFirst({
        where: { id, ...alcance },
        select: { rol: true, sucursal: { select: { sucursalId: true } } },
      });
      if (!anterior) {
        throw new NotFoundException('Cuenta de usuario no encontrada.');
      }

      const cambiaRol = rol !== undefined && rol !== anterior.rol;
      const requiereSucursal =
        cambiaRol &&
        rol !== RolUsuario.administrador &&
        anterior.sucursal === null;
      if (requiereSucursal && sucursalId === undefined) {
        throw new BadRequestException(
          'Selecciona una sucursal para el nuevo rol.',
        );
      }
      if (sucursalId !== undefined) {
        if (!requiereSucursal) {
          throw new BadRequestException(
            'La sucursal solo se asigna al cambiar de rol una cuenta sin sucursal.',
          );
        }
        const sucursal = await tx.sucursal.findUnique({
          where: { id: sucursalId },
          select: { id: true },
        });
        if (!sucursal) {
          throw new BadRequestException('La sucursal indicada no existe.');
        }
      }

      // Volver a comprobar alcance y rol al escribir evita aplicar una edición a una cuenta que cambió durante la operación.
      const usuario = await tx.usuario
        .update({
          where: { id, AND: [alcance, { rol: anterior.rol }] },
          data: { nombre, apellido, numeroControl, rol, actualizado: ahora },
          select: seleccionDetalle,
        })
        .catch((error: unknown) => {
          if (error instanceof Prisma.PrismaClientKnownRequestError) {
            if (error.code === 'P2002') {
              throw new ConflictException(
                'Ya existe una cuenta con ese número de control.',
              );
            }
            if (error.code === 'P2025') {
              throw new ConflictException(
                'La cuenta cambió durante la edición. Vuelve a abrir la ficha.',
              );
            }
          }
          throw error;
        });

      if (sucursalId !== undefined) {
        usuario.sucursal = await tx.usuarioSucursal.create({
          data: {
            usuarioId: id,
            sucursalId,
            creado: ahora,
            actualizado: ahora,
          },
          select: { sucursalId: true },
        });
      }
      if (cambiaRol) {
        await tx.permisoUsuario.deleteMany({ where: { usuarioId: id } });
        await tx.permisoUsuario.createMany({
          data: obtenerPermisosPorRol(rol).map((permiso) => ({
            ...permiso,
            usuarioId: id,
            creado: ahora,
            actualizado: ahora,
          })),
        });
      }

      return { usuario, cambiaRol };
    });

    if (cambiaRol) {
      this.conexiones.desconectarUsuario(id);
      await this.permisos.invalidarUsuario(id).catch(() => {
        this.logger.warn(
          `No se pudo invalidar la caché de permisos del usuario ${id}.`,
        );
      });
    }
    return this.presentarDetalle(usuario);
  }

  /**
   * Activa o desactiva una cuenta operador dentro del alcance del actor.
   * El estado bloqueado queda fuera: lo gestiona el control de intentos
   * fallidos de autenticacion y su desbloqueo manual, no esta edicion.
   */
  async actualizarEstado(
    id: number,
    estado: 'activo' | 'inactivo',
    solicitud: any,
  ) {
    const actor = this.validarActorYAlcance(solicitud, true);
    const condicionAlcance = this.construirCondicionAlcance(
      actor.alcance,
      actor.sucursalId,
    );

    const usuario = await db.usuario.findFirst({
      where: { AND: [{ id }, condicionAlcance] },
      select: { id: true, rol: true, estado: true },
    });

    if (!usuario) {
      throw new NotFoundException('Cuenta de usuario no encontrada.');
    }
    // El alcance ya limita al gerente a operadores de su sucursal; para el
    // administrador global se exige igualmente administrar solo operadores.
    if (usuario.rol !== RolUsuario.operador) {
      throw new ForbiddenException(
        'Solo se administra el estado de cuentas de operadores.',
      );
    }
    if (usuario.estado === EstadoUsuario.bloqueado) {
      throw new ConflictException(
        'La cuenta esta bloqueada; resuelva el bloqueo antes de cambiar su estado.',
      );
    }

    const ahora = new Date();
    await db.usuario.update({
      where: { id },
      data: { estado, actualizado: ahora },
    });
    if (estado === EstadoUsuario.inactivo) {
      this.conexiones.desconectarUsuario(id);
    }

    return { id, estado, actualizado: ahora };
  }
}
