import { Module } from '@nestjs/common';
import { WebsocketModule } from '@src/websocket/websocket.module';
import { RecepcionController } from './recepcion/recepcion.controller';
import { RecepcionService } from './recepcion/recepcion.service';
import { ConsultaEventoController } from './consulta/consulta.controller';
import { ConsultaEventoService } from './consulta/consulta.service';
import { VideoEventoController } from './video/video.controller';
import { VideoEventoService } from './video/video.service';

@Module({
  imports: [WebsocketModule],
  controllers: [
    RecepcionController,
    ConsultaEventoController,
    VideoEventoController,
  ],
  providers: [RecepcionService, ConsultaEventoService, VideoEventoService],
})
export class EventoModule {}
