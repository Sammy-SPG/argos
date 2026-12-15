import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:frontend/config/ambiente.dart';

// Etiqueta legible para cualquier estado en minúscula del API.
String etiquetaEstado(String estado) => switch (estado) {
  'activa' || 'activo' => estado == 'activa' ? 'Activa' : 'Activo',
  'inactiva' => 'Inactiva',
  'inactivo' => 'Inactivo',
  'bloqueado' => 'Bloqueado',
  'mantenimiento' => 'Mantenimiento',
  'eliminado' => 'Eliminado',
  _ => estado,
};

// Valor del enum que espera el API a partir de la etiqueta de la interfaz.
String? valorEstado(String etiqueta) => switch (etiqueta) {
  'Activa' => 'activa',
  'Activo' => 'activo',
  'Inactiva' => 'inactiva',
  'Inactivo' => 'inactivo',
  'Bloqueado' => 'bloqueado',
  'Mantenimiento' => 'mantenimiento',
  'Eliminado' => 'eliminado',
  _ => null,
};

// Error del API de monitoreo con mensaje listo para la interfaz.
class MonitoreoException implements Exception {
  const MonitoreoException(this.mensaje);
  final String mensaje;

  @override
  String toString() => mensaje;
}

// Partición de la sucursal.
class Particion {
  const Particion({
    required this.id,
    required this.codigoCuenta,
    required this.numero,
    required this.estado,
  });

  final int id;
  final String codigoCuenta;
  final String? numero;
  final String estado;

  factory Particion.fromJson(Map<String, dynamic> json) => Particion(
    id: json['id'] as int,
    codigoCuenta: json['codigoCuenta'] as String,
    numero: json['numero'] as String?,
    estado: json['estado'] as String,
  );

  String get etiqueta => 'Partición ${numero ?? codigoCuenta}';
  String get estadoEtiqueta => etiquetaEstado(estado);
}

// Zona de una partición o de la sucursal directamente.
class Zona {
  const Zona({
    required this.id,
    required this.tipo,
    required this.nombre,
    required this.numero,
    required this.descripcion,
    required this.estado,
    this.particionId,
  });

  final int id;
  final int? particionId;
  final String tipo;
  final String nombre;
  final String numero;
  final String descripcion;
  final String estado;

  factory Zona.fromJson(Map<String, dynamic> json) => Zona(
    id: json['id'] as int,
    particionId: json['particionId'] as int?,
    tipo: json['tipo'] as String,
    nombre: json['nombre'] as String,
    numero: json['numero'] as String,
    descripcion: json['descripcion'] as String,
    estado: json['estado'] as String,
  );

  String get estadoEtiqueta => etiquetaEstado(estado);
}

// Zona con su lista de sensores, lo que devuelve GET /zonas/:id.
class ZonaDetalle extends Zona {
  const ZonaDetalle({
    required super.id,
    required super.tipo,
    required super.nombre,
    required super.numero,
    required super.descripcion,
    required super.estado,
    super.particionId,
    required this.sensores,
  });

  final List<Sensor> sensores;

  factory ZonaDetalle.fromJson(Map<String, dynamic> json) {
    final sensores = (json['sensores'] as List<dynamic>? ?? <dynamic>[])
        .map((s) => Sensor.fromJson(s as Map<String, dynamic>))
        .toList();
    return ZonaDetalle(
      id: json['id'] as int,
      particionId: json['particionId'] as int?,
      tipo: json['tipo'] as String,
      nombre: json['nombre'] as String,
      numero: json['numero'] as String,
      descripcion: json['descripcion'] as String,
      estado: json['estado'] as String,
      sensores: sensores,
    );
  }
}

// Sensor asociado a una zona.
class Sensor {
  const Sensor({
    required this.id,
    required this.etiqueta,
    required this.descripcion,
    required this.estado,
    this.tipo,
    this.identificadorSenal,
    this.numeroSerie,
  });

  final int id;
  final String? tipo;
  final String etiqueta;
  final String descripcion;
  final String? identificadorSenal;
  final String? numeroSerie;
  final String estado;

  factory Sensor.fromJson(Map<String, dynamic> json) => Sensor(
    id: json['id'] as int,
    tipo: json['tipo'] as String?,
    etiqueta: json['etiqueta'] as String,
    descripcion: json['descripcion'] as String,
    identificadorSenal: json['identificadorSenal'] as String?,
    numeroSerie: json['numeroSerie'] as String?,
    estado: json['estado'] as String,
  );

  String get estadoEtiqueta => etiquetaEstado(estado);
}

// Servicio HTTP para particiones, zonas y sensores del monitoreo.
class MonitoreoService {
  MonitoreoService({required this.token, required this.sucursalId});

  final String token;
  final int sucursalId;
  static const Duration _timeout = Duration(seconds: 10);

