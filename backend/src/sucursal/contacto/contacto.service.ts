import { Injectable, NotFoundException } from '@nestjs/common';
import type { Prisma } from '@backend/generated/prisma/client';
import db from '@backend/libs/db';
import type { SolicitudAutenticada } from '@src/autorizacion/solicitud-autenticada';
import { estadosEventosAbiertos } from '../eventos-abiertos';
import {
  comprobarSucursal,
  transaccionSucursal,
  verificarAlcanceSucursal,
} from '../sucursal-acceso';
import type { ActualizarContactoDto, CrearContactoDto } from './contacto.dto';

const incluirAnomalias = { anomalias: { select: { anomalia: true } } } as const;
type ContactoConAnomalias = Prisma.ContactoSucursalGetPayload<{
  include: typeof incluirAnomalias;
}>;

function presentarContacto({ anomalias, ...contacto }: ContactoConAnomalias) {
  return { ...contacto, anomalias: anomalias.map(({ anomalia }) => anomalia) };
}

@Injectable()
export class ContactoService {
  crear(
    sucursalId: number,
    { anomalias = [], ...datos }: CrearContactoDto,
    solicitud: SolicitudAutenticada,
  ) {
    verificarAlcanceSucursal(solicitud, sucursalId);
    return transaccionSucursal(sucursalId, async (tx) => {
      const contacto = await tx.contactoSucursal.create({
        data: {
          ...datos,
          sucursalId,
          anomalias: { create: anomalias.map((anomalia) => ({ anomalia })) },
        },
        include: incluirAnomalias,
      });
      return presentarContacto(contacto);
    });
  }

  async listar(sucursalId: number, solicitud: SolicitudAutenticada) {
    verificarAlcanceSucursal(solicitud, sucursalId);
    await comprobarSucursal(sucursalId);
    const contactos = await db.contactoSucursal.findMany({
      where: { sucursalId, activo: true },
      orderBy: [{ nombre: 'asc' }, { id: 'asc' }],
      include: incluirAnomalias,
    });
    return contactos.map(presentarContacto);
  }

  async consultar(
    sucursalId: number,
    id: number,
    solicitud: SolicitudAutenticada,
  ) {
    verificarAlcanceSucursal(solicitud, sucursalId);
    return presentarContacto(await this.obtenerContacto(db, sucursalId, id));
  }

  actualizar(
    sucursalId: number,
    id: number,
    { anomalias, ...datos }: ActualizarContactoDto,
    solicitud: SolicitudAutenticada,
  ) {
    verificarAlcanceSucursal(solicitud, sucursalId);
    return transaccionSucursal(sucursalId, async (tx) => {
      const contacto = await this.obtenerContacto(tx, sucursalId, id);
      if (!contacto.activo)
        throw new NotFoundException('El contacto activo no existe.');

      if (anomalias !== undefined) {
        await tx.anomaliaContactoSucursal.deleteMany({
          where: { contactoId: id },
        });
      }
      const actualizado = await tx.contactoSucursal.update({
        where: { id },
        data: {
          ...datos,
          anomalias:
            anomalias === undefined
              ? undefined
              : { create: anomalias.map((anomalia) => ({ anomalia })) },
        },
        include: incluirAnomalias,
      });
      return presentarContacto(actualizado);
    });
  }

  retirar(sucursalId: number, id: number, solicitud: SolicitudAutenticada) {
    verificarAlcanceSucursal(solicitud, sucursalId);
    return transaccionSucursal(sucursalId, async (tx) => {
      const contacto = await this.obtenerContacto(tx, sucursalId, id);
      if (contacto.activo) {
        await tx.contactoSucursal.update({
          where: { id },
          data: { activo: false },
        });
      }

      const anomalias = contacto.anomalias.map(({ anomalia }) => anomalia);
      const cobertura = await tx.anomaliaContactoSucursal.findMany({
        where: {
          anomalia: { in: anomalias },
          contacto: { sucursalId, activo: true },
        },
        distinct: ['anomalia'],
        select: { anomalia: true },
      });
      const cubiertas = new Set(cobertura.map(({ anomalia }) => anomalia));
      const eventosSinContacto = await tx.eventoSucursal.count({
        where: {
          sucursalId,
          estado: { in: estadosEventosAbiertos },
          anomalia: {
            in: anomalias.filter((anomalia) => !cubiertas.has(anomalia)),
          },
        },
      });
      return {
        ...presentarContacto(contacto),
        activo: false,
        advertencia:
          eventosSinContacto > 0
            ? 'Hay eventos abiertos sin otro contacto pertinente.'
            : null,
        eventosSinContacto,
      };
    });
  }

  private async obtenerContacto(
    cliente: Prisma.TransactionClient,
    sucursalId: number,
    id: number,
  ) {
    const contacto = await cliente.contactoSucursal.findUnique({
      where: { id, sucursalId },
      include: incluirAnomalias,
    });
    if (!contacto)
      throw new NotFoundException('El contacto no existe en la sucursal.');
    return contacto;
  }
}
