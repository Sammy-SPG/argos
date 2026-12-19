import 'package:flutter/foundation.dart';
import 'package:frontend/services/almacen_sesion.dart';
import 'package:frontend/services/auth_service.dart';
import 'package:frontend/services/gerente/operador_service.dart';
import 'package:frontend/services/operador/evento_service.dart';
import 'package:frontend/services/operador/eventos_socket_service.dart';
import 'package:frontend/state/operador/controlador_evento.dart';

// Estados del ciclo de vida de la sesión.
enum EstadoSesion { verificando, sinSesion, conSesion }

// Contexto global de sesión. Se crea en main.dart y se propaga con InheritedNotifier.
class ControladorSesion extends ChangeNotifier {
  ControladorSesion({AuthService? auth, AlmacenSesion? almacen})
    : _auth = auth ?? AuthService(),
      _almacen = almacen ?? AlmacenSesion() {
    _cargarSesionGuardada();
  }

  final AuthService _auth;
  final AlmacenSesion _almacen;

  // Estado actual del ciclo de vida.
  EstadoSesion estado = EstadoSesion.verificando;

  // Datos públicos de la sesión activa; null si no hay sesión.
  Sesion? sesion;

  String? _token;
  ControladorEvento? _eventos;
  ControladorEvento? get eventos => _eventos;
  bool _cerrado = false;

  // Token Bearer para incluir en cada petición al API.
  String? get token => _token;

  void aplicarDatosCuenta(OperadorDetalle cuenta) {
    final actual = sesion;
    if (actual == null || actual.usuarioId != cuenta.id) return;
    sesion = Sesion(
      sesionId: actual.sesionId,
      usuarioId: actual.usuarioId,
      numeroControl: cuenta.numeroControl,
      nombre: cuenta.nombre,
      apellido: cuenta.apellido,
      rol: cuenta.rol,
      sucursalId: cuenta.sucursalId,
      vencimiento: actual.vencimiento,
    );
    if (actual.rol != cuenta.rol || actual.sucursalId != cuenta.sucursalId) {
      _iniciarEventos();
    }
    notifyListeners();
  }

  // Inicia sesión con número de control y contraseña.
  // Guarda el token de forma segura y actualiza el estado a conSesion.
  Future<void> iniciarSesion({
    required String numeroControl,
    required String contrasena,
  }) async {
    final respuesta = await _auth.iniciarSesion(
      numeroControl: numeroControl,
      contrasena: contrasena,
    );
    await _almacen.guardar(respuesta.accessToken, respuesta.sesion);
    if (_cerrado) return;
    _token = respuesta.accessToken;
    sesion = respuesta.sesion;
    estado = EstadoSesion.conSesion;
    _iniciarEventos();
    notifyListeners();
  }

  // Cierra la sesión: llama al API, borra el token local y vuelve al login.
  Future<void> cerrarSesion() async {
    final tokenActual = _token;
    _cerrarEventos();
    if (tokenActual != null) {
      await _auth.cerrarSesion(tokenActual);
    }
    await _intentarLimpiar();
    if (_cerrado) return;
    _token = null;
    sesion = null;
    estado = EstadoSesion.sinSesion;
    notifyListeners();
  }

  // Al arrancar: recupera el token guardado y lo valida contra GET /auth/me.
  // Si es válido, va directo al Home sin pedir credenciales.
  Future<void> _cargarSesionGuardada() async {
    try {
      final tokenGuardado = await _almacen.leerToken();
      if (_cerrado) return;
      if (tokenGuardado == null) {
        estado = EstadoSesion.sinSesion;
        notifyListeners();
        return;
      }
      final sesionValidada = await _auth.obtenerSesion(tokenGuardado);
      if (_cerrado) return;
      _token = tokenGuardado;
      sesion = sesionValidada;
      estado = EstadoSesion.conSesion;
      _iniciarEventos();
    } catch (_) {
      await _intentarLimpiar();
      if (_cerrado) return;
      _cerrarEventos();
      _token = null;
      sesion = null;
      estado = EstadoSesion.sinSesion;
    }
    notifyListeners();
  }

  void _iniciarEventos() {
    _cerrarEventos();
    final token = _token;
    if (_cerrado || token == null) return;
    _eventos = ControladorEvento(
      EventoService(token: token),
      EventosSocketService(token: token),
    )..iniciar();
  }

  void _cerrarEventos() {
    _eventos?.dispose();
    _eventos = null;
  }

  @override
  void dispose() {
    _cerrado = true;
    _cerrarEventos();
    super.dispose();
  }

  // Limpia el storage sin propagar errores.
  Future<void> _intentarLimpiar() async {
    try {
      await _almacen.limpiar();
    } catch (_) {}
  }
}
