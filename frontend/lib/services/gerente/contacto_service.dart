import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:frontend/config/ambiente.dart';

// Etiqueta legible del rol de contacto.
String etiquetaRolContacto(String rol) => switch (rol) {
  'emergencia' => 'Emergencia',
  'seguridad' => 'Seguridad',
  'administrativo' => 'Administrativo',
  _ => rol,
};

// Valor del enum que espera el API a partir de la etiqueta.
String? valorRolContacto(String etiqueta) => switch (etiqueta) {
  'Emergencia' => 'emergencia',
  'Seguridad' => 'seguridad',
  'Administrativo' => 'administrativo',
  _ => null,
};

// Modelo de un contacto de la sucursal.
class ContactoSucursal {
  const ContactoSucursal({
    required this.id,
    required this.nombre,
    required this.telefono,
    required this.rol,
    this.correo,
    this.activo = true,
  });

  final int id;
  final String nombre;
  final String telefono;
  final String rol;
  final String? correo;
  final bool activo;

  factory ContactoSucursal.fromJson(Map<String, dynamic> json) =>
      ContactoSucursal(
        id: json['id'] as int,
        nombre: json['nombre'] as String,
        telefono: json['telefono'] as String,
        rol: json['rol'] as String,
        correo: json['correo'] as String?,
        activo: json['activo'] as bool? ?? true,
      );

  String get rolEtiqueta => etiquetaRolContacto(rol);
}

// Error del API de contactos con mensaje listo para la interfaz.
class ContactoException implements Exception {
  const ContactoException(this.mensaje);
  final String mensaje;

  @override
  String toString() => mensaje;
}

// Servicio HTTP para /sucursales/:id/contactos.
class ContactoService {
  ContactoService({required this.token, required this.sucursalId});

  final String token;
  final int sucursalId;
  static const Duration _timeout = Duration(seconds: 10);

  Map<String, String> get _encabezados => {
    'Authorization': 'Bearer $token',
    'Content-Type': 'application/json',
  };

  Uri get _base => Uri.parse('$kApiBaseUrl/sucursales/$sucursalId/contactos');

  Future<http.Response> _peticion(Future<http.Response> Function() accion) {
    return accion().timeout(_timeout);
  }

  Never _fallo() =>
      throw const ContactoException('No se puede conectar con el servidor.');

  // Lista de contactos activos de la sucursal.
  Future<List<ContactoSucursal>> listar() async {
    late http.Response r;
    try {
      r = await _peticion(() => http.get(_base, headers: _encabezados));
    } catch (_) {
      _fallo();
    }
    if (r.statusCode == 200) {
      final lista = jsonDecode(r.body) as List<dynamic>;
      return lista
          .map((e) => ContactoSucursal.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    throw ContactoException(
      'No se pudieron cargar los contactos (${r.statusCode}).',
    );
  }

  // Crea un contacto nuevo.
  Future<ContactoSucursal> crear({
    required String nombre,
    required String telefono,
    required String rol,
    String? correo,
  }) async {
    final valorRol = valorRolContacto(rol);
    final cuerpo = jsonEncode({
      'nombre': nombre.trim(),
      'telefono': telefono.trim(),
      'rol': valorRol,
      if (correo != null && correo.trim().isNotEmpty) 'correo': correo.trim(),
    });
    late http.Response r;
    try {
      r = await _peticion(
        () => http.post(_base, headers: _encabezados, body: cuerpo),
      );
    } catch (_) {
      _fallo();
    }
    if (r.statusCode == 201) {
      return ContactoSucursal.fromJson(
        jsonDecode(r.body) as Map<String, dynamic>,
      );
    }
    throw ContactoException('No se pudo crear el contacto (${r.statusCode}).');
  }

  // Edita un contacto existente.
  Future<void> actualizar(
    int contactoId, {
    String? nombre,
    String? telefono,
    String? rol,
    String? correo,
  }) async {
    final cuerpo = <String, dynamic>{};
    if (nombre != null) cuerpo['nombre'] = nombre.trim();
    if (telefono != null) cuerpo['telefono'] = telefono.trim();
    final valorRol = rol == null ? null : valorRolContacto(rol);
    if (valorRol != null) cuerpo['rol'] = valorRol;
    if (correo != null) cuerpo['correo'] = correo.trim();

    final uri = Uri.parse('$_base/$contactoId');
    late http.Response r;
    try {
      r = await _peticion(
        () => http.patch(uri, headers: _encabezados, body: jsonEncode(cuerpo)),
      );
    } catch (_) {
      _fallo();
    }
    if (r.statusCode != 200) {
      throw ContactoException(
        'No se pudo actualizar el contacto (${r.statusCode}).',
      );
    }
  }

  // Retira un contacto y devuelve la advertencia del API, si la hay.
  Future<String?> retirar(int contactoId) async {
    final uri = Uri.parse('$_base/$contactoId');
    late http.Response r;
    try {
      r = await _peticion(() => http.delete(uri, headers: _encabezados));
    } catch (_) {
      _fallo();
    }
    if (r.statusCode == 200) {
      final cuerpo = jsonDecode(r.body) as Map<String, dynamic>;
      return cuerpo['advertencia'] as String?;
    }
    throw ContactoException(
      'No se pudo retirar el contacto (${r.statusCode}).',
    );
  }
}
