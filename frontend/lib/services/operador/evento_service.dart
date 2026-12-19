import 'dart:convert';

import 'package:frontend/config/ambiente.dart';
import 'package:frontend/services/auth_service.dart';
import 'package:http/http.dart' as http;

class EventoApiException implements Exception {
  const EventoApiException(this.mensaje, [this.status]);
  final String mensaje;
  final int? status;

  @override
  String toString() => mensaje;
}

class EventoResumen {
  const EventoResumen({
    required this.id,
    required this.sucursalId,
    required this.sucursal,
    required this.zona,
    required this.numeroZona,
    required this.anomalia,
    required this.estado,
    required this.fechaHora,
    this.encargadoId,
  });

  final int id;
  final int sucursalId;
  final String sucursal;
  final String zona;
  final String numeroZona;
  final String anomalia;
  final String estado;
  final String fechaHora;
  final int? encargadoId;

  factory EventoResumen.fromJson(Map<String, dynamic> json) => EventoResumen(
    id: json['id'] as int,
    sucursalId: json['sucursal']['id'] as int,
    sucursal: json['sucursal']['nombre'] as String,
    zona: json['zona']['nombre'] as String,
    numeroZona: json['zona']['numero'] as String,
    anomalia: json['anomalia'] as String,
    estado: json['estado'] as String,
    fechaHora: json['fechaHora'] as String,
    encargadoId: (json['encargado'] as Map<String, dynamic>?)?['id'] as int?,
  );

  String get anomaliaEtiqueta => switch (anomalia) {
    'intrusión' => 'Intrusión',
    'incendio' => 'Incendio',
    'falla_sistema' => 'Falla del sistema',
    _ => anomalia,
  };

  String get estadoEtiqueta => switch (estado) {
    'pendiente' => 'Pendiente',
    'en_atencion' => 'En atención',
    'confirmado' => 'Confirmado',
    'resuelto' => 'Resuelto',
    'descartado' => 'Descartado',
    _ => estado,
  };

  String get estadoEncargado =>
      '$estadoEtiqueta · ${encargadoId == null ? 'Sin encargado' : 'Con encargado'}';
}

class ListaEventos {
  const ListaEventos({required this.sucursal, required this.eventos});
  final String? sucursal;
  final List<EventoResumen> eventos;

  factory ListaEventos.fromJson(Map<String, dynamic> json) => ListaEventos(
    sucursal: (json['sucursal'] as Map<String, dynamic>?)?['nombre'] as String?,
    eventos: (json['eventos'] as List)
        .map((e) => EventoResumen.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

class EventoService {
  EventoService({required String token, http.Client? cliente})
    : encabezados = ApiCliente(token).encabezados,
      _cliente = cliente ?? http.Client();

  final Map<String, String> encabezados;
  final http.Client _cliente;

  Future<Map<String, dynamic>> consultar(String ruta) async {
    late http.Response respuesta;
    try {
      respuesta = await _cliente
          .get(Uri.parse('$kApiBaseUrl$ruta'), headers: encabezados)
          .timeout(const Duration(seconds: 12));
    } catch (_) {
      throw const EventoApiException('No se pudo conectar con Argos.');
    }
    if (respuesta.statusCode != 200) {
      String mensaje = 'No se pudo obtener la información del evento.';
      try {
        final cuerpo = jsonDecode(utf8.decode(respuesta.bodyBytes));
        if (cuerpo is Map && cuerpo['message'] is String) {
          mensaje = cuerpo['message'] as String;
        }
      } catch (_) {}
      throw EventoApiException(mensaje, respuesta.statusCode);
    }
    return jsonDecode(utf8.decode(respuesta.bodyBytes)) as Map<String, dynamic>;
  }

  Future<ListaEventos> obtenerEnCurso() async =>
      ListaEventos.fromJson(await consultar('/eventos?enCurso=true'));

  void cerrar() => _cliente.close();
}
