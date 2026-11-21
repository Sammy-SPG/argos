import { EstadoSucursal } from '@backend/generated/prisma/enums';
import db from '@backend/libs/db';

export const sucursalTexcoco = {
  nombre: 'Sucursal de prueba Texcoco',
  municipioId: 761,
  calle: '2da de salinas',
  numero: '23',
  colonia: 'Niños Héroes',
  cp: '56160',
};

async function crearSucursalInicial() {
  // La dirección no tiene una clave única. La transacción evita duplicados entre cargas simultáneas.
  return db.$transaction(
    async (tx) => {
      const sucursal = await tx.sucursal.findFirst({
        where: sucursalTexcoco,
        orderBy: { id: 'asc' },
      });
      if (sucursal) return sucursal;

      return tx.sucursal.create({
        data: {
          ...sucursalTexcoco,
          estado: EstadoSucursal.activa,
          zonaHoraria: 'America/Mexico_City',
        },
      });
    },
    { isolationLevel: 'Serializable' },
  );
}

if (require.main === module) {
  crearSucursalInicial()
    .then((sucursal) => console.table([sucursal]))
    .finally(() => db.$disconnect())
    .catch((error: unknown) => {
      console.error('No se pudo preparar la sucursal de prueba.', error);
      process.exitCode = 1;
    });
}
