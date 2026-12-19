import { Module } from '@nestjs/common';
import { AuthModule } from '@src/auth/auth.module';
import { AutorizacionModule } from '@src/autorizacion/autorizacion.module';
import { ConexionesEventosModule } from './conexiones-eventos.module';
import { EventosGateway } from './eventos.gateway';

@Module({
  imports: [AuthModule, AutorizacionModule, ConexionesEventosModule],
  providers: [EventosGateway],
  exports: [EventosGateway],
})
export class WebsocketModule {}
