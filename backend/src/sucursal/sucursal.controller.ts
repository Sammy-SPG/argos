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
import {
  ActualizarSucursalDto,
  CrearSucursalDto,
  EstadoSucursalDto,
  ListarSucursalesDto,
} from './dto/sucursal.dto';
import { SucursalService } from './sucursal.service';
import { IdConfiguracionPipe, validarDto } from '@src/utils/validacion';

@Controller('sucursales')
export class SucursalController {
  constructor(
    @Inject(SucursalService) private readonly servicio: SucursalService,
  ) {}

  @Post()
  @RequierePermiso('sucursal', 'crear')
  crear(
    @Body(validarDto) datos: CrearSucursalDto,
    @Req() solicitud: SolicitudAutenticada,
  ) {
    return this.servicio.crear(datos, solicitud);
  }

  @Get()
  @RequierePermiso('sucursal', 'listar')
  listar(
    @Query(validarDto) filtros: ListarSucursalesDto,
    @Req() solicitud: SolicitudAutenticada,
  ) {
    return this.servicio.listar(filtros, solicitud);
  }

  @Get(':id')
  @RequierePermiso('sucursal', 'consultar')
  consultar(
    @Param('id', IdConfiguracionPipe) id: number,
    @Req() solicitud: SolicitudAutenticada,
  ) {
    return this.servicio.consultar(id, solicitud);
  }

  @Patch(':id')
  @RequierePermiso('sucursal', 'actualizar')
  actualizar(
    @Param('id', IdConfiguracionPipe) id: number,
    @Body(validarDto) datos: ActualizarSucursalDto,
    @Req() solicitud: SolicitudAutenticada,
  ) {
    return this.servicio.actualizar(id, datos, solicitud);
  }

  @Patch(':id/estado')
  @RequierePermiso('sucursal_estado', 'actualizar')
  actualizarEstado(
    @Param('id', IdConfiguracionPipe) id: number,
    @Body(validarDto) datos: EstadoSucursalDto,
    @Req() solicitud: SolicitudAutenticada,
  ) {
    return this.servicio.actualizarEstado(id, datos.estado, solicitud);
  }
}
