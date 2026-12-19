import { createServer } from "node:net";
import { configurarApi } from "./api";
import { atenderConexion } from "./conexion";

const host = "127.0.0.1";
const puerto = Number(process.env.DC09_PORT ?? "5140");
const origen = (process.env.DC09_ORIGEN ?? "receptor-laboratorio").trim();
if (!Number.isInteger(puerto) || puerto < 1 || puerto > 65535) {
  throw new Error("DC09_PORT debe ser un puerto entre 1 y 65535");
}
if (!origen || origen.length > 191) {
  throw new Error("DC09_ORIGEN debe contener entre 1 y 191 caracteres");
}
const api = configurarApi();

const servidor = createServer({ allowHalfOpen: true }, (socket) => {
  socket.setTimeout(30_000, () => socket.destroy());
  void atenderConexion(socket, origen, api).catch((error) => {
    console.error(`Recepción interrumpida: ${error instanceof Error ? error.message : String(error)}`);
    socket.destroy();
  });
});

servidor.on("error", (error) => {
  console.error(`Error del receptor: ${error.message}`);
  process.exitCode = 1;
});
servidor.listen(puerto, host, () => console.error(`Receptor DC-09 en ${host}:${puerto} (TCP)`));
