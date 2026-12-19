# Receptor DC-09 de laboratorio

Servicio en Node.js y TypeScript que recibe los escenarios del [emisor de Argos](../dc09-sender/). Escucha únicamente en `127.0.0.1`, en el puerto TCP `5140` por defecto.

Con Node.js 24 o posterior, prepara `dc09-receiver/.env` a partir de [`.env.example`](.env.example) y configura `DC09_API_TOKEN` con la misma credencial que usa el backend. `DC09_API_URL` contiene la URL completa de recepción y `DC09_ORIGEN` debe coincidir con el origen configurado en la API. Inicia el backend antes de emitir señales.

Desde la raíz de Argos:

```sh
npm --prefix dc09-receiver ci
npm --prefix dc09-receiver run build
npm --prefix dc09-receiver start
```

Para usar otro puerto, define `DC09_PORT` al iniciar el receptor y usa el mismo puerto en el emisor.

El receptor reconstruye las tramas a partir del flujo TCP y valida la longitud y el CRC. Envía las señales válidas de los tipos `NULL`, `SIA-DCS` y `ADM-CID` sin cifrar al endpoint de la API y entrega el `ACK` al emisor únicamente cuando recibe una confirmación de persistencia `200` o `201` con el resultado de recepción. Cada conexión se procesa secuencialmente, incluyendo las tramas fragmentadas o recibidas juntas. La salida de consola contiene el JSON normalizado y el resultado de la API.

El envío HTTP tiene hasta tres intentos de dos segundos cada uno, con esperas de 250 y 500 ms entre intentos. Los errores de red, respuestas transitorias y confirmaciones incompletas se reintentan usando exactamente el mismo JSON e identificador. Los rechazos definitivos (por ejemplo, `400`, `401`, `403` o `409`) o el agotamiento de intentos interrumpen la conexión sin `ACK` para la trama afectada. Una recepción persistida con estado `error` o `duplicada` sí se confirma mediante `ACK`.

## Contrato normalizado (versión 1)

| Campo | Significado |
| --- | --- |
| `idRecepcion` | UUID asignado a la recepción. Identifica el mismo envío durante los reintentos HTTP. |
| `origen` | Identificador del servicio receptor; se configura con `DC09_ORIGEN` y su valor inicial es `receptor-laboratorio`. |
| `protocolo`, `formato` | `DC-09` y el token de la trama. |
| `cuenta`, `particion`, `zona` | Identificadores externos en texto. Cuenta en mayúsculas, partición con al menos dos dígitos y zona con al menos tres. Los números ausentes son `null`. |
| `tipoSenal`, `accion` | Significado técnico normalizado. La clasificación operativa corresponde a la API. |
| `ocurrido`, `recibido` | Fechas ISO 8601 en UTC. En el laboratorio la marca de tiempo de la trama se interpreta como UTC; si falta o es inválida, `ocurrido` es `null`. |
| `original` | Cuenta, partición, referencia, secuencia, receptor, prefijo, código, calificador, contenido, datos extendidos, marca de tiempo y trama hexadecimal originales. |

| Formato y código | Tipo de señal | Acción |
| --- | --- | --- |
| `NULL` | `supervision` | `null` |
| `SIA-DCS` `N/BA`, `ADM-CID` `1 130` | `intrusion` | `activacion` |
| `SIA-DCS` `N/BH`, `ADM-CID` `3 130` | `intrusion` | `restauracion` |
| Otros mensajes válidos | `desconocida` | `null` |

Las señales de supervisión y las señales cuyo código se desconoce llevan `zona: null`. La referencia original se conserva para que pueda interpretarse posteriormente. La secuencia DC-09 puede repetirse entre distintas ejecuciones, por lo que no identifica por sí sola a una recepción.

La persistencia se realiza mediante el [endpoint del backend](../backend/src/evento/README.md). UDP, el cifrado y la interoperabilidad con el canal real de DSC Connect quedan por validar.

Las pruebas de la lectura y validación del protocolo se ejecutan con `npm --prefix dc09-receiver test`. La prueba entre el emisor y el receptor se explica en el [README del emisor](../dc09-sender/README.md).
