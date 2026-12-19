import { isIP } from 'node:net';
import { createInterface } from 'node:readline';
import {
  EstadoCamaraZona,
  EstadoParticionSucursal,
  EstadoSensorZona,
  EstadoSucursal,
  EstadoZonaParticion,
} from '@backend/generated/prisma/enums';
import db from '@backend/libs/db';
import { sucursalTexcoco } from './sucursales-iniciales';

interface CatalogoLaboratorio {
  cuenta: string;
  particion: string;
  zonas: {
    numero: string;
    tipo: string;
    nombre: string;
    descripcion: string;
    sensor: { tipo: string; etiqueta: string; descripcion: string };
  }[];
  camaraZona: string;
}

const catalogo =
  require('../../../dc09-sender/laboratorio.json') as CatalogoLaboratorio;

interface DatosCamara {
  ip: string;
  urlStream: string;
}

function seleccionarUnico<T>(filas: T[], descripcion: string): T | undefined {
  if (filas.length > 1)
    throw new Error(`Hay registros duplicados para ${descripcion}.`);
  return filas[0];
}

function coincideNumero(numero: string | null, esperado: string): boolean {
  return (
    numero !== null &&
    /^\d+$/.test(numero) &&
    Number(numero) === Number(esperado)
  );
}

function validarCamara({ ip, urlStream }: DatosCamara): void {
  if (!isIP(ip)) throw new Error('La IP de la cámara no es válida.');
  if (!/^(rtsps?|https?):\/\//i.test(urlStream) || urlStream.length > 191) {
    throw new Error(
      'La URL del stream debe ser RTSP, RTSPS, HTTP o HTTPS y tener hasta 191 caracteres.',
    );
  }
  if (!URL.canParse(urlStream) || !new URL(urlStream).hostname) {
    throw new Error('La URL del stream no es válida.');
  }
}

async function solicitarCamara(): Promise<DatosCamara> {
  const entrada = createInterface({
    input: process.stdin,
    output: process.stdout,
  });
  const lineas = entrada[Symbol.asyncIterator]();
  async function preguntar(pregunta: string) {
    process.stdout.write(pregunta);
    const respuesta = await lineas.next();
    if (respuesta.done) throw new Error('Faltan los datos de la cámara.');
    return respuesta.value.trim();
  }

  try {
    const ip = await preguntar('IP de la cámara: ');
    const urlStream = await preguntar('URL del stream: ');
    const datos = { ip, urlStream };
    validarCamara(datos);
    return datos;
  } finally {
    entrada.close();
  }
}

