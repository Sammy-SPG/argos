import {
  Body,
  Controller,
  Delete,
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
import { ActualizarContactoDto, CrearContactoDto } from './contacto.dto';
import { ContactoService } from './contacto.service';

@Controller('sucursales/:sucursalId/contactos')
export class ContactoController {
  constructor(
    @Inject(ContactoService) private readonly servicio: ContactoService,
  ) {}

  @Post()
  @RequierePermiso('contacto_sucursal', 'crear')
  crear(
    @Param('sucursalId', IdConfiguracionPipe) sucursalId: number,
    @Body(validarDto) datos: CrearContactoDto,
    @Req() solicitud: SolicitudAutenticada,
  ) {
    return this.servicio.crear(sucursalId, datos, solicitud);
  }

  @Get()
  @RequierePermiso('contacto_sucursal', 'listar')
  listar(
    @Param('sucursalId', IdConfiguracionPipe) sucursalId: number,
    @Req() solicitud: SolicitudAutenticada,
  ) {
    return this.servicio.listar(sucursalId, solicitud);
  }

  @Get(':id')
  @RequierePermiso('contacto_sucursal', 'consultar')
  consultar(
    @Param('sucursalId', IdConfiguracionPipe) sucursalId: number,
    @Param('id', IdConfiguracionPipe) id: number,
    @Req() solicitud: SolicitudAutenticada,
  ) {
    return this.servicio.consultar(sucursalId, id, solicitud);
  }

  @Patch(':id')
  @RequierePermiso('contacto_sucursal', 'actualizar')
  actualizar(
    @Param('sucursalId', IdConfiguracionPipe) sucursalId: number,
    @Param('id', IdConfiguracionPipe) id: number,
    @Body(validarDto) datos: ActualizarContactoDto,
    @Req() solicitud: SolicitudAutenticada,
  ) {
    return this.servicio.actualizar(sucursalId, id, datos, solicitud);
  }

  @Delete(':id')
  @RequierePermiso('contacto_sucursal', 'eliminar')
  retirar(
    @Param('sucursalId', IdConfiguracionPipe) sucursalId: number,
    @Param('id', IdConfiguracionPipe) id: number,
    @Req() solicitud: SolicitudAutenticada,
  ) {
    return this.servicio.retirar(sucursalId, id, solicitud);
  }
}
