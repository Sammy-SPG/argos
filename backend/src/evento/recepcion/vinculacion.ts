import type { Prisma } from '@backend/generated/prisma/client';
import {
  EstadoParticionSucursal,
  EstadoSucursal,
  EstadoZonaParticion,
} from '@backend/generated/prisma/enums';
import type { EventoNormalizadoDto } from './recepcion.dto';

export function normalizarNumero(
  numero: string | null,
  longitud: number,
): string | null {
  if (numero === null || !/^\d+$/.test(numero)) return null;
  return numero.replace(/^0+(?=\d)/, '').padStart(longitud, '0');
}

type Vinculacion =
  { sucursalId: number; zonaId: number | null } | { error: string };

export async function vincularSenal(
  tx: Prisma.TransactionClient,
  datos: EventoNormalizadoDto,
): Promise<Vinculacion> {
  const coincidencias = await tx.particionSucursal.findMany({
    where: { codigoCuenta: datos.cuenta },
    include: { sucursal: { select: { estado: true } } },
  });
  const particiones = coincidencias.filter(
    (particion) => particion.codigoCuenta.toUpperCase() === datos.cuenta,
  );
  const sucursales = new Set(particiones.map(({ sucursalId }) => sucursalId));
  if (sucursales.size === 0) return { error: 'Cuenta de alarma desconocida.' };
  if (sucursales.size > 1)
    return { error: 'Cuenta de alarma asignada a varias sucursales.' };

  const { sucursalId, sucursal } = particiones[0];
  if (sucursal.estado !== EstadoSucursal.activa)
    return { error: 'La sucursal está inactiva.' };
  if (datos.tipoSenal === 'supervision') return { sucursalId, zonaId: null };
  if (datos.particion === null)
    return { error: 'La señal no identifica una partición.' };

  const candidatas = particiones.filter(
    ({ numero }) => normalizarNumero(numero, 2) === datos.particion,
  );
  if (candidatas.length !== 1) {
    return {
      error: candidatas.length
        ? 'Partición ambigua.'
        : 'Partición desconocida.',
    };
  }
  const particion = candidatas[0];
  if (particion.estado !== EstadoParticionSucursal.activa)
    return { error: 'La partición está inactiva.' };
  if (datos.zona === null) return { error: 'La señal no identifica una zona.' };

  const zonas = await tx.zonaParticion.findMany({
    where: { particionId: particion.id },
  });
  const candidatasZona = zonas.filter(
    ({ numero }) => normalizarNumero(numero, 3) === datos.zona,
  );
  if (candidatasZona.length !== 1) {
    return {
      error: candidatasZona.length ? 'Zona ambigua.' : 'Zona desconocida.',
    };
  }
  const zona = candidatasZona[0];
  if (zona.sucursalId !== sucursalId)
    return { error: 'La zona pertenece a otra sucursal.' };
  if (zona.estado !== EstadoZonaParticion.activa)
    return { error: 'La zona está inactiva.' };
  return { sucursalId, zonaId: zona.id };
}
