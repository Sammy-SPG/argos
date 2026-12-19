import { randomUUID } from "node:crypto";
import { interpretarEvento, type TramaDc09 } from "./protocolo";

export interface EventoNormalizado {
  version: 1;
  idRecepcion: string;
  origen: string;
  protocolo: "DC-09";
  formato: TramaDc09["token"];
  cuenta: string;
  particion: string | null;
  zona: string | null;
  tipoSenal: "intrusion" | "supervision" | "desconocida";
  accion: "activacion" | "restauracion" | null;
  ocurrido: string | null;
  recibido: string;
  original: {
    receptor: string | null;
    prefijo: string;
    secuencia: string;
    cuenta: string;
    particion: string | null;
    referencia: string | null;
    codigo: string | null;
    calificador: string | null;
    contenido: string;
    datosExtendidos: string[];
    marcaTiempo: string | null;
    tramaHex: string;
  };
}

function interpretarAccion(
  token: TramaDc09["token"],
  codigo: string | undefined,
  calificador: string | undefined,
): EventoNormalizado["accion"] {
  if (token === "SIA-DCS" && calificador === "N") {
    if (codigo === "BA") return "activacion";
    if (codigo === "BH") return "restauracion";
  }
  if (token === "ADM-CID" && codigo === "130") {
    if (calificador === "1") return "activacion";
    if (calificador === "3") return "restauracion";
  }
  return null;
}

function normalizarNumero(numero: string | undefined, longitud: number): string | null {
  if (numero === undefined) return null;
  return numero.replace(/^0+(?=\d)/, "").padStart(longitud, "0");
}

function interpretarMarcaTiempo(marcaTiempo: string | undefined): string | null {
  if (!marcaTiempo) return null;
  const [hora, fecha] = marcaTiempo.split(",");
  const [mes, dia, anio] = fecha.split("-");
  // En el laboratorio las marcas de tiempo DC-09 se interpretan en UTC.
  const iso = `${anio}-${mes}-${dia}T${hora}.000Z`;
  const instante = new Date(iso);
  return !Number.isNaN(instante.getTime()) && instante.toISOString() === iso ? iso : null;
}

export function normalizarEvento(
  mensaje: TramaDc09,
  trama: Buffer,
  origen: string,
  recibido = new Date(),
): EventoNormalizado {
  const evento = interpretarEvento(mensaje);
  const accion = interpretarAccion(mensaje.token, evento?.codigo, evento?.calificador);
  const tipoSenal = mensaje.token === "NULL" ? "supervision" : accion ? "intrusion" : "desconocida";

  return {
    version: 1,
    idRecepcion: randomUUID(),
    origen,
    protocolo: "DC-09",
    formato: mensaje.token,
    cuenta: mensaje.cuenta.toUpperCase(),
    particion: normalizarNumero(evento?.particion, 2),
    zona: accion ? normalizarNumero(evento?.referencia, 3) : null,
    tipoSenal,
    accion,
    ocurrido: interpretarMarcaTiempo(mensaje.marcaTiempo),
    recibido: recibido.toISOString(),
    original: {
      receptor: mensaje.receptor ?? null,
      prefijo: mensaje.prefijo,
      secuencia: mensaje.secuencia,
      cuenta: mensaje.cuenta,
      particion: evento?.particion ?? null,
      referencia: evento?.referencia ?? null,
      codigo: evento?.codigo ?? null,
      calificador: evento?.calificador ?? null,
      contenido: mensaje.contenido,
      datosExtendidos: mensaje.datosExtendidos,
      marcaTiempo: mensaje.marcaTiempo ?? null,
      tramaHex: trama.toString("hex"),
    },
  };
}
