
//   Cliente HTTP que se comunica con los endpoints de autenticación del backend.
import 'dart:convert';

import 'package:frontend/config/ambiente.dart';
import 'package:http/http.dart' as http;

class Sesion {
  const Sesion({
    required this.sesionId,
    required this.usuarioId,
    required this.numeroControl,
    required this.nombre,
    required this.apellido,
    required this.rol,
    required this.sucursalId,
    required this.vencimiento,
  });

  final int     sesionId;
  final int     usuarioId;
  final String  numeroControl;
  final String  nombre;
  final String  apellido;

  // Rol de la cuenta: "operador", "administrador" o "gerente".
  final String  rol;
  final int?    sucursalId;
  final DateTime vencimiento;

  // Construye una Sesion a partir del JSON que devuelve el backend.
  factory Sesion.fromJson(Map<String, dynamic> json) => Sesion(
        sesionId:      json['sesionId']      as int,
        usuarioId:     json['usuarioId']     as int,
        numeroControl: json['numeroControl'] as String,
        nombre:        json['nombre']        as String,
        apellido:      json['apellido']      as String,
        rol:           json['rol']           as String,
        sucursalId:    json['sucursalId']    as int?,
        vencimiento:   DateTime.parse(json['vencimiento'] as String),
      );

  // Serializa la sesión a JSON para guardarla en almacenamiento seguro.
  Map<String, dynamic> toJson() => {
        'sesionId':      sesionId,
        'usuarioId':     usuarioId,
        'numeroControl': numeroControl,
        'nombre':        nombre,
        'apellido':      apellido,
        'rol':           rol,
        'sucursalId':    sucursalId,
        'vencimiento':   vencimiento.toIso8601String(),
      };

  // Nombre completo para mostrarlo en la UI.
  String get nombreCompleto => '$nombre $apellido';
}
class RespuestaLogin {
  const RespuestaLogin({required this.accessToken, required this.sesion});
  final String accessToken;
  final Sesion sesion;
}

class AuthException implements Exception {
  const AuthException(this.mensaje);

  final String mensaje;

  @override
  String toString() => mensaje;
}

// Cliente del API de autenticación.
class AuthService {
  AuthService({http.Client? cliente}) : _cliente = cliente ?? http.Client();

  final http.Client _cliente;
  static const Duration _tiempoFuera = Duration(seconds: 8);

// Inicia sesión con número de control y contraseña.
  Future<RespuestaLogin> iniciarSesion({
    required String numeroControl,
    required String contrasena,
  }) async {
    late http.Response respuesta;

    try {
      respuesta = await _cliente
          .post(
            Uri.parse(kRutaLogin),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'numeroControl': numeroControl,
              'contrasena':    contrasena,
            }),
          )
          .timeout(_tiempoFuera);
    } catch (_) {
      // No hubo respuesta: el backend no está corriendo o hay problema de red.
      throw const AuthException(
        'No se pudo conectar con el servidor.\n'
        'Asegúrate de que el backend esté corriendo (npm run start:dev).',
      );
    }

    final cuerpo = _decodificar(respuesta);

    switch (respuesta.statusCode) {
      case 200:
        return RespuestaLogin(
          accessToken: cuerpo['accessToken'] as String,
          sesion:      Sesion.fromJson(cuerpo['sesion'] as Map<String, dynamic>),
        );
      case 400:
        throw const AuthException('Revisa los datos del formulario.');
      case 401:
        throw const AuthException(
          'Número de control o contraseña incorrectos.',
        );
      case 409:
        // El backend no permite dos sesiones activas para la misma cuenta.
        throw const AuthException(
          'Esta cuenta ya tiene una sesión activa.\n'
          'Cierra esa sesión antes de iniciar otra.',
        );
      default:
        throw AuthException(
          'Error inesperado del servidor (${respuesta.statusCode}).',
        );
    }
  }

  // Valida el token guardado y devuelve los datos actuales de la sesión.
  Future<Sesion> obtenerSesion(String token) async {
    late http.Response respuesta;

    try {
      respuesta = await _cliente
          .get(Uri.parse(kRutaMe), headers: _encabezados(token))
          .timeout(_tiempoFuera);
    } catch (_) {
      throw const AuthException(
        'No se pudo conectar con el servidor.',
      );
    }

    if (respuesta.statusCode != 200) {
      throw const AuthException('La sesión ya no es válida.');
    }

    return Sesion.fromJson(_decodificar(respuesta) as Map<String, dynamic>);
  }

  // Cierra la sesión en el servidor.
  Future<void> cerrarSesion(String token) async {
    try {
      await _cliente
          .post(Uri.parse(kRutaLogout), headers: _encabezados(token))
          .timeout(_tiempoFuera);
    } catch (_) {
    }
  }

  static Map<String, String> _encabezados(String token) => {
        'Authorization': 'Bearer $token',
        'Content-Type':  'application/json',
      };

  static dynamic _decodificar(http.Response respuesta) {
    try {
      return jsonDecode(respuesta.body);
    } catch (_) {
      return const <String, dynamic>{};
    }
  }
}

class ApiCliente {
  const ApiCliente(this._token);

  final String _token;

  Map<String, String> get encabezados => {
        'Authorization': 'Bearer $_token',
        'Content-Type':  'application/json',
      };
}
