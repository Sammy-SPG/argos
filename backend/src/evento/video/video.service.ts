import {
  BadRequestException,
  Injectable,
  Logger,
  NotFoundException,
  type OnApplicationShutdown,
  ServiceUnavailableException,
} from '@nestjs/common';
import { EstadoCamaraZona } from '@backend/generated/prisma/enums';
import db from '@backend/libs/db';
import type { SolicitudAutenticada } from '@src/autorizacion/solicitud-autenticada';
import { verificarAlcanceSucursal } from '@src/sucursal/sucursal-acceso';

interface SesionWebrtc {
  eventoId: number;
  camaraId: number;
  sesionUsuarioId: number;
  estado: 'activa' | 'cerrando' | 'revocada';
  temporizador?: ReturnType<typeof setTimeout>;
}

@Injectable()
export class VideoEventoService implements OnApplicationShutdown {
  private readonly logger = new Logger(VideoEventoService.name);
  private readonly sesionesWebrtc = new Map<string, SesionWebrtc>();
  private readonly vigenciaWebrtcMs = 45000;

  async preparar(
    eventoId: number,
    camaraId: number,
    solicitud: SolicitudAutenticada,
  ) {
    const camara = await this.camaraAutorizada(eventoId, camaraId, solicitud);
    const fuente = URL.parse(camara.urlStream);
    if (
      !fuente ||
      !['rtsp:', 'rtsps:', 'http:', 'https:'].includes(fuente.protocol)
    ) {
      throw new ServiceUnavailableException(
        'La cámara no tiene una URL de video válida.',
      );
    }

    const ruta = `/v3/config/paths`;
    const nombre = `camara-${camara.id}`;
    const configuracion = {
      source: camara.urlStream,
      sourceOnDemand: true,
      rtspTransport: 'tcp',
    };
    let actual = await this.control(`${ruta}/get/${nombre}`);
    if (actual.status === 404) {
      await actual.body?.cancel().catch(() => {});
      const creada = await this.control(
        `${ruta}/add/${nombre}`,
        'POST',
        configuracion,
      );
      await creada.body?.cancel().catch(() => {});
      if (creada.ok) return this.acceso(eventoId, camaraId);
      // Otra solicitud pudo configurar la cámara simultáneamente.
      actual = await this.control(`${ruta}/get/${nombre}`);
    }
    if (!actual.ok)
      throw new ServiceUnavailableException('No se pudo preparar la cámara.');
    const datos = (await actual.json().catch(() => null)) as Partial<
      typeof configuracion
    > | null;
    if (
      !datos ||
      datos.source !== configuracion.source ||
      datos.sourceOnDemand !== true ||
      datos.rtspTransport !== 'tcp'
    ) {
      const actualizada = await this.control(
        `${ruta}/patch/${nombre}`,
        'PATCH',
        configuracion,
      );
      await actualizada.body?.cancel().catch(() => {});
      if (!actualizada.ok)
        throw new ServiceUnavailableException('No se pudo preparar la cámara.');
    }
    return this.acceso(eventoId, camaraId);
  }

  async leer(
    eventoId: number,
    camaraId: number,
    archivo: string,
    solicitud: SolicitudAutenticada,
  ) {
    await this.camaraAutorizada(eventoId, camaraId, solicitud);
    if (
      archivo.length > 160 ||
      !/^[a-zA-Z0-9_-]+(?:\.[a-zA-Z0-9_-]+)*\.(?:m3u8|mp4|m4s|ts)$/.test(
        archivo,
      )
    ) {
      throw new BadRequestException('Recurso de video no válido.');
    }
    const base = this.urlInterna('MEDIAMTX_HLS_URL', 'http://127.0.0.1:8888');
    const destino = new URL(`/camara-${camaraId}/${archivo}`, base);
    destino.search = new URL(solicitud.originalUrl, 'http://localhost').search;
    const respuesta = await this.leerHls(destino, solicitud.headers.range);
    if (!respuesta.ok) {
      this.logger.warn(
        `HLS cámara ${camaraId}, recurso ${archivo}: MediaMTX respondió HTTP ${respuesta.status}.`,
      );
      await respuesta.body?.cancel().catch(() => {});
      throw new ServiceUnavailableException(
        'La transmisión de la cámara no está disponible.',
      );
    }
    const contenido = await respuesta.arrayBuffer().catch((error: unknown) => {
      this.logger.warn(
        `HLS cámara ${camaraId}, recurso ${archivo}: error al leer la respuesta de MediaMTX (${error instanceof Error ? error.name : 'desconocido'}).`,
      );
      throw new ServiceUnavailableException('No se pudo leer el video.');
    });
    return {
      contenido: Buffer.from(contenido),
      status: respuesta.status,
      headers: respuesta.headers,
    };
  }

