import 'package:http/http.dart' as http;

import 'dart:convert';

import 'package:frontend/config/ambiente.dart';

//Modelos
//Un dia del horario semanal, el API devuelve dentro del objeto sucursal en GET/sucursales/id
class DiaHorario {
  DiaHorario({
    required this.dia, //dia de la semana
    required this.laborable, //true si tiene horario ese dia
    this.entrada, //Hora de apertura, es null si no es laborable
    this.salida, //Hora de cierre, es null si no es laborable
  });

  final String dia;
  bool laborable;
  String? entrada;
  String? salida;

  factory DiaHorario.fromJson(Map<String, dynamic> json) => DiaHorario(
    dia: json['dia'] as String,
    laborable: json['laborable'] as bool,
    entrada: json['entrada'] as String?,
    salida: json['salida'] as String?,
  );

  //Se serializa para enviar al API en PUT
  Map<String, dynamic> toJson() => {
    'dia': dia,
    'laborable': laborable,
    //El backend rechaza horas en dias no laborables
    if (laborable && entrada != null) 'entrada': entrada,
    if (laborable && salida != null) 'salida': salida,
  };
}

//Una fecha de descanso recurrente dia+mes
class FechaDescanso {
  const FechaDescanso({required this.dia, required this.mes});
  final int dia; //Dia del mes
  final int mes; //Mes del año

  factory FechaDescanso.fromJson(Map<String, dynamic> json) =>
      FechaDescanso(dia: json['dia'] as int, mes: json['mes'] as int);

  Map<String, dynamic> toJson() => {'dia': dia, 'mes': mes};
}

//Datos completos de la sucursal (inlcuyendo horario)
class DatosSucursal {
  DatosSucursal({
    required this.id,
    required this.nombre,
    required this.calle,
    required this.numero,
    required this.colonia,
    required this.cp,
    required this.zonaHoraria,
    required this.estado,
    required this.horario, //Lista de 7 dias de la semana
    required this.municipioId,
    this.municipio,
    this.estadoGeografico,
  });

  final int id;
  String nombre;
  String calle;
  String numero;
  String colonia;
  String cp;
  final String zonaHoraria;
  final String estado; //Activa o inactiva
  final List<DiaHorario> horario;
  final int municipioId;
  final String? municipio;
  final String? estadoGeografico;

  String get ubicacion => [?municipio, ?estadoGeografico].join(', ');
  String get direccion => '$calle $numero, $colonia, C.P. $cp';

  factory DatosSucursal.fromJson(Map<String, dynamic> json) {
    //El horario viene como lista de objetos en un json
    final horarioJson = (json['horario'] as List<dynamic>? ?? []);
    final municipio = json['municipio'] as Map<String, dynamic>?;
    final estado = municipio?['estado'] as Map<String, dynamic>?;
    return DatosSucursal(
      id: json['id'] as int,
      nombre: json['nombre'] as String,
      calle: json['calle'] as String,
      numero: json['numero'] as String,
      colonia: json['colonia'] as String,
      cp: json['cp'] as String,
      zonaHoraria: json['zonaHoraria'] as String,
      estado: json['estado'] as String,
      municipioId: json['municipioId'] as int,
      municipio: municipio?['nombre'] as String?,
      estadoGeografico: estado?['nombre'] as String?,
      horario: horarioJson
          .map((d) => DiaHorario.fromJson(d as Map<String, dynamic>))
          .toList(),
    );
  }
}

//Servicio
class SucursalService {
  SucursalService({required this.token});
  final String token;
  static const Duration _timeout = Duration(seconds: 10);
  Map<String, String> get _encabezados => {
    'Authorization': 'Bearer $token',
    'Content-Type': 'application/json',
  };

