import 'package:flutter/foundation.dart';
import 'package:frontend/services/operador/atencion_evento_service.dart';
import 'package:frontend/services/operador/evento_service.dart';

class ControladorAtencionEvento extends ChangeNotifier {
  ControladorAtencionEvento(this._servicio, this.eventoId);
  final AtencionEventoService _servicio;
  final int eventoId;
  ContextoEvento? contexto;
  String? error;
  String? errorVideo;
  AccesoVideoEvento? video;
  bool cargando = true;
  bool cargandoVideo = false;
  int revisionVideo = 0;
  int _indice = 0;
  bool _cerrado = false;

  Map<String, String> get encabezados => _servicio.encabezados;
  CamaraEvento? get camaraActiva =>
      contexto == null || contexto!.camaras.isEmpty
      ? null
      : contexto!.camaras[_indice];
  bool get puedeCambiarCamara =>
      (contexto?.camaras.length ?? 0) > 1 && !cargandoVideo;

  Future<void> cargar() async {
    if (_cerrado) return;
    cargando = true;
    error = null;
    notifyListeners();
    try {
      final datos = await _servicio.obtenerContexto(eventoId);
      if (_cerrado) return;
      contexto = datos;
      _indice = 0;
    } on EventoApiException catch (e) {
      error = e.mensaje;
    } catch (_) {
      error = 'No se pudo cargar el contexto del evento.';
    } finally {
      cargando = false;
      if (!_cerrado) notifyListeners();
    }
    if (!_cerrado && error == null) await cargarVideo();
  }

  Future<void> cargarVideo() async {
    final camara = camaraActiva;
    if (_cerrado || cargandoVideo || camara == null) return;
    cargandoVideo = true;
    revisionVideo++;
    video = null;
    errorVideo = null;
    notifyListeners();
    try {
      final acceso = await _servicio.obtenerVideo(eventoId, camara.id);
      if (!_cerrado) video = acceso;
    } on EventoApiException catch (e) {
      errorVideo = e.mensaje;
    } catch (_) {
      errorVideo = 'No se pudo abrir el video de la cámara.';
    } finally {
      cargandoVideo = false;
      if (!_cerrado) notifyListeners();
    }
  }

  Future<void> cambiarCamara() async {
    if (!puedeCambiarCamara) return;
    _indice = (_indice + 1) % contexto!.camaras.length;
    await cargarVideo();
  }

  @override
  void dispose() {
    _cerrado = true;
    _servicio.cerrar();
    super.dispose();
  }
}
