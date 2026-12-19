# Recepción de eventos

El receptor entrega las señales normalizadas de la [versión 1 del contrato](../../../dc09-receiver/README.md#contrato-normalizado-versión-1) a `POST /eventos/recepciones` con `Content-Type: application/json` y `Authorization: Bearer <DC09_API_TOKEN>`.

En el `.env` del backend configura `DC09_API_TOKEN` con una credencial aleatoria y `DC09_ORIGEN` con el origen del receptor (por defecto `receptor-laboratorio`). El guard rechaza las solicitudes si la credencial falta, es incorrecta o no está configurada. El origen del JSON debe coincidir con la identidad autenticada. La credencial de servicio es independiente de los JWT de usuarios.

Antes de usar la ruta, aplica la migración `20261219053000_id_recepcion_externa`, regenera el cliente Prisma y, para el laboratorio, prepara Texcoco mediante `npm run seed:monitoreo` si aún no lo has hecho.

## Procesamiento

- La cuenta debe pertenecer a una sola sucursal activa. Los números de partición y zona se comparan en su representación DC-09 normalizada, incluyendo registros anteriores con distinta cantidad de ceros iniciales. Cada recurso debe estar activo y pertenecer a la sucursal y partición correspondientes.
- Una activación de intrusión crea un `EventoSucursal` de tipo `alerta`, anomalía `intrusión`, estado `pendiente` y su historial de registro automático. Esta es la regla inicial de clasificación del laboratorio.
- Una restauración se relaciona con un evento de intrusión abierto de la misma zona cuando existe exactamente uno. Se conserva el estado operativo. Si no hay coincidencia, se registra la recepción sin evento; si hay varios eventos posibles, se registra el error de vinculación.
- Una supervisión de una cuenta reconocida se registra sin evento. Códigos desconocidos, cuentas ambiguas y errores de configuración quedan persistidos como recepciones con error.
- El UUID de recepción es único por origen. Reenviar exactamente el mismo JSON devuelve la recepción existente; reutilizar el UUID para otro contenido devuelve `409`.
- Las activaciones con marca temporal y trama idéntica se deduplican por origen y trama. Para una trama sin fecha que tenga un UUID nuevo, se considera reenvío si coincide con la última activación vinculada de la zona en una ventana de cinco segundos. Una restauración vinculada interrumpe esa coincidencia. Fuera de la ventana se trata como una nueva activación, porque la secuencia DC-09 puede repetirse entre ejecuciones.

La recepción, el evento y el historial se guardan en una transacción. `recibido` en SQL representa la llegada a la API, mientras que el JSON conserva la marca de recepción del receptor.

## Respuestas HTTP

Una recepción nueva y persistida devuelve `201`, incluso cuando su estado es `error` o `duplicada`. Un reintento HTTP de la misma recepción devuelve `200`.

```json
{
  "recepcionId": 1,
  "eventoId": 1,
  "estado": "procesada",
  "error": null,
  "reintento": false
}
```

`eventoId` puede ser `null` para señales técnicas o sin vinculación. Se devuelve `400` si el contrato es inválido, `401` si falla la autenticación, `403` si el origen es incorrecto y `409` si el UUID ya identifica otra señal. Un fallo transitorio de persistencia debe reintentarse con el mismo UUID; la respuesta de éxito se emite después del commit.

## Consulta desde el frontend

Estas rutas usan el token Bearer de la sesión del usuario y comprueban su alcance de sucursal.

| Ruta | Permiso | Resultado |
| --- | --- | --- |
| `GET /eventos?enCurso=true` | `evento.listar` | Sucursal asignada y listado de eventos pendientes, en atención o confirmados. |
| `GET /eventos/:id/contexto` | `contexto_evento.consultar` | Resumen, partición, señal inicial, sensores, cámaras activas ordenadas por prioridad e historial. |
| `GET /eventos/:id/camaras/:camaraId/video` | `video_evento.consultar` | Rutas relativas de HLS y señalización WebRTC de la cámara. |
| `POST /eventos/:id/camaras/:camaraId/video/webrtc` | `video_evento.consultar` | Recibe `{ "sdp": "..." }` y devuelve `201` con la respuesta SDP y el identificador de sesión de video. |
| `PATCH /eventos/:id/camaras/:camaraId/video/webrtc/:sesionId` | `video_evento.consultar` | Renueva la autorización de la sesión de video, devuelve `204`. |
| `DELETE /eventos/:id/camaras/:camaraId/video/webrtc/:sesionId` | `video_evento.consultar` | Cierra la sesión de video, devuelve `204`. |
| `GET /eventos/:id/camaras/:camaraId/video/:archivo` | `video_evento.consultar` | Playlist o segmento de la transmisión; valida el permiso y la relación cámara-evento en cada petición. |

La fecha de la señal inicial utiliza `ocurrido` cuando está disponible, o la recepción/creación como respaldo. `fechaHora` se presenta en la zona horaria de la sucursal. El contexto de cámaras contiene exclusivamente su ID, prioridad y estado.

Las nuevas alertas persistidas también se publican en `evento.creado` a través del [gateway WebSocket](../websocket/README.md), en los canales autorizados de administración y de la sucursal.

### Video de laboratorio

Desde la raíz del monorepositorio indica la IP LAN del equipo donde corre MediaMTX. En desarrollo local puede incluirse también loopback.

```bash
MEDIAMTX_WEBRTC_HOSTS="IP_DEL_SERVIDOR,127.0.0.1" docker compose -f backend/compose.video.yaml up -d
```

MediaMTX escucha en puertos HTTP locales `9997` (control), `8888` (HLS) y `8889` (señalización WHEP), configurables en el `.env` del backend con `MEDIAMTX_API_URL`, `MEDIAMTX_HLS_URL` y `MEDIAMTX_WEBRTC_URL`. El puerto UDP `8189` transporta el video WebRTC cifrado y debe ser accesible desde el dispositivo. `MEDIAMTX_WEBRTC_HOSTS` anuncia las direcciones del servidor accesibles para los clientes.

El backend prepara la fuente a demanda desde `CamaraZona.urlStream`. La oferta SDP de Flutter se envía a NestJS con el token del usuario. Después de validar el permiso, la sucursal y la asociación cámara-evento, NestJS negocia con MediaMTX vía WHEP. La sesión de video queda ligada al evento, cámara y sesión de usuario. Flutter renueva la autorización cada 15 segundos y solicita el cierre al dejar de visualizar. NestJS revoca la conexión si no recibe renovación en 45 segundos o vence la sesión del usuario.

Flutter utiliza WebRTC como primera opción y recurre a HLS si falla la conexión o no recibe video. Para probar HLS directamente se puede ejecutar Flutter con `--dart-define=VIDEO_WEBRTC=false`. Las credenciales RTSP de la cámara permanecen en la conexión interna.

El operador abre el evento de Texcoco en la zona `001` para ver la camara. En la zona `007` se muestra el estado sin cámara disponible. La consulta del contexto y la reproducción son independientes de la toma de atención.

Al iniciar una sesión HLS, MediaMTX puede redirigir al manifiesto de la misma cámara con parámetros de sesión. El proxy sigue esas redirecciones únicamente dentro del servidor de video y el recurso originalmente autorizado.
