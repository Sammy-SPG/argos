import {
  applyDecorators,
  BadRequestException,
  ValidationPipe,
  type PipeTransform,
} from '@nestjs/common';
import { Transform } from 'class-transformer';
import { IsString, Matches, MaxLength, ValidateIf } from 'class-validator';

export const validarDto = new ValidationPipe({
  transform: true,
  whitelist: true,
  forbidNonWhitelisted: true,
});

export const MAX_ID = 2_147_483_647;

export class IdConfiguracionPipe implements PipeTransform<string, number> {
  transform(valor: string): number {
    const id = Number(valor);
    if (
      !/^\d+$/.test(valor) ||
      !Number.isInteger(id) ||
      id < 1 ||
      id > MAX_ID
    ) {
      throw new BadRequestException(
        'El identificador debe ser un entero positivo.',
      );
    }
    return id;
  }
}

export const SiSeEnvia = () =>
  ValidateIf((_objeto, valor: unknown) => valor !== undefined);

export const Texto = (longitud = 191) =>
  applyDecorators(
    Transform(({ value }) =>
      typeof value === 'string' ? value.trim() : value,
    ),
    IsString(),
    Matches(/\S/),
    MaxLength(longitud),
  );
