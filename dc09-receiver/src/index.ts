import { createServer } from "node:net";
import { crearAck, extraerTrama, interpretarEvento, leerTrama } from "./protocolo";

const host = "127.0.0.1";
const puerto = Number(process.env.DC09_PORT ?? "5140");
if (!Number.isInteger(puerto) || puerto < 1 || puerto > 65535) {
  throw new Error("DC09_PORT debe ser un puerto entre 1 y 65535");
}

const servidor = createServer((socket) => {
  let pendiente: Buffer = Buffer.alloc(0);
  socket.setTimeout(30_000, () => socket.destroy());
  socket.on("error", (error) => console.error(`Error de conexión: ${error.message}`));
  socket.on("data", (bloque: Buffer) => {
    pendiente = pendiente.length ? Buffer.concat([pendiente, bloque]) : bloque;

    try {
      for (let trama = extraerTrama(pendiente); trama; trama = extraerTrama(pendiente)) {
        pendiente = pendiente.subarray(trama.length);
        const mensaje = leerTrama(trama);
        console.log(
          JSON.stringify({
            tipo: mensaje.token === "NULL" ? "enlace" : "evento",
            ...mensaje,
            evento: interpretarEvento(mensaje),
            tramaHex: trama.toString("hex"),
          }, null, 2),
        );
        socket.write(crearAck(mensaje));
      }
    } catch (error) {
      console.error(`Trama rechazada: ${error instanceof Error ? error.message : String(error)}`);
      socket.end(() => socket.destroy());
      socket.pause();
    }
  });
});

servidor.on("error", (error) => {
  console.error(`Error del receptor: ${error.message}`);
  process.exitCode = 1;
});
servidor.listen(puerto, host, () => console.error(`Receptor DC-09 en ${host}:${puerto} (TCP)`));
