import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:frontend/services/auth_service.dart';

// Almacenamiento seguro del token y de la sesión.
class AlmacenSesion {
  AlmacenSesion()
      : _storage = const FlutterSecureStorage(
          aOptions: AndroidOptions(encryptedSharedPreferences: true),
        );

  final FlutterSecureStorage _storage;

  static const String _claveToken = 'argos.access_token';
  static const String _claveSesion = 'argos.sesion';

  // Guarda el token y los datos de la sesión.
  Future<void> guardar(String token, Sesion sesion) async {
    await _storage.write(key: _claveToken, value: token);
    await _storage.write(key: _claveSesion, value: jsonEncode(sesion.toJson()));
  }

  // Devuelve el token guardado, o null si no hay sesión previa.
  Future<String?> leerToken() => _storage.read(key: _claveToken);

  // Devuelve la sesión guardada, o null si nunca se inició sesión.
  Future<Sesion?> leerSesion() async {
    final crudo = await _storage.read(key: _claveSesion);
    if (crudo == null) return null;
    try {
      return Sesion.fromJson(jsonDecode(crudo) as Map<String, dynamic>);
    } catch (_) {
      await limpiar();
      return null;
    }
  }

  // Borra token y sesión (al cerrar sesión o fallar la validación).
  Future<void> limpiar() async {
    await _storage.delete(key: _claveToken);
    await _storage.delete(key: _claveSesion);
  }
}
