import { Injectable, NotFoundException } from '@nestjs/common';
import { Prisma } from '@backend/generated/prisma/client';
import { EstadoSensorZona } from '@backend/generated/prisma/enums';
import db from '@backend/libs/db';
import type { SolicitudAutenticada } from '@src/autorizacion/solicitud-autenticada';
import { verificarAlcanceSucursal } from '@src/sucursal/sucursal-acceso';
import type { ActualizarSensorDto, CrearSensorDto } from './sensor.dto';

@Injectable()
export class SensorService {
  async crear(
    sucursalId: number,
    zonaId: number,
    datos: CrearSensorDto,
    solicitud: SolicitudAutenticada,
  ) {
    verificarAlcanceSucursal(solicitud, sucursalId);
    await this.comprobarZona(sucursalId, zonaId);
    return db.sensorZona.create({
      data: {
        ...datos,
        zonaParticionId: zonaId,
        estado: datos.estado ?? EstadoSensorZona.activo,
      },
    });
  }

  async listar(
    sucursalId: number,
    zonaId: number,
    solicitud: SolicitudAutenticada,
  ) {
    verificarAlcanceSucursal(solicitud, sucursalId);
    await this.comprobarZona(sucursalId, zonaId);
    return db.sensorZona.findMany({
      where: { zonaParticionId: zonaId },
      orderBy: [{ etiqueta: 'asc' }, { id: 'asc' }],
    });
  }

  async consultar(
    sucursalId: number,
    zonaId: number,
    id: number,
    solicitud: SolicitudAutenticada,
  ) {
    verificarAlcanceSucursal(solicitud, sucursalId);
    const sensor = await db.sensorZona.findUnique({
      where: this.filtroSensor(sucursalId, zonaId, id),
    });
    if (!sensor) throw this.noEncontrado();
    return sensor;
  }

  async actualizar(
    sucursalId: number,
    zonaId: number,
    id: number,
    datos: ActualizarSensorDto,
    solicitud: SolicitudAutenticada,
  ) {
    verificarAlcanceSucursal(solicitud, sucursalId);
    try {
      return await db.sensorZona.update({
        where: this.filtroSensor(sucursalId, zonaId, id),
        data: datos,
      });
    } catch (error) {
      if (
        error instanceof Prisma.PrismaClientKnownRequestError &&
        error.code === 'P2025'
      ) {
        throw this.noEncontrado();
      }
      throw error;
    }
  }

  private filtroSensor(
    sucursalId: number,
    zonaId: number,
    id: number,
  ): Prisma.SensorZonaWhereUniqueInput {
    return { id, zonaParticionId: zonaId, zonaParticion: { sucursalId } };
  }

  private async comprobarZona(sucursalId: number, id: number) {
    const zona = await db.zonaParticion.findUnique({
      where: { id, sucursalId },
      select: { id: true },
    });
    if (!zona) throw new NotFoundException('La zona no existe en la sucursal.');
  }

  private noEncontrado() {
    return new NotFoundException('El sensor no existe en la zona indicada.');
  }
}
