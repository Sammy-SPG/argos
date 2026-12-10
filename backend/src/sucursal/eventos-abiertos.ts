import { EstadoEventoSucursal } from '@backend/generated/prisma/enums';

export const estadosEventosAbiertos = [
  EstadoEventoSucursal.pendiente,
  EstadoEventoSucursal.enAtencion,
  EstadoEventoSucursal.confirmado,
];
