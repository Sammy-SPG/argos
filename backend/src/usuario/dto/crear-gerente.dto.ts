import { Type } from 'class-transformer';
import { IsInt, Min } from 'class-validator';
import { CrearUsuarioBaseDto } from './crear-usuario-base.dto';

/** Datos necesarios para dar de alta una cuenta de gerente en una sucursal. */
export class CrearGerenteDto extends CrearUsuarioBaseDto {
    @Type(() => Number)
    @IsInt({ message: 'El identificador de sucursal debe ser un número entero.' })
    @Min(1, { message: 'El identificador de sucursal debe ser mayor a 0.' })
    sucursalId!: number;
}