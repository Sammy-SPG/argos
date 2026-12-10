/// Configuración de ambiente de la aplicación.
///
/// La URL base del API se define como variable de entorno en tiempo de
/// compilación, para que al subir a producción solo se cambie en un lugar:
///
///   flutter run --dart-define=API_BASE_URL=https://api.ejemplo.com
///
/// Sin el define, la app apunta al backend local (puerto 3000).
const String kApiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://localhost:3000',
);

/// Rutas del API de autenticación, construidas sobre la URL base.
const String kRutaLogin = '$kApiBaseUrl/auth/login';
const String kRutaMe = '$kApiBaseUrl/auth/me';
const String kRutaLogout = '$kApiBaseUrl/auth/logout';
