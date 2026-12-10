import { EstadoZonaParticion } from '@backend/generated/prisma/enums';
import { Transform } from 'class-transformer';
import { IsEnum, IsInt, IsOptional, Max, Min } from 'class-validator';
import { MAX_ID, SiSeEnvia, Texto } from '@src/utils/validacion';

export class CrearZonaDto {
  @IsOptional()
  @IsInt()
  @Min(1)
  @Max(MAX_ID)
  particionId?: number | null;

  @Texto()
  tipo!: string;

  @Texto()
  nombre!: string;

  @Texto()
  numero!: string;

  @Texto()
  descripcion!: string;

  @SiSeEnvia()
  @IsEnum(EstadoZonaParticion)
  estado?: EstadoZonaParticion;
}

export class ActualizarZonaDto {
  @IsOptional()
  @IsInt()
  @Min(1)
  @Max(MAX_ID)
  particionId?: number | null;

  @SiSeEnvia()
  @Texto()
  tipo?: string;

  @SiSeEnvia()
  @Texto()
  nombre?: string;

  @SiSeEnvia()
  @Texto()
  numero?: string;

  @SiSeEnvia()
  @Texto()
  descripcion?: string;

  @SiSeEnvia()
  @IsEnum(EstadoZonaParticion)
  estado?: EstadoZonaParticion;
}

export class ListarZonasDto {
  @SiSeEnvia()
  @Transform(({ value }) =>
    typeof value === 'string' && /^\d+$/.test(value) ? Number(value) : value,
  )
  @IsInt()
  @Min(1)
  @Max(MAX_ID)
  particionId?: number;
}
