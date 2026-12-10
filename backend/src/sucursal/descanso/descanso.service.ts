import { BadRequestException, Injectable } from '@nestjs/common';
import type { Prisma } from '@backend/generated/prisma/client';
import db from '@backend/libs/db';
import type { SolicitudAutenticada } from '@src/autorizacion/solicitud-autenticada';
import {
  comprobarSucursal,
  transaccionSucursal,
  verificarAlcanceSucursal,
} from '../sucursal-acceso';
import type { ActualizarDescansosDto } from './descanso.dto';

const diasPorMes = [31, 29, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];

@Injectable()
export class DescansoService {
  async listar(sucursalId: number, solicitud: SolicitudAutenticada) {
    verificarAlcanceSucursal(solicitud, sucursalId);
    await comprobarSucursal(sucursalId);
    return this.obtenerFechas(db, sucursalId);
  }

  actualizar(
    sucursalId: number,
    { fechas }: ActualizarDescansosDto,
    solicitud: SolicitudAutenticada,
  ) {
    verificarAlcanceSucursal(solicitud, sucursalId);

    for (const { dia, mes } of fechas) {
      if (dia > diasPorMes[mes - 1]) {
        throw new BadRequestException(
          `El día ${dia} no existe en el mes ${mes}.`,
        );
      }
    }

    return transaccionSucursal(sucursalId, async (tx) => {
      await tx.descansoSucursal.deleteMany({ where: { sucursalId } });
      if (fechas.length > 0) {
        await tx.descansoSucursal.createMany({
          data: fechas.map(({ dia, mes }) => ({ sucursalId, dia, mes })),
        });
      }
      return this.obtenerFechas(tx, sucursalId);
    });
  }

  private async obtenerFechas(
    cliente: Prisma.TransactionClient,
    sucursalId: number,
  ) {
    const fechas = await cliente.descansoSucursal.findMany({
      where: { sucursalId },
      orderBy: [{ mes: 'asc' }, { dia: 'asc' }],
      select: { dia: true, mes: true },
    });
    return { fechas };
  }
}
