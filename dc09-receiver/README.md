# Receptor DC-09 de laboratorio

Servicio en Node.js y TypeScript que recibe los escenarios del [emisor de Argos](../dc09-sender/). Escucha únicamente en `127.0.0.1`, en el puerto TCP `5140` por defecto.

Desde la raíz de Argos, con Node.js 24 o posterior:

```sh
npm --prefix dc09-receiver ci
npm --prefix dc09-receiver run build
npm --prefix dc09-receiver start
```

Para usar otro puerto, define `DC09_PORT` al iniciar el receptor y usa el mismo puerto en el emisor.

El receptor reconstruye las tramas a partir del flujo TCP y valida la longitud y el CRC. Responde con un `ACK` a las tramas válidas de los tipos `NULL`, `SIA-DCS` y `ADM-CID` sin cifrar. Cierra la conexión cuando encuentra una trama inválida o un tipo fuera del alcance del laboratorio. Cada recepción válida se imprime como una línea JSON en la salida estándar, con el contenido, la trama original en hexadecimal y los campos del evento cuando su formato coincide con los casos cubiertos. Los mensajes `NULL` se identifican como pruebas de enlace.

La salida de consola es el registro de esta prueba. La persistencia y el envío al backend quedan para otra etapa. UDP, el cifrado y la interoperabilidad con el canal real de DSC Connect quedan por validar.

Las pruebas de la lectura y validación del protocolo se ejecutan con `npm --prefix dc09-receiver test`. La prueba entre el emisor y el receptor se explica en el [README del emisor](../dc09-sender/README.md).
