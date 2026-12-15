import { IsIn, IsNotEmpty } from 'class-validator';

/**
 * Cambio de estado de una cuenta administrable.
 * Solo activo/inactivo: el estado bloqueado lo gestiona el control
 * de intentos fallidos de autenticación, no una edición manual.
 */
export class ActualizarEstadoUsuarioDto {
  @IsIn(['activo', 'inactivo'], {
    message: 'El estado solo puede ser activo o inactivo.',
  })
  @IsNotEmpty({ message: 'El estado es obligatorio.' })
  estado!: 'activo' | 'inactivo';
}
