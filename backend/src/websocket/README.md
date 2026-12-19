# Eventos mediante WebSocket

El gateway Socket.IO forma parte del backend NestJS y utiliza el mismo puerto HTTP de Argos (3000 por defecto). El transporte es WebSocket y el namespace es `/eventos`, con la ruta de transporte predeterminada de Socket.IO `/socket.io`.

## Conexión y permisos

El cliente envía el JWT de usuario en la propiedad `auth.token` durante la conexión. El servidor valida la sesión con `AuthService` y el permiso `evento.listar` mediante `PermisosService`. La pertenencia a los canales se obtiene del alcance autorizado y de la asignación de sucursal registrada.

| Canal | Acceso |
| --- | --- |
| `eventos:general` | Administrador con alcance global. |
| `eventos:sucursal:<id>` | Usuario con alcance asignado y sucursal activa. |

Las salas se crean conforme se conectan usuarios autorizados. El cliente recibe `eventos.conectado` con `{ "canal": "eventos:sucursal:1" }` cuando su conexión está lista. El servidor rechaza conexiones inválidas mediante `connect_error` y decide las salas de cada cliente.

Las conexiones vencen con la sesión del usuario. El cierre de sesión, la desactivación de una cuenta, los cambios de rol y la desactivación de una sucursal desconectan las conexiones correspondientes después de confirmar la operación. Antes de distribuir un evento se comprueba nuevamente el permiso y la vinculación de sucursal de los destinatarios.

## Publicación

`evento.creado` contiene el mismo resumen de un evento que devuelve `GET /eventos?enCurso=true`. Se distribuye una sola vez por conexión a los destinatarios del canal general y de la sucursal del evento.

La recepción DC-09 solicita la publicación únicamente cuando una activación crea un evento nuevo y la transacción con la recepción y el historial ya se confirmó. La respuesta HTTP al receptor depende del resultado de persistencia, por lo que un fallo al publicar se registra sin invalidar el ACK.

Al conectarse o recuperar la conexión, el cliente puede sincronizar el listado con `GET /eventos?enCurso=true`. El evento WebSocket sirve para incorporar las nuevas alertas mientras la conexión está activa.

## Prueba local del backend

Desde la carpeta `backend` inicia el servidor con `npm run start:dev`. Obtén un JWT mediante `POST /auth/login` y prueba la recepción usando el cliente Socket.IO instalado como dependencia de desarrollo. El ejemplo lee el JWT desde la variable `ARGOS_TOKEN` del proceso.

```js
const { io } = require('socket.io-client');

const socket = io('http://127.0.0.1:3000/eventos', {
  transports: ['websocket'],
  auth: { token: process.env.ARGOS_TOKEN },
});

socket.on('eventos.conectado', console.log);
socket.on('evento.creado', console.log);
socket.on('connect_error', (error) => console.error(error.message));
```

Con el cliente conectado, emite una activación nueva desde el emisor DC-09 para recibir el resumen de la alerta persistida.
