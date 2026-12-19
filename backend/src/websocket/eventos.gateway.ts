import {
  ForbiddenException,
  Inject,
  UnauthorizedException,
} from '@nestjs/common';
import {
  type OnGatewayConnection,
  type OnGatewayInit,
  WebSocketGateway,
} from '@nestjs/websockets';
import {
  AlcancePermisoUsuario,
  EstadoSucursal,
  RolUsuario,
} from '@backend/generated/prisma/enums';
import db from '@backend/libs/db';
import { AuthService } from '@src/auth/auth.service';
import { PermisosService } from '@src/autorizacion/permisos.service';
import {
  presentarResumen,
  seleccionarResumen,
} from '@src/evento/resumen-evento';
import {
  type AccesoCanal,
  type EspacioEventos,
  type SocketEventos,
  canalGeneral,
  canalSesion,
  canalSucursal,
  canalUsuario,
  ConexionesEventosService,
} from './conexiones-eventos.service';

@WebSocketGateway({ namespace: '/eventos', transports: ['websocket'] })
export class EventosGateway implements OnGatewayInit, OnGatewayConnection {
  private servidor?: EspacioEventos;

  constructor(
    @Inject(AuthService) private readonly auth: AuthService,
    @Inject(PermisosService) private readonly permisos: PermisosService,
    @Inject(ConexionesEventosService)
    private readonly conexiones: ConexionesEventosService,
  ) {}

  afterInit(servidor: EspacioEventos): void {
    this.servidor = servidor;
    this.conexiones.registrarServidor(servidor);
    servidor.use((cliente, siguiente) => {
      void this.autorizar(cliente.handshake.auth?.token)
        .then((acceso) => {
          cliente.data = acceso;
          siguiente();
        })
        .catch(() => siguiente(new Error('Acceso a eventos no autorizado.')));
    });
  }

  async handleConnection(cliente: SocketEventos): Promise<void> {
    const { sesionId, usuarioId, canal, vencimiento } = cliente.data;
    if (vencimiento <= Date.now()) {
      cliente.disconnect();
      return;
    }
    try {
      await cliente.join([
        canal,
        canalSesion(sesionId),
        canalUsuario(usuarioId),
      ]);
      if (!cliente.connected) return;
      this.controlarVencimiento(cliente, vencimiento);
      if (cliente.connected) cliente.emit('eventos.conectado', { canal });
    } catch {
      cliente.disconnect();
    }
  }

  async publicarEventoCreado(eventoId: number): Promise<void> {
    const servidor = this.servidor;
    if (!servidor || servidor.sockets.size === 0) return;

    const evento = await db.eventoSucursal.findUnique({
      where: { id: eventoId },
      select: seleccionarResumen,
    });
    if (!evento || evento.zonaParticion.sucursalId !== evento.sucursal.id) {
      throw new Error('No se pudo obtener el resumen del evento registrado.');
    }
    const canales = [canalGeneral, canalSucursal(evento.sucursal.id)];
    const clientes = await servidor.in(canales).fetchSockets();

    // Comprueba la vigencia también al distribuir, por si hubo cambios externos
    // de permisos, cuenta o sucursal mientras una conexión permanecía abierta.
    const destinatarios = await Promise.all(
      clientes.map(async (cliente) => {
        try {
          const acceso = await this.autorizar(cliente.handshake.auth?.token);
          if (
            acceso.sesionId === cliente.data.sesionId &&
            acceso.usuarioId === cliente.data.usuarioId &&
            acceso.canal === cliente.data.canal &&
            canales.includes(acceso.canal)
          ) {
            return cliente.id;
          }
        } catch {}
        cliente.disconnect();
        return null;
      }),
    );
    const autorizados = destinatarios.filter((id): id is string => id !== null);
    if (autorizados.length > 0) {
      servidor.to(autorizados).emit('evento.creado', presentarResumen(evento));
    }
  }

  private async autorizar(token: unknown): Promise<AccesoCanal> {
    if (typeof token !== 'string' || !token || /\s/.test(token)) {
      throw new UnauthorizedException('Sesión no válida.');
    }
    const sesion = await this.auth.validarSesion(token);
    const permisos = await this.permisos.obtenerPermisos(sesion);
    const permiso = permisos.find(
      (fila) => fila.modulo === 'evento' && fila.accion === 'listar',
    );
    const vencimiento = Date.parse(sesion.vencimiento);
    if (
      !permiso ||
      !Number.isFinite(vencimiento) ||
      vencimiento <= Date.now()
    ) {
      throw new ForbiddenException('Acceso a eventos no autorizado.');
    }

    let canal: string;
    if (
      sesion.rol === RolUsuario.administrador &&
      permiso.alcance === AlcancePermisoUsuario.global
    ) {
      canal = canalGeneral;
    } else {
      if (
        permiso.alcance !== AlcancePermisoUsuario.asignado ||
        sesion.sucursalId === null
      ) {
        throw new ForbiddenException('No tiene una sucursal autorizada.');
      }
      const sucursal = await db.sucursal.findUnique({
        where: { id: sesion.sucursalId },
        select: { estado: true },
      });
      if (sucursal?.estado !== EstadoSucursal.activa) {
        throw new ForbiddenException('La sucursal no está activa.');
      }
      canal = canalSucursal(sesion.sucursalId);
    }
    return {
      sesionId: sesion.sesionId,
      usuarioId: sesion.usuarioId,
      canal,
      vencimiento,
    };
  }

  private controlarVencimiento(
    cliente: SocketEventos,
    vencimiento: number,
  ): void {
    let temporizador: ReturnType<typeof setTimeout> | undefined;
    cliente.once('disconnect', () => clearTimeout(temporizador));
    const comprobar = () => {
      const restante = vencimiento - Date.now();
      if (restante <= 0) {
        cliente.disconnect();
        return;
      }
      temporizador = setTimeout(comprobar, Math.min(restante, 2147483647));
      temporizador.unref();
    };
    comprobar();
  }
}
