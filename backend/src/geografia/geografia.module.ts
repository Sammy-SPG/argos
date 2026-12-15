import { Module } from '@nestjs/common';
import { GeografiaController } from './geografia.controller';

@Module({
  controllers: [GeografiaController],
})
export class GeografiaModule {}
