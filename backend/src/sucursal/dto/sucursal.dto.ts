import { EstadoSucursal } from '@backend/generated/prisma/enums';
import { Allow, IsEnum, IsInt, Matches, Max, Min } from 'class-validator';
import { MAX_ID, SiSeEnvia, Texto } from '@src/utils/validacion';

export class CrearSucursalDto {
  @Texto()
  nombre!: string;

  @IsInt()
  @Min(1)
  @Max(MAX_ID)
  municipioId!: number;

  @Texto(30)
  calle!: string;

  @Texto(10)
  numero!: string;

  @Texto(30)
  colonia!: string;

  @Matches(/^\d{5}$/)
  cp!: string;

  @Allow()
  zonaHoraria?: unknown;

  @SiSeEnvia()
  @IsEnum(EstadoSucursal)
  estado?: EstadoSucursal;
}

export class ActualizarSucursalDto {
  @SiSeEnvia()
  @Texto()
  nombre?: string;

  @SiSeEnvia()
  @IsInt()
  @Min(1)
  @Max(MAX_ID)
  municipioId?: number;

  @SiSeEnvia()
  @Texto(30)
  calle?: string;

  @SiSeEnvia()
  @Texto(10)
  numero?: string;

  @SiSeEnvia()
  @Texto(30)
  colonia?: string;

  @SiSeEnvia()
  @Matches(/^\d{5}$/)
  cp?: string;

  @Allow()
  zonaHoraria?: unknown;
}

export class EstadoSucursalDto {
  @IsEnum(EstadoSucursal)
  estado!: EstadoSucursal;
}

export class ListarSucursalesDto {
  @SiSeEnvia()
  @Texto()
  nombre?: string;

  @SiSeEnvia()
  @IsEnum(EstadoSucursal)
  estado?: EstadoSucursal;
}
