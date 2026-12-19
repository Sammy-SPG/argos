# Emisor DC-09 de laboratorio

Los archivos de [scenarios](scenarios/) se ejecutan con `dialler` de [fioletoven/dc09](https://github.com/fioletoven/dc09), versión probada `0.2.8`. Coloca el ejecutable en `.bin/dialler`. La carpeta `.bin/` se excluye de Git.

Inicia el backend y el [receptor local](../dc09-receiver/README.md). En otra terminal, desde la raíz de Argos, ejecuta:

```sh
RUST_LOG=info ./dc09-sender/.bin/dialler 127.0.0.1 --port 5140 --timeout 10 \
  --scenarios dc09-sender/scenarios/basico.json --show both --fail-on-signal-error

RUST_LOG=info ./dc09-sender/.bin/dialler 127.0.0.1 --port 5140 --timeout 10 \
  --scenarios dc09-sender/scenarios/contact-id.json --show both --fail-on-signal-error
```

Ambos escenarios usan la cuenta ficticia `1234` por TCP y sin cifrado:

| Archivo | Señales esperadas en el receptor |
| --- | --- |
| [basico.json](scenarios/basico.json) | `NULL` de supervisión, alarma SIA `BA`, restauración SIA `BH`. Los eventos corresponden a la partición `1` y la zona `001`. |
| [contact-id.json](scenarios/contact-id.json) | Alarma y restauración Contact ID `130`, con calificadores `1` y `3`, partición `01` y zona `007`. |

`dialler` debe recibir un `ACK` por cada señal después de que la API confirme su recepción. El timeout de diez segundos permite completar los reintentos HTTP del receptor. La consola muestra una línea JSON por recepción confirmada. Los mensajes y la configuración son sintéticos.

El [catálogo de laboratorio](laboratorio.json) describe los identificadores de los escenarios normales, las zonas y sus sensores. Después de preparar Texcoco con las semillas del backend, `npm --prefix backend run seed:monitoreo` crea su configuración y solicita la IP y URL de la cámara. Las pruebas del receptor verifican que los escenarios coincidan con el catálogo.
