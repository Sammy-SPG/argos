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