export async function sembrarMonitoreo(camara: DatosCamara) {
  validarCamara(camara);
  return db.$transaction(
    async (tx) => {
      const sucursal = seleccionarUnico(
        await tx.sucursal.findMany({ where: sucursalTexcoco }),
        'la sucursal de prueba Texcoco',
      );
      if (!sucursal) {
        throw new Error(
          'Falta la sucursal de prueba. Ejecuta npm run seed:sucursales.',
        );
      }
      if (sucursal.estado !== EstadoSucursal.activa) {
        throw new Error('La sucursal de prueba Texcoco debe estar activa.');
      }

      const particionesCuenta = await tx.particionSucursal.findMany({
        where: { codigoCuenta: catalogo.cuenta },
      });
      if (
        particionesCuenta.some(
          (particion) => particion.sucursalId !== sucursal.id,
        )
      ) {
        throw new Error(
          `La cuenta ${catalogo.cuenta} ya pertenece a otra sucursal.`,
        );
      }
      const particionExistente = seleccionarUnico(
        particionesCuenta.filter((particion) =>
          coincideNumero(particion.numero, catalogo.particion),
        ),
        `la cuenta ${catalogo.cuenta} y partición ${catalogo.particion}`,
      );
      const datosParticion = {
        codigoCuenta: catalogo.cuenta,
        numero: catalogo.particion,
        estado: EstadoParticionSucursal.activa,
      };
      const particion = particionExistente
        ? await tx.particionSucursal.update({
            where: { id: particionExistente.id },
            data: datosParticion,
          })
        : await tx.particionSucursal.create({
            data: { ...datosParticion, sucursalId: sucursal.id },
          });

      const zonasExistentes = await tx.zonaParticion.findMany({
        where: { particionId: particion.id },
      });
      const zonas = [];
      for (const configuracion of catalogo.zonas) {
        const zonaExistente = seleccionarUnico(
          zonasExistentes.filter((zona) =>
            coincideNumero(zona.numero, configuracion.numero),
          ),
          `la zona ${configuracion.numero}`,
        );
        if (zonaExistente && zonaExistente.sucursalId !== sucursal.id) {
          throw new Error(
            `La zona ${configuracion.numero} pertenece a otra sucursal.`,
          );
        }
        const { sensor: datosSensor, ...datosZona } = configuracion;
        const zona = zonaExistente
          ? await tx.zonaParticion.update({
              where: { id: zonaExistente.id },
              data: {
                numero: datosZona.numero,
                estado: EstadoZonaParticion.activa,
              },
            })
          : await tx.zonaParticion.create({
              data: {
                ...datosZona,
                sucursalId: sucursal.id,
                particionId: particion.id,
                estado: EstadoZonaParticion.activa,
              },
            });

        const sensorExistente = seleccionarUnico(
          await tx.sensorZona.findMany({
            where: { zonaParticionId: zona.id, etiqueta: datosSensor.etiqueta },
          }),
          `el sensor ${datosSensor.etiqueta}`,
        );
        const sensor = sensorExistente
          ? await tx.sensorZona.update({
              where: { id: sensorExistente.id },
              data: { estado: EstadoSensorZona.activo },
            })
          : await tx.sensorZona.create({
              data: {
                ...datosSensor,
                zonaParticionId: zona.id,
                estado: EstadoSensorZona.activo,
              },
            });
        zonas.push({
          id: zona.id,
          numero: zona.numero,
          sensor: sensor.etiqueta,
        });
      }

      const zonaCamara = zonas.find(
        (zona) => zona.numero === catalogo.camaraZona,
      );
      if (!zonaCamara)
        throw new Error(
          'La zona de cámara no existe en el catálogo de laboratorio.',
        );
      const camaraExistente = seleccionarUnico(
        await tx.camaraZona.findMany({
          where: { zonaParticionId: zonaCamara.id, prioridad: 1 },
        }),
        `la cámara prioritaria de la zona ${zonaCamara.numero}`,
      );
      const datosCamara = { ...camara, estado: EstadoCamaraZona.activa };
      const camaraGuardada = camaraExistente
        ? await tx.camaraZona.update({
            where: { id: camaraExistente.id },
            data: datosCamara,
          })
        : await tx.camaraZona.create({
            data: {
              ...datosCamara,
              zonaParticionId: zonaCamara.id,
              prioridad: 1,
            },
          });

      return {
        sucursal: sucursal.nombre,
        cuenta: particion.codigoCuenta,
        particion: particion.numero,
        zonas,
        camara: {
          id: camaraGuardada.id,
          ip: camaraGuardada.ip,
          zona: zonaCamara.numero,
        },
      };
    },
    { isolationLevel: 'Serializable' },
  );
}

if (require.main === module) {
  console.info('Configuración de monitoreo de la sucursal de prueba Texcoco');
  solicitarCamara()
    .then(sembrarMonitoreo)
    .then(({ sucursal, cuenta, particion, zonas, camara }) => {
      console.info(`${sucursal} · cuenta ${cuenta} · partición ${particion}`);
      console.table(zonas);
      console.info(
        `Cámara ${camara.id} (${camara.ip}) configurada en zona ${camara.zona}.`,
      );
    })
    .catch((error: unknown) => {
      console.error(
        'No se pudo preparar el monitoreo:',
        error instanceof Error ? error.message : String(error),
      );
      process.exitCode = 1;
    })
    .finally(() => db.$disconnect());
}
