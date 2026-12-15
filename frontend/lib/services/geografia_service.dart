import 'dart:convert';

import 'package:frontend/config/ambiente.dart';
import 'package:http/http.dart' as http;

class EstadoGeo {
  const EstadoGeo({required this.id, required this.nombre});
  final int id;
  final String nombre;

  factory EstadoGeo.fromJson(Map<String, dynamic> json) =>
      EstadoGeo(id: json['id'] as int, nombre: json['nombre'] as String);
}

class MunicipioGeo {
  const MunicipioGeo({required this.id, required this.nombre});
  final int id;
  final String nombre;

  factory MunicipioGeo.fromJson(Map<String, dynamic> json) =>
      MunicipioGeo(id: json['id'] as int, nombre: json['nombre'] as String);
}

class GeografiaService {
  const GeografiaService({required this.token});

  final String token;
  static const _timeout = Duration(seconds: 10);

  Map<String, String> get _headers => {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };

  Future<List<EstadoGeo>> listarEstados() async {
    final r = await http
        .get(
          Uri.parse('$kApiBaseUrl/geografia/estados'),
          headers: _headers,
        )
        .timeout(_timeout);
    if (r.statusCode == 200) {
      return (jsonDecode(r.body) as List<dynamic>)
          .map((e) => EstadoGeo.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  Future<List<MunicipioGeo>> listarMunicipios(int estadoId) async {
    final r = await http
        .get(
          Uri.parse(
            '$kApiBaseUrl/geografia/estados/$estadoId/municipios',
          ),
          headers: _headers,
        )
        .timeout(_timeout);
    if (r.statusCode == 200) {
      return (jsonDecode(r.body) as List<dynamic>)
          .map((e) => MunicipioGeo.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    return [];
  }
}
