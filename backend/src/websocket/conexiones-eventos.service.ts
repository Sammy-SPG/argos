import { Injectable, Logger } from '@nestjs/common';
import type { DefaultEventsMap, Namespace, Socket } from 'socket.io';
import type { ResumenEvento } from '@src/evento/resumen-evento';

export const canalGeneral = 'eventos:general';
export const canalSucursal = (id: number) => `eventos:sucursal:${id}`;
export const canalSesion = (id: number) => `sesion:${id}`;
export const canalUsuario = (id: number) => `usuario:${id}`;

export interface AccesoCanal {
  sesionId: number;
  usuarioId: number;
  canal: string;
  vencimiento: number;
}

interface EventosServidor {
  'eventos.conectado': (datos: { canal: string }) => void;
  'evento.creado': (evento: ResumenEvento) => void;
}

export type EspacioEventos = Namespace<
  DefaultEventsMap,
  EventosServidor,
  DefaultEventsMap,
  AccesoCanal
>;

export type SocketEventos = Socket<
  DefaultEventsMap,
  EventosServidor,
  DefaultEventsMap,
  AccesoCanal
>;

@Injectable()
export class ConexionesEventosService {
  private readonly logger = new Logger(ConexionesEventosService.name);
  private servidor?: EspacioEventos;

  registrarServidor(servidor: EspacioEventos): void {
    this.servidor = servidor;
  }

  desconectarSesion(id: number): void {
    this.desconectar(canalSesion(id));
  }

  desconectarUsuario(id: number): void {
    this.desconectar(canalUsuario(id));
  }

  desconectarSucursal(id: number): void {
    this.desconectar(canalSucursal(id));
  }

  private desconectar(canal: string): void {
    try {
      this.servidor?.in(canal).disconnectSockets();
    } catch {
      this.logger.warn(
        'No se pudieron cerrar las conexiones de eventos revocadas.',
      );
    }
  }
}
