import {
  AnomaliaEventoSucursal,
  RolContactoSucursal,
} from '@backend/generated/prisma/enums';
import {
  ArrayUnique,
  IsArray,
  IsEmail,
  IsEnum,
  IsOptional,
  Matches,
  MaxLength,
} from 'class-validator';
import { SiSeEnvia, Texto } from '@src/utils/validacion';

export class CrearContactoDto {
  @Texto()
  nombre!: string;

  @Matches(/^\d{10}$/)
  telefono!: string;

  @IsOptional()
  @IsEmail()
  @MaxLength(60)
  correo?: string | null;

  @IsEnum(RolContactoSucursal)
  rol!: RolContactoSucursal;

  @SiSeEnvia()
  @IsArray()
  @ArrayUnique()
  @IsEnum(AnomaliaEventoSucursal, { each: true })
  anomalias?: AnomaliaEventoSucursal[];
}

export class ActualizarContactoDto {
  @SiSeEnvia()
  @Texto()
  nombre?: string;

  @SiSeEnvia()
  @Matches(/^\d{10}$/)
  telefono?: string;

  @IsOptional()
  @IsEmail()
  @MaxLength(60)
  correo?: string | null;

  @SiSeEnvia()
  @IsEnum(RolContactoSucursal)
  rol?: RolContactoSucursal;

  @SiSeEnvia()
  @IsArray()
  @ArrayUnique()
  @IsEnum(AnomaliaEventoSucursal, { each: true })
  anomalias?: AnomaliaEventoSucursal[];
}
