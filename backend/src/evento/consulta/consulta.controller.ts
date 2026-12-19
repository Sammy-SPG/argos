import {
  BadRequestException,
  Controller,
  Get,
  Inject,
  Param,
  Query,
  Req,
} from '@nestjs/common';
import { RequierePermiso } from '@src/autorizacion/decorators/requiere-permiso.decorator';
import type { SolicitudAutenticada } from '@src/autorizacion/solicitud-autenticada';
import { IdConfiguracionPipe } from '@src/utils/validacion';
import { ConsultaEventoService } from './consulta.service';

@Controller('eventos')
export class ConsultaEventoController {
  constructor(
    @Inject(ConsultaEventoService)
    private readonly servicio: ConsultaEventoService,
  ) {}

  @Get()
  @RequierePermiso('evento', 'listar')
  listar(
    @Query('enCurso') enCurso: string | undefined,
    @Req() solicitud: SolicitudAutenticada,
  ) {
    if (enCurso !== undefined && enCurso !== 'true')
      throw new BadRequestException('La consulta disponible es enCurso=true.');
    return this.servicio.listarEnCurso(solicitud);
  }

  @Get(':id/contexto')
  @RequierePermiso('contexto_evento', 'consultar')
  contexto(
    @Param('id', IdConfiguracionPipe) id: number,
    @Req() solicitud: SolicitudAutenticada,
  ) {
    return this.servicio.contexto(id, solicitud);
  }
}
