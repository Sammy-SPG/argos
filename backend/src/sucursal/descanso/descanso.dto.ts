import { Type } from 'class-transformer';
import {
  ArrayMaxSize,
  ArrayUnique,
  IsArray,
  IsInt,
  IsObject,
  Max,
  Min,
  ValidateNested,
} from 'class-validator';

export class FechaDescansoDto {
  @IsInt()
  @Min(1)
  @Max(31)
  dia!: number;

  @IsInt()
  @Min(1)
  @Max(12)
  mes!: number;
}

export class ActualizarDescansosDto {
  @IsArray()
  @ArrayMaxSize(366)
  @ArrayUnique(
    (fecha: FechaDescansoDto | null) => `${fecha?.mes}/${fecha?.dia}`,
  )
  @IsObject({ each: true })
  @ValidateNested({ each: true })
  @Type(() => FechaDescansoDto)
  fechas!: FechaDescansoDto[];
}