  async iniciarWebrtc(
    eventoId: number,
    camaraId: number,
    sdp: unknown,
    solicitud: SolicitudAutenticada,
  ) {
    if (
      typeof sdp !== 'string' ||
      Buffer.byteLength(sdp) > 65536 ||
      !sdp.startsWith('v=0') ||
      !/^m=video /m.test(sdp)
    ) {
      throw new BadRequestException('Oferta SDP no válida.');
    }
    await this.preparar(eventoId, camaraId, solicitud);
    const destino = this.destinoWebrtc(camaraId);
    const respuesta = await this.senalarWebrtc(destino, 'POST', sdp);
    if (respuesta.status !== 201) {
      await respuesta.body?.cancel().catch(() => {});
      throw new ServiceUnavailableException('No se pudo establecer WebRTC.');
    }

    const ubicacion = respuesta.headers.get('location');
    const recurso = ubicacion ? URL.parse(ubicacion, destino) : null;
    const prefijo = `${destino.pathname}/`;
    const id = recurso?.pathname.slice(prefijo.length);
    if (
      !recurso ||
      recurso.origin !== destino.origin ||
      !recurso.pathname.startsWith(prefijo) ||
      recurso.search ||
      recurso.hash ||
      !id ||
      !/^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(
        id,
      )
    ) {
      await respuesta.body?.cancel().catch(() => {});
      throw new ServiceUnavailableException('Sesión WebRTC no válida.');
    }
    const sesion: SesionWebrtc = {
      eventoId,
      camaraId,
      sesionUsuarioId: solicitud.sesion.sesionId,
      estado: 'activa',
    };
    this.sesionesWebrtc.set(id, sesion);
    this.renovarVigencia(id, sesion, solicitud);
    try {
      const respuestaSdp = await respuesta.text();
      if (!respuestaSdp.startsWith('v=0')) throw new Error('SDP inválido.');
      return { sdp: respuestaSdp, sesionId: id };
    } catch {
      await this.terminarWebrtc(id);
      throw new ServiceUnavailableException('Respuesta WebRTC no válida.');
    }
  }

  async renovarWebrtc(
    eventoId: number,
    camaraId: number,
    id: string,
    solicitud: SolicitudAutenticada,
  ): Promise<void> {
    await this.camaraAutorizada(eventoId, camaraId, solicitud);
    const sesion = this.sesionWebrtcAutorizada(
      eventoId,
      camaraId,
      id,
      solicitud,
    );
    this.renovarVigencia(id, sesion, solicitud);
  }

  async cerrarWebrtc(
    eventoId: number,
    camaraId: number,
    id: string,
    solicitud: SolicitudAutenticada,
  ): Promise<void> {
    await this.camaraAutorizada(eventoId, camaraId, solicitud);
    this.sesionWebrtcAutorizada(eventoId, camaraId, id, solicitud);
    await this.terminarWebrtc(id);
  }

  async onApplicationShutdown(): Promise<void> {
    await Promise.allSettled(
      [...this.sesionesWebrtc.keys()].map((id) => this.terminarWebrtc(id)),
    );
  }

  private sesionWebrtcAutorizada(
    eventoId: number,
    camaraId: number,
    id: string,
    solicitud: SolicitudAutenticada,
  ) {
    const sesion = this.sesionesWebrtc.get(id);
    if (
      !sesion ||
      sesion.estado !== 'activa' ||
      sesion.eventoId !== eventoId ||
      sesion.camaraId !== camaraId ||
      sesion.sesionUsuarioId !== solicitud.sesion.sesionId
    ) {
      throw new NotFoundException('Sesión WebRTC no disponible.');
    }
    return sesion;
  }

  private renovarVigencia(
    id: string,
    sesion: SesionWebrtc,
    solicitud: SolicitudAutenticada,
  ) {
    clearTimeout(sesion.temporizador);
    const restante = Date.parse(solicitud.sesion.vencimiento) - Date.now();
    sesion.temporizador = setTimeout(
      () => {
        void this.terminarWebrtc(id);
      },
      Math.max(0, Math.min(restante, this.vigenciaWebrtcMs)),
    );
    sesion.temporizador.unref();
  }

  private async terminarWebrtc(id: string): Promise<void> {
    const sesion = this.sesionesWebrtc.get(id);
    if (!sesion || sesion.estado === 'cerrando') return;
    sesion.estado = 'cerrando';
    clearTimeout(sesion.temporizador);
    try {
      const destino = this.destinoWebrtc(sesion.camaraId, id);
      const respuesta = await this.senalarWebrtc(destino, 'DELETE');
      await respuesta.body?.cancel().catch(() => {});
      if (respuesta.ok || respuesta.status === 404) {
        this.sesionesWebrtc.delete(id);
        return;
      }
    } catch {}
    sesion.estado = 'revocada';
    sesion.temporizador = setTimeout(() => {
      void this.terminarWebrtc(id);
    }, 5000);
    sesion.temporizador.unref();
  }

