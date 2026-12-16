import { Module } from '@nestjs/common';
import { AutorizacionModule } from '@src/autorizacion/autorizacion.module';
import { UsuarioController } from './usuario.controller';
import { UsuarioService } from './usuario.service';

@Module({
  imports: [AutorizacionModule],
  controllers: [UsuarioController],
  providers: [UsuarioService],
})
export class UsuarioModule {}
