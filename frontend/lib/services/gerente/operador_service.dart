import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:frontend/config/ambiente.dart';

// Etiqueta legible para el estado de cuenta que devuelve el API.
String etiquetaEstadoUsuario(String estado) => switch (estado) {
  'activo' => 'Activo',
  'inactivo' => 'Inactivo',
  'bloqueado' => 'Bloqueado',
  'eliminado' => 'Eliminado',
  _ => estado,
};

// Valor del enum que espera el API a partir de la etiqueta de la interfaz.
String? valorEstadoUsuario(String etiqueta) => switch (etiqueta) {
  'Activo' => 'activo',
  'Inactivo' => 'inactivo',
  'Bloqueado' => 'bloqueado',
  'Eliminado' => 'eliminado',
  _ => null,
};

// Resumen de un operador, lo que devuelve GET /usuarios.
class OperadorResumen {
  const OperadorResumen({
    required this.id,
    required this.nombre,
    required this.apellido,
    required this.numeroControl,
    required this.rol,
    required this.estado,
    this.sucursalId,
  });

  final int id;
  final String nombre;
  final String apellido;
  final String numeroControl;
  final String rol;
  final String estado;
  final int? sucursalId;

  factory OperadorResumen.fromJson(Map<String, dynamic> json) =>
      OperadorResumen(
        id: json['id'] as int,
        nombre: json['nombre'] as String,
        apellido: json['apellido'] as String,
        numeroControl: json['numeroControl'] as String,
        rol: json['rol'] as String,
        estado: json['estado'] as String,
        sucursalId: json['sucursalId'] as int?,
      );

  String get nombreCompleto => '$nombre $apellido';
  String get estadoEtiqueta => etiquetaEstadoUsuario(estado);
  String get rolEtiqueta =>
      rol.substring(0, 1).toUpperCase() + rol.substring(1);
}

// Bloqueo vigente de un operador, viene dentro del detalle del usuario.
class BloqueoVigente {
  const BloqueoVigente({required this.inicio, required this.vencimientoPrevio});

  final DateTime inicio;
  final DateTime vencimientoPrevio;

  factory BloqueoVigente.fromJson(Map<String, dynamic> json) => BloqueoVigente(
    inicio: DateTime.parse(json['inicio'] as String),
    vencimientoPrevio: DateTime.parse(json['vencimientoPrevisto'] as String),
  );
}

// Detalle completo del operador para la ficha, GET /usuarios/:id.
class OperadorDetalle {
  const OperadorDetalle({
    required this.id,
    required this.nombre,
    required this.apellido,
    required this.numeroControl,
    required this.rol,
    required this.estado,
    this.sucursalId,
    this.bloqueo,
  });

  final int id;
  final String nombre;
  final String apellido;
  final String numeroControl;
  final String rol;
  final String estado;
  final int? sucursalId;
  final BloqueoVigente? bloqueo;

  factory OperadorDetalle.fromJson(Map<String, dynamic> json) {
    final bloqueoJson = json['bloqueo'] as Map<String, dynamic>?;
    final vigente = bloqueoJson?['vigente'] == true;

    return OperadorDetalle(
      id: json['id'] as int,
      nombre: json['nombre'] as String,
      apellido: json['apellido'] as String,
      numeroControl: json['numeroControl'] as String,
      rol: json['rol'] as String,
      estado: json['estado'] as String,
      sucursalId: json['sucursalId'] as int?,
      bloqueo: vigente ? BloqueoVigente.fromJson(bloqueoJson!) : null,
    );
  }

  String get nombreCompleto => '$nombre $apellido';
  String get estadoEtiqueta => etiquetaEstadoUsuario(estado);
  String get rolEtiqueta =>
      rol.substring(0, 1).toUpperCase() + rol.substring(1);
}

// Error del API con mensaje listo para mostrarse en la interfaz.
class ApiException implements Exception {
  const ApiException(this.mensaje);
  final String mensaje;

  @override
  String toString() => mensaje;
}

// Servicio HTTP para los endpoints de usuarios del gerente.
class OperadorService {
  OperadorService({required this.token});

  final String token;
  static const Duration _timeout = Duration(seconds: 10);

  Map<String, String> get _encabezados => {
    'Authorization': 'Bearer $token',
    'Content-Type': 'application/json',
  };