  Map<String, String> get _encabezados => {
    'Authorization': 'Bearer $token',
    'Content-Type': 'application/json',
  };

  Future<http.Response> _peticion(Future<http.Response> Function() accion) {
    return accion().timeout(_timeout);
  }

  Never _falloConexion() =>
      throw const MonitoreoException('No se puede conectar con el servidor.');

  // Particiones 

  Future<List<Particion>> listarParticiones() async {
    final uri = Uri.parse('$kApiBaseUrl/sucursales/$sucursalId/particiones');
    late http.Response r;
    try {
      r = await _peticion(() => http.get(uri, headers: _encabezados));
    } catch (_) {
      _falloConexion();
    }
    if (r.statusCode == 200) {
      final lista = jsonDecode(r.body) as List<dynamic>;
      return lista
          .map((e) => Particion.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    throw MonitoreoException(
      'No se pudieron cargar las particiones (${r.statusCode}).',
    );
  }

  Future<Particion> crearParticion({
    required String codigoCuenta,
    required String numero,
    String estado = 'Activa',
  }) async {
    final valor = valorEstado(estado);
    final cuerpo = jsonEncode({
      'codigoCuenta': codigoCuenta.trim(),
      'numero': numero.trim(),
      'estado': ?valor,
    });
    final uri = Uri.parse('$kApiBaseUrl/sucursales/$sucursalId/particiones');
    late http.Response r;
    try {
      r = await _peticion(
        () => http.post(uri, headers: _encabezados, body: cuerpo),
      );
    } catch (_) {
      _falloConexion();
    }
    if (r.statusCode == 201) {
      return Particion.fromJson(jsonDecode(r.body) as Map<String, dynamic>);
    }
    if (r.statusCode == 409) {
      throw const MonitoreoException(
        'La sucursal ya tiene una partición con esta cuenta y número.',
      );
    }
    throw MonitoreoException(
      'No se pudo crear la partición (${r.statusCode}).',
    );
  }

  Future<void> actualizarParticion(
    int id, {
    String? codigoCuenta,
    String? numero,
    String? estado,
  }) async {
    final cuerpo = <String, dynamic>{};
    if (codigoCuenta != null) cuerpo['codigoCuenta'] = codigoCuenta.trim();
    if (numero != null) cuerpo['numero'] = numero.trim();
    final valor = estado == null ? null : valorEstado(estado);
    if (valor != null) cuerpo['estado'] = valor;

    final uri = Uri.parse(
      '$kApiBaseUrl/sucursales/$sucursalId/particiones/$id',
    );
    late http.Response r;
    try {
      r = await _peticion(
        () => http.patch(uri, headers: _encabezados, body: jsonEncode(cuerpo)),
      );
    } catch (_) {
      _falloConexion();
    }
    if (r.statusCode != 200) {
      throw MonitoreoException(
        'No se pudo actualizar la partición (${r.statusCode}).',
      );
    }
  }

  //  Zonas 

  // Devuelve todas las zonas de la sucursal; el filtrado por partición
  // se hace en el cliente porque el API solo acepta particionId numérico.
  Future<List<Zona>> listarZonas() async {
    final uri = Uri.parse('$kApiBaseUrl/sucursales/$sucursalId/zonas');
    late http.Response r;
    try {
      r = await _peticion(() => http.get(uri, headers: _encabezados));
    } catch (_) {
      _falloConexion();
    }
    if (r.statusCode == 200) {
      final lista = jsonDecode(r.body) as List<dynamic>;
      return lista
          .map((e) => Zona.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    throw MonitoreoException(
      'No se pudieron cargar las zonas (${r.statusCode}).',
    );
  }

  Future<ZonaDetalle> consultarZona(int id) async {
    final uri = Uri.parse('$kApiBaseUrl/sucursales/$sucursalId/zonas/$id');
    late http.Response r;
    try {
      r = await _peticion(() => http.get(uri, headers: _encabezados));
    } catch (_) {
      _falloConexion();
    }
    if (r.statusCode == 200) {
      return ZonaDetalle.fromJson(jsonDecode(r.body) as Map<String, dynamic>);
    }
    throw MonitoreoException('No se pudo consultar la zona (${r.statusCode}).');
  }

  Future<Zona> crearZona({
    required String tipo,
    required String nombre,
    required String numero,
    required String descripcion,
    String estado = 'Activa',
    int? particionId,
  }) async {
    final valor = valorEstado(estado);
    final cuerpo = jsonEncode({
      'tipo': tipo.trim(),
      'nombre': nombre.trim(),
      'numero': numero.trim(),
      'descripcion': descripcion.trim(),
      'estado': ?valor,
      'particionId': particionId,
    });
    final uri = Uri.parse('$kApiBaseUrl/sucursales/$sucursalId/zonas');
    late http.Response r;
    try {
      r = await _peticion(
        () => http.post(uri, headers: _encabezados, body: cuerpo),
      );
    } catch (_) {
      _falloConexion();
    }
    if (r.statusCode == 201) {
      return Zona.fromJson(jsonDecode(r.body) as Map<String, dynamic>);
    }
    if (r.statusCode == 409) {
      throw const MonitoreoException(
        'El número de zona ya está registrado en esa partición o sucursal.',
      );
    }
    throw MonitoreoException('No se pudo crear la zona (${r.statusCode}).');
  }

  Future<void> actualizarZona(
    int id, {
    String? tipo,
    String? nombre,
    String? numero,
    String? descripcion,
    String? estado,
  }) async {
    final cuerpo = <String, dynamic>{};
    if (tipo != null) cuerpo['tipo'] = tipo.trim();
    if (nombre != null) cuerpo['nombre'] = nombre.trim();
    if (numero != null) cuerpo['numero'] = numero.trim();
    if (descripcion != null) cuerpo['descripcion'] = descripcion.trim();
    final valor = estado == null ? null : valorEstado(estado);
    if (valor != null) cuerpo['estado'] = valor;

    final uri = Uri.parse('$kApiBaseUrl/sucursales/$sucursalId/zonas/$id');
    late http.Response r;
    try {
      r = await _peticion(
        () => http.patch(uri, headers: _encabezados, body: jsonEncode(cuerpo)),
      );
    } catch (_) {
      _falloConexion();
    }
    if (r.statusCode != 200) {
      throw MonitoreoException(
        'No se pudo actualizar la zona (${r.statusCode}).',
      );
    }
  }

  // Sensores 

  Future<List<Sensor>> listarSensores(int zonaId) async {
    final uri = Uri.parse(
      '$kApiBaseUrl/sucursales/$sucursalId/zonas/$zonaId/sensores',
    );
    late http.Response r;
    try {
      r = await _peticion(() => http.get(uri, headers: _encabezados));
    } catch (_) {
      _falloConexion();
    }
    if (r.statusCode == 200) {
      final lista = jsonDecode(r.body) as List<dynamic>;
      return lista
          .map((e) => Sensor.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    throw MonitoreoException(
      'No se pudieron cargar los sensores (${r.statusCode}).',
    );
  }

  Future<Sensor> crearSensor(
    int zonaId, {
    required String tipo,
    required String etiqueta,
    required String descripcion,
    String? identificadorSenal,
    String? numeroSerie,
    String estado = 'Activo',
  }) async {
    final valor = valorEstado(estado);
    final cuerpo = jsonEncode({
      'tipo': tipo.trim(),
      'etiqueta': etiqueta.trim(),
      'descripcion': descripcion.trim(),
      if (identificadorSenal != null && identificadorSenal.trim().isNotEmpty)
        'identificadorSenal': identificadorSenal.trim(),
      if (numeroSerie != null && numeroSerie.trim().isNotEmpty)
        'numeroSerie': numeroSerie.trim(),
      'estado': ?valor,
    });
    final uri = Uri.parse(
      '$kApiBaseUrl/sucursales/$sucursalId/zonas/$zonaId/sensores',
    );
    late http.Response r;
    try {
      r = await _peticion(
        () => http.post(uri, headers: _encabezados, body: cuerpo),
      );
    } catch (_) {
      _falloConexion();
    }
    if (r.statusCode == 201) {
      return Sensor.fromJson(jsonDecode(r.body) as Map<String, dynamic>);
    }
    throw MonitoreoException('No se pudo crear el sensor (${r.statusCode}).');
  }

  Future<void> actualizarSensor(
    int zonaId,
    int id, {
    String? tipo,
    String? etiqueta,
    String? descripcion,
    String? identificadorSenal,
    String? numeroSerie,
    String? estado,
  }) async {
    final cuerpo = <String, dynamic>{};
    if (tipo != null) cuerpo['tipo'] = tipo.trim();
    if (etiqueta != null) cuerpo['etiqueta'] = etiqueta.trim();
    if (descripcion != null) cuerpo['descripcion'] = descripcion.trim();
    if (identificadorSenal != null) {
      cuerpo['identificadorSenal'] = identificadorSenal.trim();
    }
    if (numeroSerie != null) cuerpo['numeroSerie'] = numeroSerie.trim();
    final valor = estado == null ? null : valorEstado(estado);
    if (valor != null) cuerpo['estado'] = valor;

    final uri = Uri.parse(
      '$kApiBaseUrl/sucursales/$sucursalId/zonas/$zonaId/sensores/$id',
    );
    late http.Response r;
    try {
      r = await _peticion(
        () => http.patch(uri, headers: _encabezados, body: jsonEncode(cuerpo)),
      );
    } catch (_) {
      _falloConexion();
    }
    if (r.statusCode != 200) {
      throw MonitoreoException(
        'No se pudo actualizar el sensor (${r.statusCode}).',
      );
    }
  }
}
