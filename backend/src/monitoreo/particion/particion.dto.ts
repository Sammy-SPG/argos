import { EstadoParticionSucursal } from '@backend/generated/prisma/enums';
import { IsEnum } from 'class-validator';
import { SiSeEnvia, Texto } from '@src/utils/validacion';

export class CrearParticionDto {
  @Texto()
  codigoCuenta!: string;

  @Texto()
  numero!: string;

  @SiSeEnvia()
  @IsEnum(EstadoParticionSucursal)
  estado?: EstadoParticionSucursal;
}

export class ActualizarParticionDto {
  @SiSeEnvia()
  @Texto()
  codigoCuenta?: string;

  @SiSeEnvia()
  @Texto()
  numero?: string;

  @SiSeEnvia()
  @IsEnum(EstadoParticionSucursal)
  estado?: EstadoParticionSucursal;
}
