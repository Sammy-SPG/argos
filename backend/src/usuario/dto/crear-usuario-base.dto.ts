import { IsByteLength, IsNotEmpty, IsString, MaxLength, } from 'class-validator';

/** Campos base compartidos para el alta de cuentas de usuario. */
export class CrearUsuarioBaseDto {
  @IsString({ message: 'El nombre debe ser texto.' })
  @IsNotEmpty({ message: 'El nombre es obligatorio.' })
  @MaxLength(191, { message: 'El nombre es demasiado largo.' })
  nombre!: string;

  @IsString({ message: 'El apellido debe ser texto.' })
  @IsNotEmpty({ message: 'El apellido es obligatorio.' })
  @MaxLength(191, { message: 'El apellido es demasiado largo.' })
  apellido!: string;

  @IsString({ message: 'El número de control debe ser texto.' })
  @IsNotEmpty({ message: 'El número de control es obligatorio.' })
  @MaxLength(191, { message: 'El número de control es demasiado largo.' })
  numeroControl!: string;

  // bcrypt admite hasta 72 bytes; el límite evita truncar contraseñas UTF-8.
  @IsString({ message: 'La contraseña debe ser texto.' })
  @IsByteLength(1, 72, {
    message: 'La contraseña debe ocupar entre 1 y 72 bytes.',
  })
  contrasena!: string;
}