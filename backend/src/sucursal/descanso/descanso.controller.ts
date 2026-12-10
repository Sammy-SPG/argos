import { Body, Controller, Get, Inject, Param, Put, Req } from '@nestjs/common';
import { RequierePermiso } from '@src/autorizacion/decorators/requiere-permiso.decorator';
import type { SolicitudAutenticada } from '@src/autorizacion/solicitud-autenticada';
import { IdConfiguracionPipe, validarDto } from '@src/utils/validacion';
import { ActualizarDescansosDto } from './descanso.dto';
import { DescansoService } from './descanso.service';

@Controller('sucursales/:sucursalId/descansos')
export class DescansoController {
  constructor(
    @Inject(DescansoService) private readonly servicio: DescansoService,
  ) {}

  @Get()
  @RequierePermiso('descanso_sucursal', 'consultar')
  listar(
    @Param('sucursalId', IdConfiguracionPipe) sucursalId: number,
    @Req() solicitud: SolicitudAutenticada,
  ) {
    return this.servicio.listar(sucursalId, solicitud);
  }

  @Put()
  @RequierePermiso('descanso_sucursal', 'actualizar')
  actualizar(
    @Param('sucursalId', IdConfiguracionPipe) sucursalId: number,
    @Body(validarDto) datos: ActualizarDescansosDto,
    @Req() solicitud: SolicitudAutenticada,
  ) {
    return this.servicio.actualizar(sucursalId, datos, solicitud);
  }
}
