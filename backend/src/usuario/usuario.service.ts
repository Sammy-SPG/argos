import {
    BadRequestException,
    ConflictException,
    ForbiddenException,
    Injectable,
    NotFoundException,
} from '@nestjs/common';
import {
    AlcancePermisoUsuario,
    EstadoUsuario,
    RolUsuario,
} from '@backend/generated/prisma/enums';
import { obtenerPermisosPorRol } from '@src/autorizacion/matriz-permisos';
import * as bcrypt from 'bcryptjs';
import { CrearAdministradorDto } from './dto/crear-administrador.dto';
import { CrearGerenteDto } from './dto/crear-gerente.dto';
import { CrearOperadorDto } from './dto/crear-operador.dto';
import { ListarUsuariosDto } from './dto/listar-usuarios.dto';

const RONDAS_BCRYPT = 12;

@Injectable()
export class UsuarioService {
    constructor(private readonly prisma: any) { } // Inyecta tu PrismaService real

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
            throw new ForbiddenException('No tienes permisos para realizar esta acción.');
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
        const duplicado = await this.prisma.usuario.findUnique({
            where: { numeroControl: params.numeroControl },
            select: { id: true },
        });

        if (duplicado) {
            throw new ConflictException('Ya existe una cuenta con ese número de control.');
        }

        if (params.sucursalId !== null) {
            const sucursal = await this.prisma.sucursal.findUnique({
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

        const usuarioCreado = await this.prisma.$transaction(async (tx: any) => {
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
            if (
                dto.sucursalId !== undefined &&
                dto.sucursalId !== actor.sucursalId
            ) {
                throw new ForbiddenException(
                    'No puedes asignar un operador a una sucursal distinta a la de tu sesión.',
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

        const registros = await this.prisma.usuario.findMany({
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

        const usuario = await this.prisma.usuario.findFirst({
            where: {
                AND: [{ id }, condicionAlcance],
            },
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
                bloqueos: {
                    orderBy: { fecha: 'desc' },
                    take: 1,
                    select: {
                        fecha: true,
                        vencimientoPrevisto: true,
                        finalizacionEfectiva: true,
                    },
                },
            },
        });

        if (!usuario) {
            throw new NotFoundException('Cuenta de usuario no encontrada.');
        }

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
}