import { Controller, Get, Param, ParseIntPipe, Req } from '@nestjs/common';
import { RequierePermiso } from '@src/autorizacion/decorators/requiere-permiso.decorator';
import db from '@backend/libs/db';

@Controller('geografia')
export class GeografiaController {
  @Get('estados')
  @RequierePermiso('estado', 'listar')
  async listarEstados() {
    return db.estado.findMany({
      select: { id: true, nombre: true },
      orderBy: { nombre: 'asc' },
    });
  }

  @Get('estados/:estadoId/municipios')
  @RequierePermiso('municipio', 'listar')
  async listarMunicipios(
    @Param('estadoId', ParseIntPipe) estadoId: number,
  ) {
    return db.municipio.findMany({
      where: { estadoId },
      select: { id: true, nombre: true },
      orderBy: { nombre: 'asc' },
    });
  }
}
