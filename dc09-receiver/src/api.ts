import { setTimeout as esperar } from "node:timers/promises";
import type { EventoNormalizado } from "./evento-normalizado";

export interface ConfiguracionApi {
  url: URL;
  token: string;
}

export interface ResultadoRecepcion {
  recepcionId: number;
  eventoId: number | null;
  estado: "procesada" | "duplicada" | "error";
  error: string | null;
  reintento: boolean;
}

const MAX_INTENTOS = 3;
const TIEMPO_HTTP_MS = 2000;
const ESPERA_REINTENTO_MS = 250;

export function configurarApi(entorno = process.env): ConfiguracionApi {
  const url = URL.parse(entorno.DC09_API_URL ?? "");
  if (!url || !["http:", "https:"].includes(url.protocol) || url.username || url.password) {
    throw new Error("DC09_API_URL debe ser una URL HTTP o HTTPS válida sin credenciales");
  }
  const token = entorno.DC09_API_TOKEN;
  if (!token || /\s/.test(token)) {
    throw new Error("DC09_API_TOKEN debe estar configurado y no contener espacios");
  }
  return { url, token };
}

class ErrorApi extends Error {
  constructor(mensaje: string, readonly reintentable: boolean) {
    super(mensaje);
  }
}

function esId(valor: unknown): valor is number {
  return typeof valor === "number" && Number.isSafeInteger(valor) && valor > 0;
}

function esConfirmacion(valor: unknown, status: number): valor is ResultadoRecepcion {
  if (!valor || typeof valor !== "object") return false;
  const resultado = valor as Partial<ResultadoRecepcion>;
  return esId(resultado.recepcionId)
    && (resultado.eventoId === null || esId(resultado.eventoId))
    && (resultado.estado === "procesada" || resultado.estado === "duplicada" || resultado.estado === "error")
    && (resultado.error === null || typeof resultado.error === "string")
    && resultado.reintento === (status === 200);
}

async function publicar(configuracion: ConfiguracionApi, cuerpo: string): Promise<ResultadoRecepcion> {
  const respuesta = await fetch(configuracion.url, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      Authorization: `Bearer ${configuracion.token}`,
    },
    body: cuerpo,
    redirect: "manual",
    signal: AbortSignal.timeout(TIEMPO_HTTP_MS),
  }).catch(() => {
    throw new ErrorApi("No se recibió respuesta HTTP de la API", true);
  });

  if (respuesta.status !== 200 && respuesta.status !== 201) {
    await respuesta.body?.cancel().catch(() => {});
    const reintentable = respuesta.ok || respuesta.status === 408 || respuesta.status === 429 || respuesta.status >= 500;
    throw new ErrorApi(`La API respondió HTTP ${respuesta.status}`, reintentable);
  }

  const resultado: unknown = await respuesta.json().catch(() => null);
  if (!esConfirmacion(resultado, respuesta.status)) {
    throw new ErrorApi("La respuesta de la API no confirma la persistencia", true);
  }
  return resultado;
}

export async function enviarEvento(configuracion: ConfiguracionApi, evento: EventoNormalizado): Promise<ResultadoRecepcion> {
  // Conservar exactamente el cuerpo y el UUID durante todos los intentos HTTP.
  const cuerpo = JSON.stringify(evento);
  for (let intento = 1; ; intento++) {
    try {
      return await publicar(configuracion, cuerpo);
    } catch (error) {
      if (!(error instanceof ErrorApi) || !error.reintentable || intento >= MAX_INTENTOS) throw error;
      console.error(`Recepción ${evento.idRecepcion}: ${error.message}. Reintento ${intento}/${MAX_INTENTOS - 1}.`);
      await esperar(ESPERA_REINTENTO_MS * intento);
    }
  }
}
