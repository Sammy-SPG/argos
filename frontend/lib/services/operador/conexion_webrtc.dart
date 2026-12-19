import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:http/http.dart' as http;

class ConexionWebrtc {
  ConexionWebrtc({
    required this.url,
    required this.encabezados,
    required this.onFallo,
  });

  final Uri url;
  final Map<String, String> encabezados;
  final void Function() onFallo;
  final RTCVideoRenderer renderer = RTCVideoRenderer();
  RTCPeerConnection? _peer;
  Uri? _sesion;
  Timer? _renovacion;
  Timer? _monitor;
  Timer? _desconexion;
  bool _cerrada = false;
  bool _rendererInicializado = false;
  bool _consultando = false;
  num? _fotogramas;
  DateTime? _ultimoFotograma;

  Future<void> abrir() async {
    await renderer.initialize();
    if (_cerrada) {
      await renderer.dispose();
      return;
    }
    _rendererInicializado = true;
    final primerFrame = Completer<void>();
    renderer.onFirstFrameRendered = () {
      if (!primerFrame.isCompleted) primerFrame.complete();
    };

    final peer = await createPeerConnection({
      'sdpSemantics': 'unified-plan',
      'iceServers': [],
    });
    if (_cerrada) {
      await _cerrarPeer(peer);
      return;
    }
    _peer = peer;
    peer.onTrack = (evento) {
      if (!_cerrada &&
          evento.track.kind == 'video' &&
          evento.streams.isNotEmpty) {
        renderer.srcObject = evento.streams.first;
      }
    };
    peer.onConnectionState = _estadoConexion;

    final iceCompleto = Completer<void>();
    peer.onIceGatheringState = (estado) {
      if (estado == RTCIceGatheringState.RTCIceGatheringStateComplete &&
          !iceCompleto.isCompleted) {
        iceCompleto.complete();
      }
    };
    await peer.addTransceiver(
      kind: RTCRtpMediaType.RTCRtpMediaTypeVideo,
      init: RTCRtpTransceiverInit(direction: TransceiverDirection.RecvOnly),
    );
    await peer.setLocalDescription(await peer.createOffer());
    if (peer.iceGatheringState !=
        RTCIceGatheringState.RTCIceGatheringStateComplete) {
      await iceCompleto.future.timeout(const Duration(seconds: 5));
    }
    final oferta = await peer.getLocalDescription();
    if (_cerrada) return;
    final respuesta = await http
        .post(url, headers: encabezados, body: jsonEncode({'sdp': oferta?.sdp}))
        .timeout(const Duration(seconds: 25));
    if (respuesta.statusCode != 201) {
      debugPrint('WebRTC: señalización HTTP ${respuesta.statusCode}.');
      throw StateError('No se pudo negociar WebRTC.');
    }

    final datos = jsonDecode(utf8.decode(respuesta.bodyBytes)) as Map;
    final id = datos['sesionId'];
    if (id is! String || !RegExp(r'^[0-9a-fA-F-]{36}$').hasMatch(id)) {
      throw StateError('Sesión WebRTC no válida.');
    }
    final sesion = url.replace(path: '${url.path}/$id');
    if (_cerrada) {
      await _eliminarSesion(sesion);
      return;
    }
    _sesion = sesion;
    _renovacion = Timer.periodic(
      const Duration(seconds: 15),
      (_) => unawaited(_renovar(sesion)),
    );
    await peer.setRemoteDescription(
      RTCSessionDescription(datos['sdp'] as String, 'answer'),
    );
    await primerFrame.future.timeout(const Duration(seconds: 12));
    if (_cerrada) return;
    _ultimoFotograma = DateTime.now();
    _monitor = Timer.periodic(
      const Duration(seconds: 3),
      (_) => unawaited(_vigilarFotogramas(peer)),
    );
  }

  void _estadoConexion(RTCPeerConnectionState estado) {
    if (_cerrada) return;
    _desconexion?.cancel();
    if (estado == RTCPeerConnectionState.RTCPeerConnectionStateFailed ||
        estado == RTCPeerConnectionState.RTCPeerConnectionStateClosed) {
      _fallar('Conexión interrumpida.');
    } else if (estado ==
        RTCPeerConnectionState.RTCPeerConnectionStateDisconnected) {
      _desconexion = Timer(
        const Duration(seconds: 6),
        () => _fallar('Se perdió la conexión ICE.'),
      );
    }
  }

  Future<void> _renovar(Uri sesion) async {
    try {
      final respuesta = await http
          .patch(sesion, headers: encabezados)
          .timeout(const Duration(seconds: 5));
      if (respuesta.statusCode != 204) {
        _fallar('Renovación HTTP ${respuesta.statusCode}.');
      }
    } catch (_) {
      _fallar('No se pudo renovar la sesión de video.');
    }
  }

  Future<void> _vigilarFotogramas(RTCPeerConnection peer) async {
    if (_cerrada || _consultando) return;
    _consultando = true;
    try {
      final estadisticas = await peer.getStats().timeout(
        const Duration(seconds: 2),
      );
      if (_cerrada) return;
      final valores = estadisticas
          .where((dato) => dato.type == 'inbound-rtp')
          .map((dato) => num.tryParse('${dato.values['framesDecoded']}'))
          .whereType<num>();
      if (valores.isEmpty) return;
      final fotogramas = valores.reduce((a, b) => a + b);
      if (fotogramas == 0 && _fotogramas == null) return;
      if (_fotogramas == null || _fotogramas != fotogramas) {
        _fotogramas = fotogramas;
        _ultimoFotograma = DateTime.now();
      } else if (DateTime.now().difference(_ultimoFotograma!) >=
          const Duration(seconds: 9)) {
        _fallar('La decodificación dejó de avanzar.');
      }
    } catch (_) {
      // La conexión también se supervisa mediante su estado ICE.
    } finally {
      _consultando = false;
    }
  }

  void _fallar(String motivo) {
    if (_cerrada) return;
    debugPrint('WebRTC: $motivo');
    onFallo();
  }

  Future<void> cerrar() async {
    if (_cerrada) return;
    _cerrada = true;
    _renovacion?.cancel();
    _monitor?.cancel();
    _desconexion?.cancel();
    final sesion = _sesion;
    if (sesion != null) unawaited(_eliminarSesion(sesion));
    final peer = _peer;
    if (peer != null) await _cerrarPeer(peer);
    if (_rendererInicializado) {
      await renderer.dispose().catchError((_) {});
    }
  }

  Future<void> _eliminarSesion(Uri sesion) async {
    try {
      await http
          .delete(sesion, headers: encabezados)
          .timeout(const Duration(seconds: 5));
    } catch (_) {}
  }

  Future<void> _cerrarPeer(RTCPeerConnection peer) async {
    peer.onTrack = null;
    peer.onConnectionState = null;
    await peer.close().catchError((_) {});
    await peer.dispose().catchError((_) {});
  }
}
