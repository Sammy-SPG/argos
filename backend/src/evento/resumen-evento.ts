import type { Prisma } from '@backend/generated/prisma/client';
import { EstadoEventoSucursal } from '@backend/generated/prisma/enums';

export const seleccionarSucursal = {
  id: true,
  nombre: true,
  zonaHoraria: true,
} as const;

export const seleccionarResumen = {
  id: true,
  tipo: true,
  anomalia: true,
  estado: true,
  creado: true,
  sucursal: { select: seleccionarSucursal },
  zonaParticion: {
    select: { id: true, sucursalId: true, numero: true, nombre: true },
  },
  recepciones: {
    orderBy: { id: 'asc' },
    take: 1,
    select: {
      ocurrido: true,
      recibido: true,
    },
  },
  atenciones: {
    where: { vigente: true },
    take: 1,
    select: { usuario: { select: { id: true, nombre: true, apellido: true } } },
  },
} satisfies Prisma.EventoSucursalSelect;

type Resumen = Prisma.EventoSucursalGetPayload<{
  select: typeof seleccionarResumen;
}>;

function estadoPublico(estado: EstadoEventoSucursal) {
  return estado === EstadoEventoSucursal.enAtencion ? 'en_atencion' : estado;
}

export function fechaLocal(fecha: Date, zonaHoraria: string) {
  const dia = new Intl.DateTimeFormat('es-MX', {
    timeZone: zonaHoraria,
    day: 'numeric',
    month: 'long',
    year: 'numeric',
  }).format(fecha);
  const hora = new Intl.DateTimeFormat('es-MX', {
    timeZone: zonaHoraria,
    hour: '2-digit',
    minute: '2-digit',
    hourCycle: 'h23',
  }).format(fecha);
  return `${dia} · ${hora} h`;
}

export function presentarResumen(evento: Resumen) {
  const primera = evento.recepciones[0];
  const fecha = primera?.ocurrido ?? primera?.recibido ?? evento.creado;
  const { id, numero, nombre } = evento.zonaParticion;
  return {
    id: evento.id,
    tipo: evento.tipo,
    anomalia: evento.anomalia,
    estado: estadoPublico(evento.estado),
    fecha,
    fechaHora: fechaLocal(fecha, evento.sucursal.zonaHoraria),
    sucursal: evento.sucursal,
    zona: { id, numero, nombre },
    encargado: evento.atenciones[0]?.usuario ?? null,
  };
}

export type ResumenEvento = ReturnType<typeof presentarResumen>;