  // Lista de operadores de la sucursal del gerente.
  Future<List<OperadorResumen>> listar({
    String? nombre,
    String? numeroControl,
    String? estado,
  }) async {
    final params = <String, String>{};
    if (nombre != null && nombre.trim().isNotEmpty) {
      params['nombre'] = nombre.trim();
    }
    if (numeroControl != null && numeroControl.trim().isNotEmpty) {
      params['numeroControl'] = numeroControl.trim();
    }
    final valorEstado = estado == null ? null : valorEstadoUsuario(estado);
    if (valorEstado != null) params['estado'] = valorEstado;

    final uri = Uri.parse('$kApiBaseUrl/usuarios')
        .replace(queryParameters: params);
    late http.Response respuesta;
    try {
      respuesta = await http.get(uri, headers: _encabezados).timeout(_timeout);
    } catch (_) {
      throw const ApiException('No se puede conectar con el servidor.');
    }

    if (respuesta.statusCode == 200) {
      final lista = jsonDecode(respuesta.body) as List<dynamic>;
      return lista
          .map((e) => OperadorResumen.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    if (respuesta.statusCode == 403) {
      throw const ApiException('No tienes permiso de ver esta lista.');
    }
    throw ApiException('Error del servidor (${respuesta.statusCode}).');
  }

  // Ficha completa de un operador
  Future<OperadorDetalle> obtenerDetalle(int id) async {
    final uri = Uri.parse('$kApiBaseUrl/usuarios/$id');
    late http.Response respuesta;
    try {
      respuesta = await http.get(uri, headers: _encabezados).timeout(_timeout);
    } catch (_) {
      throw const ApiException('No se puede conectar con el servidor.');
    }
    if (respuesta.statusCode == 200) {
      return OperadorDetalle.fromJson(
        jsonDecode(respuesta.body) as Map<String, dynamic>,
      );
    }
    if (respuesta.statusCode == 404) {
      throw const ApiException('Operador no encontrado.');
    }
    if (respuesta.statusCode == 403) {
      throw const ApiException('No tienes permiso para ver esta ficha.');
    }
    throw ApiException('Error del servidor (${respuesta.statusCode}).');
  }

  Future<OperadorDetalle> actualizar(
    int id, {
    required String nombre,
    required String apellido,
    required String numeroControl,
    String? rol,
    int? sucursalId,
  }) async {
    final uri = Uri.parse('$kApiBaseUrl/usuarios/$id');
    final cuerpo = jsonEncode({
      'nombre': nombre.trim(),
      'apellido': apellido.trim(),
      'numeroControl': numeroControl.trim(),
      'rol': ?rol,
      'sucursalId': ?sucursalId,
    });
    late http.Response respuesta;
    try {
      respuesta = await http
          .patch(uri, headers: _encabezados, body: cuerpo)
          .timeout(_timeout);
    } catch (_) {
      throw const ApiException('No se puede conectar con el servidor.');
    }

    final crudo = utf8.decode(respuesta.bodyBytes, allowMalformed: true);
    if (respuesta.statusCode == 200) {
      return OperadorDetalle.fromJson(
        jsonDecode(crudo) as Map<String, dynamic>,
      );
    }
    try {
      final cuerpo = jsonDecode(crudo);
      if (cuerpo is Map<String, dynamic>) {
        final mensaje = cuerpo['message'];
        if (mensaje is String) throw ApiException(mensaje);
        if (mensaje is List && mensaje.isNotEmpty) {
          throw ApiException(mensaje.join('\n'));
        }
      }
    } on FormatException {
      // Algunas respuestas del servidor no incluyen JSON.
    }
    throw ApiException(
      'No se pudo actualizar la cuenta (${respuesta.statusCode}).',
    );
  }

  // Registra un operador en la sucursal indicada, POST /usuarios/operadores.
  Future<OperadorResumen> crear({
    required String nombre,
    required String apellido,
    required String numeroControl,
    required String contrasena,
    int? sucursalId,
  }) async {
    final cuerpo = jsonEncode({
      'nombre': nombre.trim(),
      'apellido': apellido.trim(),
      'numeroControl': numeroControl.trim(),
      'contrasena': contrasena,
      'sucursalId': ?sucursalId,
    });

    final uri = Uri.parse('$kApiBaseUrl/usuarios/operadores');
    late http.Response respuesta;
    try {
      respuesta = await http
          .post(uri, headers: _encabezados, body: cuerpo)
          .timeout(_timeout);
    } catch (_) {
      throw const ApiException('No se puede conectar con el servidor.');
    }

    if (respuesta.statusCode == 201) {
      return OperadorResumen.fromJson(
        jsonDecode(respuesta.body) as Map<String, dynamic>,
      );
    }
    if (respuesta.statusCode == 409) {
      throw const ApiException(
        'Ya existe una cuenta con ese número de control.',
      );
    }
    if (respuesta.statusCode == 403) {
      throw const ApiException('No tienes permiso para registrar operadores.');
    }
    if (respuesta.statusCode == 400) {
      throw const ApiException(
        'Los datos del operador no son válidos. Revisa los campos.',
      );
    }
    throw ApiException('Error del servidor (${respuesta.statusCode}).');
  }

  // Activa o desactiva la cuenta de un operador de la sucursal.
  // PATCH /usuarios/:id/estado con estado 'activo' o 'inactivo'.
  Future<void> actualizarEstado(int id, String estado) async {
    final cuerpo = jsonEncode({
      'estado': valorEstadoUsuario(estado) ?? 'inactivo',
    });
    final uri = Uri.parse('$kApiBaseUrl/usuarios/$id/estado');
    late http.Response respuesta;
    try {
      respuesta = await http
          .patch(uri, headers: _encabezados, body: cuerpo)
          .timeout(_timeout);
    } catch (_) {
      throw const ApiException('No se puede conectar con el servidor.');
    }
    if (respuesta.statusCode == 200) return;
    if (respuesta.statusCode == 404) {
      throw const ApiException('Operador no encontrado.');
    }
    if (respuesta.statusCode == 403) {
      throw const ApiException('No tienes permiso para cambiar el estado.');
    }
    if (respuesta.statusCode == 409) {
      throw const ApiException(
        'La cuenta está bloqueada; resuelve el bloqueo antes de cambiar su '
        'estado.',
      );
    }
    throw ApiException('Error del servidor (${respuesta.statusCode}).');
  }
}
