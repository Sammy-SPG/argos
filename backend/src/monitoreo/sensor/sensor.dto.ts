import { EstadoSensorZona } from '@backend/generated/prisma/enums';
import { IsIn, IsOptional } from 'class-validator';
import { SiSeEnvia, Texto } from '@src/utils/validacion';

const estadosSensor = [
  EstadoSensorZona.activo,
  EstadoSensorZona.inactivo,
  EstadoSensorZona.mantenimiento,
];

export class CrearSensorDto {
  @Texto()
  tipo!: string;

  @IsOptional()
  @Texto()
  identificadorSenal?: string | null;

  @IsOptional()
  @Texto()
  numeroSerie?: string | null;

  @Texto()
  etiqueta!: string;

  @Texto()
  descripcion!: string;

  @SiSeEnvia()
  @IsIn(estadosSensor)
  estado?: EstadoSensorZona;
}

export class ActualizarSensorDto {
  @SiSeEnvia()
  @Texto()
  tipo?: string;

  @IsOptional()
  @Texto()
  identificadorSenal?: string | null;

  @IsOptional()
  @Texto()
  numeroSerie?: string | null;

  @SiSeEnvia()
  @Texto()
  etiqueta?: string;

  @SiSeEnvia()
  @Texto()
  descripcion?: string;

  @SiSeEnvia()
  @IsIn(estadosSensor)
  estado?: EstadoSensorZona;
}
