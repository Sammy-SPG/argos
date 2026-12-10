import {
  ConflictException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { Prisma } from '@backend/generated/prisma/client';
import { EstadoParticionSucursal } from '@backend/generated/prisma/enums';
import db from '@backend/libs/db';
import type { SolicitudAutenticada } from '@src/autorizacion/solicitud-autenticada';
import {
  comprobarSucursal,
  verificarAlcanceSucursal,
} from '@src/sucursal/sucursal-acceso';
import type {
  ActualizarParticionDto,
  CrearParticionDto,
} from './particion.dto';

@Injectable()
export class ParticionService {
  async crear(
    sucursalId: number,
    datos: CrearParticionDto,
    solicitud: SolicitudAutenticada,
  ) {
    verificarAlcanceSucursal(solicitud, sucursalId);
    await comprobarSucursal(sucursalId);

    return this.guardar(() =>
      db.particionSucursal.create({
        data: {
          ...datos,
          sucursalId,
          estado: datos.estado ?? EstadoParticionSucursal.activa,
        },
      }),
    );
  }

  async listar(sucursalId: number, solicitud: SolicitudAutenticada) {
    verificarAlcanceSucursal(solicitud, sucursalId);
    await comprobarSucursal(sucursalId);
    return db.particionSucursal.findMany({
      where: { sucursalId },
      orderBy: [{ codigoCuenta: 'asc' }, { numero: 'asc' }, { id: 'asc' }],
    });
  }

  async consultar(
    sucursalId: number,
    id: number,
    solicitud: SolicitudAutenticada,
  ) {
    verificarAlcanceSucursal(solicitud, sucursalId);
    const particion = await db.particionSucursal.findUnique({
      where: { id, sucursalId },
      include: {
        zonas: {
          where: { sucursalId },
          orderBy: [{ numero: 'asc' }, { id: 'asc' }],
        },
      },
    });
    if (!particion) throw this.noEncontrada();
    return particion;
  }

  actualizar(
    sucursalId: number,
    id: number,
    datos: ActualizarParticionDto,
    solicitud: SolicitudAutenticada,
  ) {
    verificarAlcanceSucursal(solicitud, sucursalId);
    return this.guardar(() =>
      db.particionSucursal.update({ where: { id, sucursalId }, data: datos }),
    );
  }

  private async guardar<T>(operacion: () => Promise<T>) {
    try {
      return await operacion();
    } catch (error) {
      if (error instanceof Prisma.PrismaClientKnownRequestError) {
        if (error.code === 'P2002') {
          throw new ConflictException(
            'La sucursal ya tiene una partición con esta cuenta y número.',
          );
        }
        if (error.code === 'P2025') throw this.noEncontrada();
      }
      throw error;
    }
  }

  private noEncontrada() {
    return new NotFoundException('La partición no existe en la sucursal.');
  }
}
