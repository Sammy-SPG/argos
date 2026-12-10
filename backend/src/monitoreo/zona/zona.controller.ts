import {
  Body,
  Controller,
  Get,
  Inject,
  Param,
  Patch,
  Post,
  Query,
  Req,
} from '@nestjs/common';
import { RequierePermiso } from '@src/autorizacion/decorators/requiere-permiso.decorator';
import type { SolicitudAutenticada } from '@src/autorizacion/solicitud-autenticada';
import { IdConfiguracionPipe, validarDto } from '@src/utils/validacion';
import { ActualizarZonaDto, CrearZonaDto, ListarZonasDto } from './zona.dto';
import { ZonaService } from './zona.service';

@Controller('sucursales/:sucursalId/zonas')
export class ZonaController {
  constructor(@Inject(ZonaService) private readonly servicio: ZonaService) {}

  @Post()
  @RequierePermiso('zona', 'crear')
  crear(
    @Param('sucursalId', IdConfiguracionPipe) sucursalId: number,
    @Body(validarDto) datos: CrearZonaDto,
    @Req() solicitud: SolicitudAutenticada,
  ) {
    return this.servicio.crear(sucursalId, datos, solicitud);
  }

  @Get()
  @RequierePermiso('zona', 'listar')
  listar(
    @Param('sucursalId', IdConfiguracionPipe) sucursalId: number,
    @Query(validarDto) filtros: ListarZonasDto,
    @Req() solicitud: SolicitudAutenticada,
  ) {
    return this.servicio.listar(sucursalId, filtros, solicitud);
  }

  @Get(':id')
  @RequierePermiso('zona', 'consultar')
  consultar(
    @Param('sucursalId', IdConfiguracionPipe) sucursalId: number,
    @Param('id', IdConfiguracionPipe) id: number,
    @Req() solicitud: SolicitudAutenticada,
  ) {
    return this.servicio.consultar(sucursalId, id, solicitud);
  }

  @Patch(':id')
  @RequierePermiso('zona', 'actualizar')
  actualizar(
    @Param('sucursalId', IdConfiguracionPipe) sucursalId: number,
    @Param('id', IdConfiguracionPipe) id: number,
    @Body(validarDto) datos: ActualizarZonaDto,
    @Req() solicitud: SolicitudAutenticada,
  ) {
    return this.servicio.actualizar(sucursalId, id, datos, solicitud);
  }
}
