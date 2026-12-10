import { DiaHorarioSemanalSucursal } from '@backend/generated/prisma/enums';
import { Type } from 'class-transformer';
import {
  ArrayMaxSize,
  ArrayMinSize,
  ArrayUnique,
  IsArray,
  IsBoolean,
  IsEnum,
  IsObject,
  IsOptional,
  Matches,
  ValidateNested,
} from 'class-validator';

const horaLocal = /^(?:[01]\d|2[0-3]):[0-5]\d$/;

export class DiaHorarioDto {
  @IsEnum(DiaHorarioSemanalSucursal)
  dia!: DiaHorarioSemanalSucursal;

  @IsBoolean()
  laborable!: boolean;

  @IsOptional()
  @Matches(horaLocal)
  entrada?: string | null;

  @IsOptional()
  @Matches(horaLocal)
  salida?: string | null;
}

export class ActualizarHorarioDto {
  @IsArray()
  @ArrayMinSize(7)
  @ArrayMaxSize(7)
  @ArrayUnique((fila: DiaHorarioDto | null) => fila?.dia)
  @IsObject({ each: true })
  @ValidateNested({ each: true })
  @Type(() => DiaHorarioDto)
  dias!: DiaHorarioDto[];
}