  Future<List<DatosSucursal>> listar({String? nombre, String? estado}) async {
    final busqueda = nombre?.trim() ?? '';
    final uri = Uri.parse('$kApiBaseUrl/sucursales').replace(
      queryParameters: {
        if (busqueda.isNotEmpty) 'nombre': busqueda,
        'estado': ?estado,
      },
    );
    late http.Response respuesta;
    try {
      respuesta = await http.get(uri, headers: _encabezados).timeout(_timeout);
    } catch (_) {
      throw const ApiException('No se pudo conectar con el servidor.');
    }
    if (respuesta.statusCode == 200) {
      final lista =
          jsonDecode(utf8.decode(respuesta.bodyBytes)) as List<dynamic>;
      return lista
          .map((item) => DatosSucursal.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    if (respuesta.statusCode == 403) {
      throw const ApiException('No tienes permiso para listar sucursales.');
    }
    throw ApiException(
      'No se pudieron cargar las sucursales (${respuesta.statusCode}).',
    );
  }

  //Obtiene los datos de la sucursal y su horario
  Future<DatosSucursal> obtener(int sucursalId) async {
    final uri = Uri.parse('$kApiBaseUrl/sucursales/$sucursalId');
    late http.Response r;
    try {
      r = await http.get(uri, headers: _encabezados).timeout(_timeout);
    } catch (_) {
      throw const ApiException('No se pudo conectar con el servidor.');
    }
    if (r.statusCode == 200) {
      return DatosSucursal.fromJson(_decodificarObjeto(r));
    }
    if (r.statusCode == 404) {
      throw const ApiException('Sucursal no encontrada');
    }
    throw ApiException('Error del servidor (${r.statusCode}).');
  }

  // Solo envía los campos que cambiaron
  Future<DatosSucursal> actualizarDatos(
    int sucursalId, {
    String? nombre,
    String? calle,
    String? numero,
    String? colonia,
    String? cp,
    int? municipioId,
  }) async {
    // Construye el body solo con los campos proporcionados.
    final body = <String, dynamic>{};
    if (nombre != null) body['nombre'] = nombre;
    if (calle != null) body['calle'] = calle;
    if (numero != null) body['numero'] = numero;
    if (colonia != null) body['colonia'] = colonia;
    if (cp != null) body['cp'] = cp;
    if (municipioId != null) body['municipioId'] = municipioId;

    final uri = Uri.parse('$kApiBaseUrl/sucursales/$sucursalId');
    late http.Response r;
    try {
      r = await http
          .patch(uri, headers: _encabezados, body: jsonEncode(body))
          .timeout(_timeout);
    } catch (_) {
      throw const ApiException('No se pudo conectar con el servidor.');
    }
    if (r.statusCode != 200) {
      throw _errorRespuesta(r, 'No se pudieron guardar los cambios');
    }
    return DatosSucursal.fromJson(_decodificarObjeto(r));
  }

  Future<({DatosSucursal sucursal, String? advertencia})> actualizarEstado(
    int sucursalId, {
    required bool activa,
  }) async {
    final uri = Uri.parse('$kApiBaseUrl/sucursales/$sucursalId/estado');
    late http.Response respuesta;
    try {
      respuesta = await http
          .patch(
            uri,
            headers: _encabezados,
            body: jsonEncode({'estado': activa ? 'activa' : 'inactiva'}),
          )
          .timeout(_timeout);
    } catch (_) {
      throw const ApiException('No se pudo conectar con el servidor.');
    }
    if (respuesta.statusCode != 200) {
      throw _errorRespuesta(respuesta, 'No se pudo actualizar el estado');
    }
    final datos = _decodificarObjeto(respuesta);
    return (
      sucursal: DatosSucursal.fromJson(datos),
      advertencia: datos['advertencia'] as String?,
    );
  }

  // Actualiza el horario semanal completo.
  Future<List<DiaHorario>> actualizarHorario(
    int sucursalId,
    List<DiaHorario> dias,
  ) async {
    final normalizados = dias.map(_normalizarDia).toList();
    final body = jsonEncode({
      'dias': normalizados.map((dia) => dia.toJson()).toList(),
    });
    final uri = Uri.parse('$kApiBaseUrl/sucursales/$sucursalId/horario');
    late http.Response r;
    try {
      r = await http
          .put(uri, headers: _encabezados, body: body)
          .timeout(_timeout);
    } catch (_) {
      throw const ApiException('No se pudo conectar con el servidor.');
    }
    if (r.statusCode != 200) {
      throw _errorRespuesta(r, 'No se pudo actualizar el horario');
    }
    return normalizados;
  }

  static DiaHorario _normalizarDia(DiaHorario dia) {
    if (!dia.laborable) return DiaHorario(dia: dia.dia, laborable: false);

    final entrada = _normalizarHora(dia.entrada);
    final salida = _normalizarHora(dia.salida);
    if (entrada == null || salida == null) {
      throw ApiException(
        'El día ${dia.dia} está marcado como laborable y necesita apertura y cierre en formato HH:MM (por ejemplo 09:00).',
      );
    }
    if (entrada.compareTo(salida) >= 0) {
      throw ApiException(
        'En ${dia.dia}, la hora de cierre debe ser posterior a la de apertura.',
      );
    }
    return DiaHorario(
      dia: dia.dia,
      laborable: true,
      entrada: entrada,
      salida: salida,
    );
  }

  // Acepta 9, 9:5 o 9:00 h y devuelve una hora en formato HH:MM.
  static String? _normalizarHora(String? valor) {
    final texto = valor
        ?.trim()
        .toLowerCase()
        .replaceAll(RegExp(r'\s*h(rs)?\.?$'), '')
        .trim();
    final coincide = RegExp(r'^(\d{1,2})(?::(\d{1,2}))?$')
        .firstMatch(texto ?? '');
    if (coincide == null) return null;
    final hora = int.parse(coincide.group(1)!);
    final minuto = int.tryParse(coincide.group(2) ?? '0') ?? 0;
    if (hora > 23 || minuto > 59) return null;
    return '${hora.toString().padLeft(2, '0')}:${minuto.toString().padLeft(2, '0')}';
  }

  static Map<String, dynamic> _decodificarObjeto(http.Response respuesta) =>
      jsonDecode(utf8.decode(respuesta.bodyBytes)) as Map<String, dynamic>;

  static ApiException _errorRespuesta(http.Response respuesta, String mensaje) {
    try {
      final datos = jsonDecode(utf8.decode(respuesta.bodyBytes));
      if (datos is Map<String, dynamic>) {
        final detalle = datos['message'];
        if (detalle is String) return ApiException(detalle);
        if (detalle is List && detalle.isNotEmpty) {
          return ApiException(detalle.join('\n'));
        }
      }
    } on FormatException {
      // Los errores de proxies pueden llegar como texto o HTML.
    }
    return ApiException('$mensaje (${respuesta.statusCode}).');
  }

  //Obtiene los descansos recurrrentes de la sucursal
  Future<List<FechaDescanso>> obtenerDescansos(int sucursalId) async {
    final uri = Uri.parse('$kApiBaseUrl/sucursales/$sucursalId/descansos');
    late http.Response r;
    try {
      r = await http.get(uri, headers: _encabezados).timeout(_timeout);
    } catch (_) {
      throw const ApiException('No se pudo conectar con el servidor.');
    }
    if (r.statusCode == 200) {
      final json = jsonDecode(r.body) as Map<String, dynamic>;
      // El API devuelve { fechas: [...] }
      final lista = (json['fechas'] as List<dynamic>? ?? []);
      return lista
          .map((f) => FechaDescanso.fromJson(f as Map<String, dynamic>))
          .toList();
    }
    throw ApiException('Error del servidor (${r.statusCode}).');
  }

  //Remplaza todos los descansos recurrentes
  Future<void> actualizarDescansos(
    int sucursalId,
    List<FechaDescanso> fechas,
  ) async {
    final body = jsonEncode({'fechas': fechas.map((f) => f.toJson()).toList()});
    final uri = Uri.parse('$kApiBaseUrl/sucursales/$sucursalId/descansos');
    late http.Response r;
    try {
      r = await http
          .put(uri, headers: _encabezados, body: body)
          .timeout(_timeout);
    } catch (_) {
      throw const ApiException('No se pudo conectar con el servidor.');
    }
    if (r.statusCode != 200) {
      throw ApiException(
        'No se pudieron guardar los descansos (${r.statusCode}).',
      );
    }
  }
}

//Se reutiliza ApiExcepcion del servidor_service pero la definicion para que la sucursal_service.dar sea independiente.
class ApiException implements Exception {
  const ApiException(this.mensaje);
  final String mensaje;
  @override
  String toString() => mensaje;
}
