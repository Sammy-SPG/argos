import { Body, Controller, Inject, Post, Req, Res } from '@nestjs/common';
import type { Response } from 'express';
import { Servicio } from '@src/autorizacion/decorators/requiere-permiso.decorator';
import type { SolicitudServicio } from '@src/autorizacion/solicitud-autenticada';
import { validarDto } from '@src/utils/validacion';
import { EventoNormalizadoDto } from './recepcion.dto';
import { RecepcionService, type ResultadoRecepcion } from './recepcion.service';

@Controller('eventos/recepciones')
export class RecepcionController {
  constructor(
    @Inject(RecepcionService) private readonly servicio: RecepcionService,
  ) {}

  @Post()
  @Servicio()
  async recibir(
    @Body(validarDto) datos: EventoNormalizadoDto,
    @Req() solicitud: SolicitudServicio,
    @Res({ passthrough: true }) respuesta: Response,
  ): Promise<ResultadoRecepcion> {
    const resultado = await this.servicio.recibir(
      datos,
      solicitud.servicio.origen,
    );
    respuesta.status(resultado.reintento ? 200 : 201);
    return resultado;
  }
}
