import { Module } from '@nestjs/common';
import { ConexionesEventosModule } from '@src/websocket/conexiones-eventos.module';
import { ContactoController } from './contacto/contacto.controller';
import { ContactoService } from './contacto/contacto.service';
import { DescansoController } from './descanso/descanso.controller';
import { DescansoService } from './descanso/descanso.service';
import { HorarioController } from './horario/horario.controller';
import { HorarioService } from './horario/horario.service';
import { SucursalController } from './sucursal.controller';
import { SucursalService } from './sucursal.service';

@Module({
  imports: [ConexionesEventosModule],
  controllers: [
    SucursalController,
    HorarioController,
    DescansoController,
    ContactoController,
  ],
  providers: [
    SucursalService,
    HorarioService,
    DescansoService,
    ContactoService,
  ],
})
export class SucursalModule {}
