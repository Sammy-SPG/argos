import { RolUsuario } from '@backend/generated/prisma/enums';
import { MAX_ID, SiSeEnvia, Texto } from '@src/utils/validacion';
import { IsEnum, IsInt, Max, Min } from 'class-validator';

export class ActualizarUsuarioDto {
  @SiSeEnvia()
  @Texto()
  nombre?: string;

  @SiSeEnvia()
  @Texto()
  apellido?: string;

  @SiSeEnvia()
  @Texto()
  numeroControl?: string;

  @SiSeEnvia()
  @IsEnum(RolUsuario)
  rol?: RolUsuario;

  @SiSeEnvia()
  @IsInt()
  @Min(1)
  @Max(MAX_ID)
  sucursalId?: number;
}
