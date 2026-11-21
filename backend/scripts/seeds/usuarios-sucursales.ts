import { RolUsuario } from '@backend/generated/prisma/enums';
import db from '@backend/libs/db';
import { sucursalTexcoco } from './sucursales-iniciales';
import { usuariosIniciales } from './usuarios-iniciales';

async function asignarUsuariosASucursal() {
  const sucursal = await db.sucursal.findFirst({
    where: sucursalTexcoco,
    orderBy: { id: 'asc' },
    select: { id: true },
  });
  if (!sucursal) {
    throw new Error(
      'Falta la sucursal de prueba. Ejecuta npm run seed:sucursales.',
    );
  }

  return db.$transaction(async (tx) => {
    const fecha = new Date();
    const asignaciones = [];

    for (const { numeroControl, rol } of usuariosIniciales) {
      if (rol === RolUsuario.administrador) continue;

      const usuario = await tx.usuario.findUnique({
        where: { numeroControl },
        select: { id: true, rol: true },
      });
      if (usuario?.rol !== rol) {
        throw new Error(
          `La cuenta ${numeroControl} debe tener rol ${rol}. Rol encontrado: ${usuario?.rol ?? 'cuenta ausente'}.`,
        );
      }

      const asignacion = await tx.usuarioSucursal.upsert({
        where: { usuarioId: usuario.id },
        update: {},
        create: {
          usuarioId: usuario.id,
          sucursalId: sucursal.id,
          creado: fecha,
          actualizado: fecha,
        },
      });
      if (asignacion.sucursalId !== sucursal.id) {
        throw new Error(
          `La cuenta ${numeroControl} ya pertenece a otra sucursal.`,
        );
      }

      asignaciones.push({ numeroControl, rol, sucursalId: sucursal.id });
    }

    return asignaciones;
  });
}

if (require.main === module) {
  asignarUsuariosASucursal()
    .then((asignaciones) => console.table(asignaciones))
    .finally(() => db.$disconnect())
    .catch((error: unknown) => {
      console.error(
        'No se pudieron asignar los usuarios a la sucursal.',
        error,
      );
      process.exitCode = 1;
    });
}
