const INICIO = 0x0a;
const FIN = 0x0d;
const TAMANO_CABECERA = 9;

export interface TramaDc09 {
  token: "NULL" | "SIA-DCS" | "ADM-CID";
  secuencia: string;
  receptor: string | undefined;
  prefijo: string;
  cuenta: string;
  contenido: string;
  datosExtendidos: string[];
  marcaTiempo: string | undefined;
}

function crc16(datos: Buffer): number {
  // CRC-16/ARC: valor inicial 0 y polinomio reflejado 0xA001.
  let crc = 0;
  for (const byte of datos) {
    crc ^= byte;
    for (let bit = 0; bit < 8; bit++) {
      crc = (crc >>> 1) ^ (crc & 1 ? 0xa001 : 0);
    }
  }
  return crc;
}

function leerCabecera(datos: Buffer): { crc: number; longitud: number } {
  const cabecera = datos.toString("latin1", 1, TAMANO_CABECERA);
  if (datos[0] !== INICIO || !/^[0-9a-f]{4}0[0-9a-f]{3}$/i.test(cabecera)) {
    throw new Error("Cabecera DC-09 inválida");
  }
  return {
    crc: Number.parseInt(cabecera.slice(0, 4), 16),
    longitud: Number.parseInt(cabecera.slice(4), 16),
  };
}

export function extraerTrama(datos: Buffer): Buffer | undefined {
  if (datos.length < TAMANO_CABECERA) return;
  const { longitud } = leerCabecera(datos);
  const tamanoTrama = TAMANO_CABECERA + longitud + 1;
  if (datos.length >= tamanoTrama) return datos.subarray(0, tamanoTrama);
}

export function leerTrama(trama: Buffer): TramaDc09 {
  const { crc, longitud } = leerCabecera(trama);
  const cuerpo = trama.subarray(TAMANO_CABECERA, -1);
  if (trama.at(-1) !== FIN || cuerpo.length !== longitud) {
    throw new Error("Longitud o fin de trama incorrectos");
  }
  if (crc16(cuerpo) !== crc) {
    throw new Error("CRC incorrecto");
  }

  const campos = /^"([A-Z0-9*-]+)"([0-9]{4})(?:R([0-9A-Fa-f]{1,6}))?L([0-9A-Fa-f]{1,6})#([0-9A-Fa-f]{3,16})\[([^\]]*)\]((?:\[[^\]]*\])*)(?:_([0-9]{2}:[0-9]{2}:[0-9]{2},[0-9]{2}-[0-9]{2}-[0-9]{4}))?$/.exec(
    cuerpo.toString("latin1"),
  );
  if (!campos) {
    throw new Error("Campos DC-09 inválidos");
  }

  const [, token, secuencia, receptor, prefijo, cuenta, contenido, extras, marcaTiempo] = campos;
  if (token !== "NULL" && token !== "SIA-DCS" && token !== "ADM-CID") {
    throw new Error(`Token no soportado: ${token}`);
  }
  if (token === "NULL" ? contenido !== "" : contenido === "") {
    throw new Error(`Contenido inválido para ${token}`);
  }
  return {
    token,
    secuencia,
    receptor,
    prefijo,
    cuenta,
    contenido,
    datosExtendidos: [...extras.matchAll(/\[([^\]]*)\]/g)].map(([, dato]) => dato),
    marcaTiempo,
  };
}

export function crearAck({ secuencia, receptor, prefijo, cuenta }: TramaDc09): Buffer {
  const cuerpo = Buffer.from(
    `"ACK"${secuencia}${receptor ? `R${receptor}` : ""}L${prefijo}#${cuenta}[]`,
    "ascii",
  );
  const hex4 = (valor: number) => valor.toString(16).toUpperCase().padStart(4, "0");
  const cabecera = Buffer.from(`\n${hex4(crc16(cuerpo))}${hex4(cuerpo.length)}`, "ascii");
  return Buffer.concat([cabecera, cuerpo, Buffer.from([FIN])]);
}

export function interpretarEvento({ token, contenido }: TramaDc09) {
  // Algunos emisores incluyen la cuenta al principio del bloque de datos.
  const mensaje = contenido.replace(/^#?[0-9A-Fa-f]{3,16}\|/, "");
  if (token === "SIA-DCS") {
    const campos = /^([NOR])(?:ri(\d+)\/)?([A-Z]{2})(\d+)(?:\||$)/.exec(mensaje);
    if (campos) {
      const [, calificador, particion, codigo, referencia] = campos;
      return { calificador, particion, codigo, referencia };
    }
  }
  if (token === "ADM-CID") {
    const campos = /^(?:(?:18|98)\s+)?([136])\s*(\d{3})\s+(\d{2})\s+(\d{3})$/.exec(mensaje);
    if (campos) {
      const [, calificador, codigo, particion, referencia] = campos;
      return { calificador, particion, codigo, referencia };
    }
  }
}
