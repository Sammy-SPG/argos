import {
  ConflictException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import type { Prisma } from '@backend/generated/prisma/client';
import { EstadoZonaParticion } from '@backend/generated/prisma/enums';
import db from '@backend/libs/db';
import type { SolicitudAutenticada } from '@src/autorizacion/solicitud-autenticada';
import {
  comprobarSucursal,
  transaccionSucursal,
  verificarAlcanceSucursal,
} from '@src/sucursal/sucursal-acceso';
import type {
  ActualizarZonaDto,
  CrearZonaDto,
  ListarZonasDto,
} from './zona.dto';

@Injectable()
export class ZonaService {
  crear(
    sucursalId: number,
    { particionId = null, ...datos }: CrearZonaDto,
    solicitud: SolicitudAutenticada,
  ) {
    verificarAlcanceSucursal(solicitud, sucursalId);
    return transaccionSucursal(sucursalId, async (tx) => {
      if (particionId !== null)
        await this.comprobarParticion(tx, sucursalId, particionId);
      await this.comprobarNumero(tx, sucursalId, particionId, datos.numero);
      return tx.zonaParticion.create({
        data: {
          ...datos,
          sucursalId,
          particionId,
          estado: datos.estado ?? EstadoZonaParticion.activa,
        },
      });
    });
  }

  async listar(
    sucursalId: number,
    { particionId }: ListarZonasDto,
    solicitud: SolicitudAutenticada,
  ) {
    verificarAlcanceSucursal(solicitud, sucursalId);
    await comprobarSucursal(sucursalId);
    if (particionId !== undefined)
      await this.comprobarParticion(db, sucursalId, particionId);

    return db.zonaParticion.findMany({
      where: { sucursalId, particionId },
      orderBy: [{ numero: 'asc' }, { id: 'asc' }],
    });
  }

  async consultar(
    sucursalId: number,
    id: number,
    solicitud: SolicitudAutenticada,
  ) {
    verificarAlcanceSucursal(solicitud, sucursalId);
    const zona = await db.zonaParticion.findUnique({
      where: { id, sucursalId },
      include: { sensores: { orderBy: [{ etiqueta: 'asc' }, { id: 'asc' }] } },
    });
    if (!zona) throw this.noEncontrada();
    return zona;
  }

  actualizar(
    sucursalId: number,
    id: number,
    datos: ActualizarZonaDto,
    solicitud: SolicitudAutenticada,
  ) {
    verificarAlcanceSucursal(solicitud, sucursalId);
    return transaccionSucursal(sucursalId, async (tx) => {
      const zona = await tx.zonaParticion.findUnique({
        where: { id, sucursalId },
      });
      if (!zona) throw this.noEncontrada();

      const particionId =
        datos.particionId === undefined ? zona.particionId : datos.particionId;
      const numero = datos.numero ?? zona.numero;
      if (particionId !== null)
        await this.comprobarParticion(tx, sucursalId, particionId);
      if (numero !== zona.numero || particionId !== zona.particionId) {
        await this.comprobarNumero(tx, sucursalId, particionId, numero, id);
      }
      return tx.zonaParticion.update({
        where: { id, sucursalId },
        data: datos,
      });
    });
  }

  private async comprobarParticion(
    cliente: Prisma.TransactionClient,
    sucursalId: number,
    id: number,
  ) {
    const particion = await cliente.particionSucursal.findUnique({
      where: { id, sucursalId },
      select: { id: true },
    });
    if (!particion)
      throw new NotFoundException('La partición no existe en la sucursal.');
  }

  private async comprobarNumero(
    cliente: Prisma.TransactionClient,
    sucursalId: number,
    particionId: number | null,
    numero: string,
    idActual?: number,
  ) {
    // El índice único de MariaDB permite varios NULL; el bloqueo de sucursal cubre las zonas sin partición.
    const zona = await cliente.zonaParticion.findFirst({
      where: {
        sucursalId,
        particionId,
        numero,
        id: idActual === undefined ? undefined : { not: idActual },
      },
      select: { id: true },
    });
    if (zona)
      throw new ConflictException(
        'El número de zona ya está registrado en esa partición o sucursal.',
      );
  }

  private noEncontrada() {
    return new NotFoundException('La zona no existe en la sucursal.');
  }
}
