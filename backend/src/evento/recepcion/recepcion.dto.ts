import { Type } from 'class-transformer';
import {
  ArrayMaxSize,
  Equals,
  IsArray,
  IsDefined,
  IsIn,
  IsISO8601,
  IsObject,
  IsString,
  IsUUID,
  Matches,
  MaxLength,
  ValidateIf,
  ValidateNested,
} from 'class-validator';
import { Texto } from '@src/utils/validacion';

// El contrato exige que los campos anulables aparezcan explícitamente como null.
const Nulable = () => ValidateIf((_objeto, valor: unknown) => valor !== null);
const fechaUtc = /^[1-9]\d{3}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}\.\d{3}Z$/;

class TramaOriginalDto {
  @Nulable()
  @Matches(/^[0-9a-f]{1,6}$/i)
  receptor!: string | null;

  @Matches(/^[0-9a-f]{1,6}$/i)
  prefijo!: string;

  @Matches(/^\d{4}$/)
  secuencia!: string;

  @Matches(/^[0-9a-f]{3,16}$/i)
  cuenta!: string;

  @Nulable()
  @Matches(/^\d{1,4095}$/)
  particion!: string | null;

  @Nulable()
  @Matches(/^\d{1,4095}$/)
  referencia!: string | null;

  @Nulable()
  @Matches(/^(?:[A-Z]{2}|\d{3})$/)
  codigo!: string | null;

  @Nulable()
  @Matches(/^[NOR136]$/)
  calificador!: string | null;

  @IsString()
  @MaxLength(4095)
  contenido!: string;

  @IsArray()
  @ArrayMaxSize(2048)
  @IsString({ each: true })
  @MaxLength(4095, { each: true })
  datosExtendidos!: string[];

  @Nulable()
  @Matches(/^\d{2}:\d{2}:\d{2},\d{2}-\d{2}-\d{4}$/)
  marcaTiempo!: string | null;

  @Matches(/^(?:[0-9a-f]{2}){1,4105}$/i)
  tramaHex!: string;
}

export class EventoNormalizadoDto {
  @Equals(1)
  version!: 1;

  @IsUUID('4')
  idRecepcion!: string;

  @Texto()
  origen!: string;

  @Equals('DC-09')
  protocolo!: 'DC-09';

  @IsIn(['NULL', 'SIA-DCS', 'ADM-CID'])
  formato!: 'NULL' | 'SIA-DCS' | 'ADM-CID';

  @Matches(/^[0-9A-F]{3,16}$/)
  cuenta!: string;

  @Nulable()
  @Matches(/^(?:\d{2}|[1-9]\d{2,190})$/)
  particion!: string | null;

  @Nulable()
  @Matches(/^(?:\d{3}|[1-9]\d{3,190})$/)
  zona!: string | null;

  @IsIn(['intrusion', 'supervision', 'desconocida'])
  tipoSenal!: 'intrusion' | 'supervision' | 'desconocida';

  @Nulable()
  @IsIn(['activacion', 'restauracion'])
  accion!: 'activacion' | 'restauracion' | null;

  @Nulable()
  @Matches(fechaUtc)
  @IsISO8601({ strict: true, strictSeparator: true })
  ocurrido!: string | null;

  @Matches(fechaUtc)
  @IsISO8601({ strict: true, strictSeparator: true })
  recibido!: string;

  @IsDefined()
  @IsObject()
  @ValidateNested()
  @Type(() => TramaOriginalDto)
  original!: TramaOriginalDto;
}
