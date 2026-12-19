import { Module } from '@nestjs/common';
import { AppController } from '@src/app.controller';
import { AppService } from '@src/app.service';
import { AuthModule } from '@src/auth/auth.module';
import { RedisModule } from '@src/redis/redis.module';
import { APP_GUARD } from '@nestjs/core';
import { AuthGuard } from '@src/auth/guards/auth.guard';
import { AutorizacionModule } from '@src/autorizacion/autorizacion.module';
import { PermisosGuard } from '@src/autorizacion/guards/permisos.guard';
import { TestUserModule } from '@src/test/user/test-user.module';
import { habilitarRutasTest } from '@src/test/test.config';
import { UsuarioModule } from './usuario/usuario.module';
import { GeografiaModule } from './geografia/geografia.module';
import { MonitoreoModule } from './monitoreo/monitoreo.module';
import { SucursalModule } from './sucursal/sucursal.module';
import { EventoModule } from './evento/evento.module';

@Module({
  imports: [
    AuthModule,
    RedisModule,
    AutorizacionModule,
    ...(habilitarRutasTest() ? [TestUserModule] : []),
    UsuarioModule,
    SucursalModule,
    MonitoreoModule,
    EventoModule,
    GeografiaModule,
  ],
  controllers: [AppController],
  providers: [
    AppService,
    // El orden garantiza que permisos reciba una sesión ya validada.
    { provide: APP_GUARD, useExisting: AuthGuard },
    { provide: APP_GUARD, useExisting: PermisosGuard },
  ],
})
export class AppModule {}
