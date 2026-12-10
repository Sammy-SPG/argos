import { Body, Controller, Inject, Param, Put, Req } from '@nestjs/common';
import { RequierePermiso } from '@src/autorizacion/decorators/requiere-permiso.decorator';
import type { SolicitudAutenticada } from '@src/autorizacion/solicitud-autenticada';
import { IdConfiguracionPipe, validarDto } from '@src/utils/validacion';
import { ActualizarHorarioDto } from './horario.dto';
import { HorarioService } from './horario.service';

@Controller('sucursales/:sucursalId/horario')
export class HorarioController {
  constructor(
    @Inject(HorarioService) private readonly servicio: HorarioService,
  ) {}

  @Put()
  @RequierePermiso('horario_sucursal', 'actualizar')
  actualizar(
    @Param('sucursalId', IdConfiguracionPipe) sucursalId: number,
    @Body(validarDto) datos: ActualizarHorarioDto,
    @Req() solicitud: SolicitudAutenticada,
  ) {
    return this.servicio.actualizar(sucursalId, datos, solicitud);
  }
}
