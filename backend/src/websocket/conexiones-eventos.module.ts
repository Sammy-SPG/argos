import { Module } from '@nestjs/common';
import { ConexionesEventosService } from './conexiones-eventos.service';

@Module({
  providers: [ConexionesEventosService],
  exports: [ConexionesEventosService],
})
export class ConexionesEventosModule {}
