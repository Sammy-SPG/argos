/**
 * Elimina todas las sesiones activas de la base de datos.
 * Úsalo cuando el login diga "ya hay una sesión activa" y no puedas cerrar sesión.
 *
 *   npm run sesiones:limpiar
 */
import db from '@backend/libs/db';

async function main() {
  const { count } = await db.sesionUsuario.deleteMany({});
  console.info(`✓ ${count} sesion${count === 1 ? '' : 'es'} eliminada${count === 1 ? '' : 's'}.`);
  await db.$disconnect();
}

main().catch((err: unknown) => {
  console.error('No se pudo limpiar las sesiones:', err);
  process.exitCode = 1;
});
