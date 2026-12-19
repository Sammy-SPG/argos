import 'package:frontend/config/ambiente.dart';
import 'package:frontend/services/operador/evento_service.dart';

class SensorEvento {
  const SensorEvento({
    required this.etiqueta,
    required this.tipo,
    required this.descripcion,
    required this.estado,
  });
  final String etiqueta;
  final String? tipo;
  final String descripcion;
  final String estado;

  factory SensorEvento.fromJson(Map<String, dynamic> json) => SensorEvento(
    etiqueta: json['etiqueta'] as String,
    tipo: json['tipo'] as String?,
    descripcion: json['descripcion'] as String,
    estado: json['estado'] as String,
  );
}

class CamaraEvento {
  const CamaraEvento({required this.id, required this.prioridad});
  final int id;
  final int prioridad;

  factory CamaraEvento.fromJson(Map<String, dynamic> json) =>
      CamaraEvento(id: json['id'] as int, prioridad: json['prioridad'] as int);
  String get etiqueta => 'Cámara ${prioridad.toString().padLeft(2, '0')}';
}

class ActividadEvento {
  const ActividadEvento({
    required this.accion,
    required this.fechaHora,
    this.observacion,
  });
  final String accion;
  final String fechaHora;
  final String? observacion;

  factory ActividadEvento.fromJson(Map<String, dynamic> json) =>
      ActividadEvento(
        accion: json['accion'] as String,
        fechaHora: json['fechaHora'] as String,
        observacion: json['observacion'] as String?,
      );

  String get etiqueta => switch (accion) {
    'registrado' => 'Evento registrado',
    'atencionIniciada' => 'Atención iniciada',
    'atencionLiberada' => 'Atención liberada',
    'atencionAbandonada' => 'Atención abandonada',
    'confirmado' => 'Evento confirmado',
    'resuelto' => 'Evento resuelto',
    'descartado' => 'Evento descartado',
    'escalado' => 'Evento escalado',
    _ => accion,
  };
}

class ContextoEvento {
  const ContextoEvento({
    required this.evento,
    this.numeroParticion,
    this.cuenta,
    this.codigo,
    this.formato,
    required this.sensores,
    required this.camaras,
    required this.historial,
  });
  final EventoResumen evento;
  final String? numeroParticion;
  final String? cuenta;
  final String? codigo;
  final String? formato;
  final List<SensorEvento> sensores;
  final List<CamaraEvento> camaras;
  final List<ActividadEvento> historial;

  factory ContextoEvento.fromJson(Map<String, dynamic> json) {
    final particion = json['particion'] as Map<String, dynamic>?;
    final senal = json['senal'] as Map<String, dynamic>?;
    return ContextoEvento(
      evento: EventoResumen.fromJson(json['evento'] as Map<String, dynamic>),
      numeroParticion: particion?['numero'] as String?,
      cuenta: particion?['codigoCuenta'] as String?,
      codigo: senal?['codigo'] as String?,
      formato: senal?['formato'] as String?,
      sensores: (json['sensores'] as List)
          .map((e) => SensorEvento.fromJson(e as Map<String, dynamic>))
          .toList(),
      camaras: (json['camaras'] as List)
          .map((e) => CamaraEvento.fromJson(e as Map<String, dynamic>))
          .toList(),
      historial: (json['historial'] as List)
          .map((e) => ActividadEvento.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class AtencionEventoService {
  AtencionEventoService({required String token})
    : _api = EventoService(token: token);
  final EventoService _api;

  Map<String, String> get encabezados => _api.encabezados;

  Future<ContextoEvento> obtenerContexto(int id) async =>
      ContextoEvento.fromJson(await _api.consultar('/eventos/$id/contexto'));

  Future<AccesoVideoEvento> obtenerVideo(int eventoId, int camaraId) async {
    final respuesta = await _api.consultar(
      '/eventos/$eventoId/camaras/$camaraId/video',
    );
    final webrtc = respuesta['webrtcUrl'] as String?;
    return AccesoVideoEvento(
      hls: _rutaVideo(respuesta['url'] as String),
      webrtc: webrtc == null ? null : _rutaVideo(webrtc),
    );
  }

  Uri _rutaVideo(String ruta) {
    final base = Uri.parse(kApiBaseUrl);
    final url = base.resolve(ruta);
    if (url.origin != base.origin) {
      throw const EventoApiException('Ruta de video no autorizada.');
    }
    return url;
  }

  void cerrar() => _api.cerrar();
}

class AccesoVideoEvento {
  const AccesoVideoEvento({required this.hls, this.webrtc});

  final Uri hls;
  final Uri? webrtc;
}
