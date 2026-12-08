import { EstadoUsuario } from '@backend/generated/prisma/enums';
import { IsEnum, IsNotEmpty, IsOptional, IsString, MaxLength, } from 'class-validator';

/** Filtros opcionales para listar cuentas administrables. */
export class ListarUsuariosDto {
  @IsOptional()
  @IsString({ message: 'El filtro de nombre debe ser texto.' })
  @IsNotEmpty({ message: 'El filtro de nombre no puede estar vacío.' })
  @MaxLength(191, { message: 'El filtro de nombre es demasiado largo.' })
  nombre?: string;

  @IsOptional()
  @IsString({ message: 'El número de control debe ser texto.' })
  @IsNotEmpty({ message: 'El número de control no puede estar vacío.' })
  @MaxLength(191, { message: 'El número de control es demasiado largo.' })
  numeroControl?: string;

  @IsOptional()
  @IsEnum(EstadoUsuario, { message: 'El estado proporcionado no es válido.' })
  estado?: EstadoUsuario;
}