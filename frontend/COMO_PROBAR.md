# Cómo ejecutar ARGOS

## Requisitos

Antes de empezar, verifica que tienes todo instalado ejecutando estos comandos:

```powershell
flutter --version
node --version
npm --version
```

Si alguno falla, instálalo primero:

- **Flutter** → https://docs.flutter.dev/get-started/install/windows/desktop
- **Node.js** → https://nodejs.org (descarga la versión LTS)
- **XAMPP** (MySQL) → https://www.apachefriends.org

Una vez instalado Flutter, habilita el soporte para Windows:

```powershell
flutter config --enable-windows-desktop
flutter doctor
```

`flutter doctor` te dirá si falta algo. Todos los items relevantes deben
estar en verde antes de continuar.

---

## Pasos para ejecutar

### 1. Inicia MySQL
Abre el panel de control de XAMPP e inicia el servicio **MySQL**.

### 2. Levanta el backend
Abre una terminal y déjala abierta:

```powershell
cd "C:\Users\amati\Desktop\Argos APEX\argos\backend"
npm run start:dev
```

Espera hasta ver:
```
LOG [NestApplication] Nest application successfully started
```

### 3. Corre el frontend
En otra terminal:

```powershell
cd "C:\Users\amati\Desktop\Argos APEX\argos\frontend"
flutter pub get
flutter run -d windows
```

---

## Usuarios de prueba

### Flujo de eventos en tiempo real y video (laboratorio)

Con MySQL iniciado, las migraciones aplicadas y la semilla de monitoreo configurada, abre terminales independientes. Desde la raíz del repositorio, sustituye `IP_DEL_SERVIDOR` por la IP LAN de la computadora que ejecuta NestJS y MediaMTX:

```bash
MEDIAMTX_WEBRTC_HOSTS="IP_DEL_SERVIDOR,127.0.0.1" docker compose -f backend/compose.video.yaml up -d
npm --prefix backend run start:dev
```

En otra terminal inicia el receptor (con su `.env` y el token compartido con el backend):

```bash
npm --prefix dc09-receiver run build
npm --prefix dc09-receiver start
```

Abre el cliente Flutter en Android o Windows, con la dirección de red del servidor Argos. En un dispositivo físico Android usa la IP LAN de la computadora donde corre NestJS y comprueba que ambos tengan conectividad.

```bash
cd frontend
flutter pub get
flutter devices
flutter run -d ID_DEL_DISPOSITIVO --dart-define=API_BASE_URL=http://IP_DEL_SERVIDOR:3000
```

Desde Windows en la misma computadora que el backend puedes usar `flutter run -d windows --dart-define=API_BASE_URL=http://127.0.0.1:3000`.

Para probar WebSocket, inicia sesión antes de emitir una nueva señal y deja abierto el panel correspondiente:

- Operador: «Aviso de evento» o «Eventos por atender».
- Gerente: «Operación de mi sucursal» o su listado de eventos.
- Administrador: «Monitoreo general» o el listado general o por sucursal.

Emite las señales desde otra terminal, en la raíz del repositorio:

```bash
RUST_LOG=info ./dc09-sender/.bin/dialler 127.0.0.1 --port 5140 --timeout 10 \
  --scenarios dc09-sender/scenarios/basico.json --show both --fail-on-signal-error
```

La secuencia genera una supervisión, una activación y una restauración. El evento operativo sigue pendiente. El evento nuevo de Texcoco aparece en el panel por WebSocket, actualiza los contadores y puede abrirse desde el listado. El administrador recibe los eventos de todas las sucursales y los usuarios asignados reciben los de su sucursal activa.

Para comprobar la recuperación de la conexión, desconecta temporalmente la red del dispositivo, emite otro evento y restablece la conectividad. Al reconectarse, Flutter recupera los eventos en curso de la API y continúa recibiendo nuevas alertas por WebSocket. Puedes repetir el flujo iniciando sesión con las distintas cuentas de prueba.

Para verificar el video, abre un evento de la zona `001` desde cualquiera de los tres paneles.

El rótulo del reproductor muestra `WebRTC` si se conecta por ese protocolo o `HLS` si usa la alternativa. El teléfono debe poder alcanzar el puerto UDP 8189 del servidor por la red local. Para comparar ambos protocolos, cierra Flutter y ejecuta el mismo comando de arranque con `--dart-define=VIDEO_WEBRTC=false` al final. Puedes usar un evento ya abierto en la lista para repetir la prueba de video.

El escenario `contact-id.json` genera un evento de la zona `007`, que no tiene cámara en la semilla actual. La consulta sigue disponible y el recuadro informa esa condición.

| Número de control | Contraseña | Rol |
|---|---|---|
| `16102026-1` | `unpasswordmuyseguro123!` | Administrador |
| `16102026-2` | `unpasswordmuyseguro123!` | Gerente |
| `16102026-3` | `unpasswordmuyseguro123!` | Operador |

---

## Problemas frecuentes

**"No se pudo conectar con el servidor"**
El backend no está corriendo. Revisa el Paso 3.

**"Esta cuenta ya tiene una sesión activa"**
Ejecuta esto para limpiar sesiones abiertas:
```powershell
& "C:\xampp8.0.30\mysql\bin\mysql.exe" -u root --password="" argos -e "UPDATE sesion_usuario SET finalizada = NOW() WHERE finalizada IS NULL;"
```

**"No pubspec.yaml file found"**
Estás en la carpeta incorrecta. Debes estar dentro de `argos/frontend/`.

**Los WARN de Redis al arrancar el backend son normales** — Redis es
opcional en desarrollo y no afecta el funcionamiento.
