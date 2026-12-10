// =============================================================================
// ARCHIVO: lib/state/controlador_sesion.dart
//
// PROPÓSITO:
//   Contexto global de sesión de la aplicación.
//
//   • Al arrancar, intenta recuperar el token guardado en almacenamiento
//     seguro y validarlo contra GET /auth/me. Si es válido, navega
//     directamente al Home sin pedir credenciales de nuevo.
//   • Durante la sesión mantiene el token EN MEMORIA (campo [token]) para
//     que todos los widgets lo usen en sus peticiones al API.
//   • Al cerrar sesión, llama al API, borra el token local y vuelve al login.
//
// POR QUÉ ChangeNotifier:
//   Flutter reconstruye automáticamente los widgets suscritos cada vez que
//   se llama a notifyListeners(). [InheritedNotifier] en main.dart conecta
//   este notificador con el árbol de widgets.
// =============================================================================

import 'package:flutter/foundation.dart';
import 'package:frontend/services/almacen_sesion.dart';
import 'package:frontend/services/auth_service.dart';

// ---------------------------------------------------------------------------
// Estado del ciclo de vida de la sesión
// ---------------------------------------------------------------------------

/// Fases del ciclo de vida de la sesión.
///
/// [verificando] → La app lee el storage y valida el token; se muestra spinner.
/// [sinSesion]   → Sin sesión válida; se muestra el login.
/// [conSesion]   → Sesión activa; se muestra el Home del rol correspondiente.
enum EstadoSesion { verificando, sinSesion, conSesion }

// ---------------------------------------------------------------------------
// Controlador
// ---------------------------------------------------------------------------

/// Contexto de sesión de la aplicación.
///
/// Se crea una única instancia en [main.dart] y se propaga a todo el árbol
/// de widgets usando [InheritedNotifier].
class ControladorSesion extends ChangeNotifier {
  /// [auth] y [almacen] son inyectables para facilitar pruebas unitarias.
  /// En producción se usan sus implementaciones reales por defecto.
  ControladorSesion({AuthService? auth, AlmacenSesion? almacen})
      : _auth    = auth    ?? AuthService(),
        _almacen = almacen ?? AlmacenSesion() {
    // Al crear el controlador intenta restaurar una sesión previa.
    _cargarSesionGuardada();
  }

  final AuthService  _auth;
  final AlmacenSesion _almacen;

  // ── Estado público ─────────────────────────────────────────────────────

  /// Estado actual del ciclo de vida (ver [EstadoSesion]).
  EstadoSesion estado = EstadoSesion.verificando;

  /// Datos públicos de la sesión activa (nombre, rol, sucursal, etc.).
  /// null cuando no hay sesión.
  Sesion? sesion;

  String? _token;

  /// Token Bearer de la sesión activa; null cuando no hay sesión.
  /// Se incluye en el encabezado Authorization de cada petición al API.
  String? get token => _token;

  // ── Métodos públicos ───────────────────────────────────────────────────

  /// Inicia sesión con número de control y contraseña.
  ///
  /// 1. Llama a POST /auth/login.
  /// 2. Guarda el token en almacenamiento seguro.
  /// 3. Actualiza el estado a [EstadoSesion.conSesion].
  /// 4. Notifica a los widgets — main.dart navega automáticamente al Home.
  ///
  /// El rol de la cuenta lo determina el backend; el frontend no necesita
  /// conocerlo antes de autenticar. El Home puede leer [sesion.rol] para
  /// adaptar su interfaz al tipo de usuario.
  ///
  /// Lanza [AuthException] si las credenciales son inválidas, la cuenta
  /// está bloqueada o ya tiene una sesión activa.
  Future<void> iniciarSesion({
    required String numeroControl,
    required String contrasena,
  }) async {
    final respuesta = await _auth.iniciarSesion(
      numeroControl: numeroControl,
      contrasena:    contrasena,
    );

    // Guardar token + datos de sesión en almacenamiento seguro del dispositivo.
    await _almacen.guardar(respuesta.accessToken, respuesta.sesion);

    // Mantener el token en memoria para las peticiones futuras.
    _token  = respuesta.accessToken;
    sesion  = respuesta.sesion;
    estado  = EstadoSesion.conSesion;

    // Notifica a _RaizNavegacion en main.dart para que muestre el Home.
    notifyListeners();
  }

  /// Cierra la sesión: llama al API, borra el token local y vuelve al login.
  ///
  /// Si el API no responde (sin red), el token local se borra de todas formas;
  /// el servidor lo invalidará cuando el JWT expire naturalmente.
  Future<void> cerrarSesion() async {
    final tokenActual = _token;
    if (tokenActual != null) {
      await _auth.cerrarSesion(tokenActual);
    }
    await _intentarLimpiar();
    _token  = null;
    sesion  = null;
    estado  = EstadoSesion.sinSesion;
    notifyListeners();
  }

  // ── Arranque ───────────────────────────────────────────────────────────

  /// Intenta restaurar la sesión guardada al iniciar la app.
  ///
  /// 1. Lee el token del storage seguro.
  /// 2. Si existe, lo valida contra GET /auth/me.
  /// 3. Token válido  → estado = conSesion  (salta el login).
  /// 4. Cualquier error → estado = sinSesion (muestra el login).
  Future<void> _cargarSesionGuardada() async {
    try {
      final tokenGuardado = await _almacen.leerToken();

      if (tokenGuardado == null) {
        estado = EstadoSesion.sinSesion;
        notifyListeners();
        return;
      }

      final sesionValidada = await _auth.obtenerSesion(tokenGuardado);
      _token  = tokenGuardado;
      sesion  = sesionValidada;
      estado  = EstadoSesion.conSesion;
    } catch (_) {
      // Token vencido, sin red o storage no disponible (entorno de pruebas).
      await _intentarLimpiar();
      _token  = null;
      sesion  = null;
      estado  = EstadoSesion.sinSesion;
    }

    notifyListeners();
  }

  /// Limpia el storage sin propagar errores (puede no estar disponible en pruebas).
  Future<void> _intentarLimpiar() async {
    try {
      await _almacen.limpiar();
    } catch (_) {
      // Ignorar.
    }
  }
}
