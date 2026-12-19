import {
  Body,
  Controller,
  Delete,
  Get,
  Header,
  HttpCode,
  Inject,
  Param,
  ParseUUIDPipe,
  Patch,
  Post,
  Req,
  Res,
  StreamableFile,
} from '@nestjs/common';
import type { Response } from 'express';
import { RequierePermiso } from '@src/autorizacion/decorators/requiere-permiso.decorator';
import type { SolicitudAutenticada } from '@src/autorizacion/solicitud-autenticada';
import { IdConfiguracionPipe } from '@src/utils/validacion';
import { VideoEventoService } from './video.service';

@Controller('eventos/:id/camaras/:camaraId/video')
export class VideoEventoController {
  constructor(
    @Inject(VideoEventoService) private readonly servicio: VideoEventoService,
  ) {}

  @Get()
  @RequierePermiso('video_evento', 'consultar')
  preparar(
    @Param('id', IdConfiguracionPipe) id: number,
    @Param('camaraId', IdConfiguracionPipe) camaraId: number,
    @Req() solicitud: SolicitudAutenticada,
  ) {
    return this.servicio.preparar(id, camaraId, solicitud);
  }

  @Post('webrtc')
  @Header('Cache-Control', 'no-store')
  @RequierePermiso('video_evento', 'consultar')
  iniciarWebrtc(
    @Param('id', IdConfiguracionPipe) id: number,
    @Param('camaraId', IdConfiguracionPipe) camaraId: number,
    @Body('sdp') sdp: unknown,
    @Req() solicitud: SolicitudAutenticada,
  ) {
    return this.servicio.iniciarWebrtc(id, camaraId, sdp, solicitud);
  }

  @Patch('webrtc/:sesionId')
  @HttpCode(204)
  @RequierePermiso('video_evento', 'consultar')
  renovarWebrtc(
    @Param('id', IdConfiguracionPipe) id: number,
    @Param('camaraId', IdConfiguracionPipe) camaraId: number,
    @Param('sesionId', new ParseUUIDPipe({ version: '4' })) sesionId: string,
    @Req() solicitud: SolicitudAutenticada,
  ) {
    return this.servicio.renovarWebrtc(id, camaraId, sesionId, solicitud);
  }

  @Delete('webrtc/:sesionId')
  @HttpCode(204)
  @RequierePermiso('video_evento', 'consultar')
  cerrarWebrtc(
    @Param('id', IdConfiguracionPipe) id: number,
    @Param('camaraId', IdConfiguracionPipe) camaraId: number,
    @Param('sesionId', new ParseUUIDPipe({ version: '4' })) sesionId: string,
    @Req() solicitud: SolicitudAutenticada,
  ) {
    return this.servicio.cerrarWebrtc(id, camaraId, sesionId, solicitud);
  }

  @Get(':archivo')
  @RequierePermiso('video_evento', 'consultar')
  async leer(
    @Param('id', IdConfiguracionPipe) id: number,
    @Param('camaraId', IdConfiguracionPipe) camaraId: number,
    @Param('archivo') archivo: string,
    @Req() solicitud: SolicitudAutenticada,
    @Res({ passthrough: true }) respuesta: Response,
  ) {
    const video = await this.servicio.leer(id, camaraId, archivo, solicitud);
    respuesta.status(video.status).setHeader('Cache-Control', 'no-store');
    for (const nombre of ['accept-ranges', 'content-range']) {
      const valor = video.headers.get(nombre);
      if (valor) respuesta.setHeader(nombre, valor);
    }
    return new StreamableFile(video.contenido, {
      type: video.headers.get('content-type') ?? 'application/octet-stream',
    });
  }
}
