import {
  Body,
  Controller,
  Get,
  Inject,
  Param,
  Patch,
  Post,
  Req,
} from '@nestjs/common';
import { RequierePermiso } from '@src/autorizacion/decorators/requiere-permiso.decorator';
import type { SolicitudAutenticada } from '@src/autorizacion/solicitud-autenticada';
import { IdConfiguracionPipe, validarDto } from '@src/utils/validacion';
import { ActualizarSensorDto, CrearSensorDto } from './sensor.dto';
import { SensorService } from './sensor.service';

@Controller('sucursales/:sucursalId/zonas/:zonaId/sensores')
export class SensorController {
  constructor(
    @Inject(SensorService) private readonly servicio: SensorService,
  ) {}

  @Post()
  @RequierePermiso('sensor', 'crear')
  crear(
    @Param('sucursalId', IdConfiguracionPipe) sucursalId: number,
    @Param('zonaId', IdConfiguracionPipe) zonaId: number,
    @Body(validarDto) datos: CrearSensorDto,
    @Req() solicitud: SolicitudAutenticada,
  ) {
    return this.servicio.crear(sucursalId, zonaId, datos, solicitud);
  }

  @Get()
  @RequierePermiso('sensor', 'listar')
  listar(
    @Param('sucursalId', IdConfiguracionPipe) sucursalId: number,
    @Param('zonaId', IdConfiguracionPipe) zonaId: number,
    @Req() solicitud: SolicitudAutenticada,
  ) {
    return this.servicio.listar(sucursalId, zonaId, solicitud);
  }

  @Get(':id')
  @RequierePermiso('sensor', 'consultar')
  consultar(
    @Param('sucursalId', IdConfiguracionPipe) sucursalId: number,
    @Param('zonaId', IdConfiguracionPipe) zonaId: number,
    @Param('id', IdConfiguracionPipe) id: number,
    @Req() solicitud: SolicitudAutenticada,
  ) {
    return this.servicio.consultar(sucursalId, zonaId, id, solicitud);
  }

  @Patch(':id')
  @RequierePermiso('sensor', 'actualizar')
  actualizar(
    @Param('sucursalId', IdConfiguracionPipe) sucursalId: number,
    @Param('zonaId', IdConfiguracionPipe) zonaId: number,
    @Param('id', IdConfiguracionPipe) id: number,
    @Body(validarDto) datos: ActualizarSensorDto,
    @Req() solicitud: SolicitudAutenticada,
  ) {
    return this.servicio.actualizar(sucursalId, zonaId, id, datos, solicitud);
  }
}
