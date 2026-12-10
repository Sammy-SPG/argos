import { BadRequestException, Injectable } from '@nestjs/common';
import type { HorarioSemanalSucursal } from '@backend/generated/prisma/client';
import { DiaHorarioSemanalSucursal } from '@backend/generated/prisma/enums';
import type { SolicitudAutenticada } from '@src/autorizacion/solicitud-autenticada';
import {
  transaccionSucursal,
  verificarAlcanceSucursal,
} from '../sucursal-acceso';
import type { ActualizarHorarioDto } from './horario.dto';

export function presentarHorario(horarios: HorarioSemanalSucursal[]) {
  const porDia = new Map(horarios.map((horario) => [horario.dia, horario]));
  return Object.values(DiaHorarioSemanalSucursal).map((dia) => {
    const horario = porDia.get(dia);
    return {
      dia,
      laborable: horario !== undefined,
      entrada: horario?.entrada.toISOString().slice(11, 16) ?? null,
      salida: horario?.salida.toISOString().slice(11, 16) ?? null,
    };
  });
}

@Injectable()
export class HorarioService {
  actualizar(
    sucursalId: number,
    { dias }: ActualizarHorarioDto,
    solicitud: SolicitudAutenticada,
  ) {
    verificarAlcanceSucursal(solicitud, sucursalId);

    const horarios = dias.flatMap(({ dia, laborable, entrada, salida }) => {
      if (!laborable) {
        if (entrada != null || salida != null) {
          throw new BadRequestException(
            `${dia} es un día no laborable y no debe tener horas.`,
          );
        }
        return [];
      }
      if (!entrada || !salida || entrada >= salida) {
        throw new BadRequestException(
          `La salida de ${dia} debe ser posterior a la entrada en la misma fecha.`,
        );
      }
      return [
        {
          sucursalId,
          dia,
          entrada: new Date(`1970-01-01T${entrada}:00Z`),
          salida: new Date(`1970-01-01T${salida}:00Z`),
        },
      ];
    });

    return transaccionSucursal(sucursalId, async (tx) => {
      await tx.horarioSemanalSucursal.deleteMany({ where: { sucursalId } });
      if (horarios.length > 0)
        await tx.horarioSemanalSucursal.createMany({ data: horarios });
      const guardados = await tx.horarioSemanalSucursal.findMany({
        where: { sucursalId },
      });
      return { dias: presentarHorario(guardados) };
    });
  }
}
