import type { Socket } from "node:net";
import { enviarEvento, type ConfiguracionApi } from "./api";
import { normalizarEvento } from "./evento-normalizado";
import { crearAck, extraerTrama, leerTrama } from "./protocolo";

export async function atenderConexion(socket: Socket, origen: string, api: ConfiguracionApi): Promise<void> {
  let pendiente: Buffer = Buffer.alloc(0);
  // El iterador procesa cada bloque en orden y espera la confirmación de cada trama.
  for await (const bloque of socket) {
    pendiente = pendiente.length ? Buffer.concat([pendiente, bloque]) : bloque;
    for (let trama = extraerTrama(pendiente); trama; trama = extraerTrama(pendiente)) {
      pendiente = pendiente.subarray(trama.length);
      const mensaje = leerTrama(trama);
      const evento = normalizarEvento(mensaje, trama, origen);
      const resultado = await enviarEvento(api, evento);
      console.log(JSON.stringify({ ...evento, resultado }));

      // El backend confirmó la recepción persistida antes de responder al emisor.
      await new Promise<void>((resolve, reject) => {
        socket.write(crearAck(mensaje), (error) => error ? reject(error) : resolve());
      });
    }
  }
  if (pendiente.length) throw new Error("Conexión terminada con una trama incompleta");
  socket.end();
}
