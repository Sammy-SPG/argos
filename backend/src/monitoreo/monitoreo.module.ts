import { Module } from '@nestjs/common';
import { ParticionController } from './particion/particion.controller';
import { ParticionService } from './particion/particion.service';
import { SensorController } from './sensor/sensor.controller';
import { SensorService } from './sensor/sensor.service';
import { ZonaController } from './zona/zona.controller';
import { ZonaService } from './zona/zona.service';

@Module({
  controllers: [ParticionController, ZonaController, SensorController],
  providers: [ParticionService, ZonaService, SensorService],
})
export class MonitoreoModule {}
