import { ForbiddenException, NotFoundException } from '@nestjs/common';
import type { Prisma } from '@backend/generated/prisma/client';
import db from '@backend/libs/db';
import type { SolicitudAutenticada } from '@src/autorizacion/solicitud-autenticada';

export function verificarAlcanceSucursal(
  solicitud: SolicitudAutenticada,
  sucursalId: number,
) {
  const { alcance } = solicitud.permisoAutorizado;
  if (alcance === 'global') return;
  if (alcance === 'asignado' && solicitud.sesion.sucursalId === sucursalId)
    return;

  throw new ForbiddenException(
    'La sucursal está fuera del alcance autorizado.',
  );
}

export async function comprobarSucursal(sucursalId: number) {
  const sucursal = await db.sucursal.findUnique({
    where: { id: sucursalId },
    select: { id: true },
  });
  if (!sucursal) throw new NotFoundException('La sucursal no existe.');
}

export function transaccionSucursal<T>(
  sucursalId: number,
  ejecutar: (tx: Prisma.TransactionClient) => Promise<T>,
) {
  return db.$transaction(
    async (tx) => {
      // El bloqueo serializa las ediciones de configuración de una sucursal.
      const filas = await tx.$queryRaw<{ id: number }[]>`
      SELECT id FROM sucursal WHERE id = ${sucursalId} FOR UPDATE
    `;
      if (filas.length === 0)
        throw new NotFoundException('La sucursal no existe.');
      return ejecutar(tx);
    },
    { isolationLevel: 'ReadCommitted' },
  );
}