  private destinoWebrtc(camaraId: number, id?: string): URL {
    const base = this.urlInterna(
      'MEDIAMTX_WEBRTC_URL',
      'http://127.0.0.1:8889',
    );
    return new URL(`/camara-${camaraId}/whep${id ? `/${id}` : ''}`, base);
  }

  private senalarWebrtc(destino: URL, method: 'POST' | 'DELETE', sdp?: string) {
    return fetch(destino, {
      method,
      redirect: 'error',
      signal: AbortSignal.timeout(method === 'POST' ? 15000 : 5000),
      ...(sdp
        ? { headers: { 'Content-Type': 'application/sdp' }, body: sdp }
        : {}),
    }).catch(() => {
      throw new ServiceUnavailableException(
        'El servicio WebRTC no está disponible.',
      );
    });
  }

  private async leerHls(
    destino: URL,
    rango: string | undefined,
  ): Promise<Response> {
    const signal = AbortSignal.timeout(15000);
    let url = destino;
    for (let redirecciones = 0; redirecciones <= 3; redirecciones++) {
      const respuesta = await fetch(url, {
        redirect: 'manual',
        signal,
        headers: rango ? { Range: rango } : {},
      }).catch((error: unknown) => {
        const causa = error instanceof Error ? error.cause : undefined;
        const codigo =
          causa && typeof causa === 'object' && 'code' in causa
            ? causa.code
            : undefined;
        this.logger.warn(
          `HLS ${url.pathname}: error al conectar con MediaMTX (${error instanceof Error ? error.name : 'desconocido'}${typeof codigo === 'string' ? `, ${codigo}` : ''}).`,
        );
        throw new ServiceUnavailableException(
          'El servicio de video no está disponible.',
        );
      });

      if (![301, 302, 303, 307, 308].includes(respuesta.status))
        return respuesta;

      // MediaMTX redirige el manifiesto inicial para establecer su sesión HLS.
      const ubicacion = respuesta.headers.get('location');
      await respuesta.body?.cancel().catch(() => {});
      const siguiente = ubicacion ? URL.parse(ubicacion, url) : null;
      if (
        !siguiente ||
        siguiente.origin !== destino.origin ||
        siguiente.pathname !== destino.pathname
      ) {
        this.logger.warn(
          `HLS ${url.pathname}: MediaMTX devolvió una redirección HTTP ${respuesta.status} no válida.`,
        );
        throw new ServiceUnavailableException(
          'Redirección de video no válida.',
        );
      }
      url = siguiente;
    }
    this.logger.warn(`HLS ${destino.pathname}: demasiadas redirecciones.`);
    throw new ServiceUnavailableException(
      'No se pudo establecer la sesión de video.',
    );
  }

  private acceso(eventoId: number, camaraId: number) {
    const ruta = `/eventos/${eventoId}/camaras/${camaraId}/video`;
    return { url: `${ruta}/index.m3u8`, webrtcUrl: `${ruta}/webrtc` };
  }

  private async camaraAutorizada(
    eventoId: number,
    camaraId: number,
    solicitud: SolicitudAutenticada,
  ) {
    const evento = await db.eventoSucursal.findUnique({
      where: { id: eventoId },
      select: { sucursalId: true, zonaParticionId: true },
    });
    if (!evento) throw new NotFoundException('Evento no encontrado.');
    verificarAlcanceSucursal(solicitud, evento.sucursalId);
    const camara = await db.camaraZona.findFirst({
      where: {
        id: camaraId,
        estado: EstadoCamaraZona.activa,
        zonaParticionId: evento.zonaParticionId,
        zonaParticion: { sucursalId: evento.sucursalId },
      },
      select: { id: true, urlStream: true },
    });
    if (!camara)
      throw new NotFoundException('Cámara no disponible para este evento.');
    return camara;
  }

  private urlInterna(variable: string, predeterminada: string): URL {
    const url = URL.parse(process.env[variable] ?? predeterminada);
    if (!url || !['http:', 'https:'].includes(url.protocol))
      throw new ServiceUnavailableException(
        'Configuración de video no válida.',
      );
    return url;
  }

  private control(ruta: string, method = 'GET', datos?: object) {
    const base = this.urlInterna('MEDIAMTX_API_URL', 'http://127.0.0.1:9997');
    const opciones: RequestInit = {
      method,
      redirect: 'error',
      signal: AbortSignal.timeout(5000),
    };
    if (datos) {
      opciones.headers = { 'Content-Type': 'application/json' };
      opciones.body = JSON.stringify(datos);
    }
    return fetch(new URL(ruta, base), opciones).catch(() => {
      throw new ServiceUnavailableException(
        'El servicio de video no está disponible.',
      );
    });
  }
}
