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
import { ActualizarParticionDto, CrearParticionDto } from './particion.dto';
import { ParticionService } from './particion.service';

@Controller('sucursales/:sucursalId/particiones')
export class ParticionController {
  constructor(
    @Inject(ParticionService) private readonly servicio: ParticionService,
  ) {}

  @Post()
  @RequierePermiso('particion', 'crear')
  crear(
    @Param('sucursalId', IdConfiguracionPipe) sucursalId: number,
    @Body(validarDto) datos: CrearParticionDto,
    @Req() solicitud: SolicitudAutenticada,
  ) {
    return this.servicio.crear(sucursalId, datos, solicitud);
  }

  @Get()
  @RequierePermiso('particion', 'listar')
  listar(
    @Param('sucursalId', IdConfiguracionPipe) sucursalId: number,
    @Req() solicitud: SolicitudAutenticada,
  ) {
    return this.servicio.listar(sucursalId, solicitud);
  }

  @Get(':id')
  @RequierePermiso('particion', 'consultar')
  consultar(
    @Param('sucursalId', IdConfiguracionPipe) sucursalId: number,
    @Param('id', IdConfiguracionPipe) id: number,
    @Req() solicitud: SolicitudAutenticada,
  ) {
    return this.servicio.consultar(sucursalId, id, solicitud);
  }

  @Patch(':id')
  @RequierePermiso('particion', 'actualizar')
  actualizar(
    @Param('sucursalId', IdConfiguracionPipe) sucursalId: number,
    @Param('id', IdConfiguracionPipe) id: number,
    @Body(validarDto) datos: ActualizarParticionDto,
    @Req() solicitud: SolicitudAutenticada,
  ) {
    return this.servicio.actualizar(sucursalId, id, datos, solicitud);
  }
}
