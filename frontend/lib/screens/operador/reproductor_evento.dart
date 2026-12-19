import 'dart:async';

import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:frontend/services/operador/conexion_webrtc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

class ReproductorEvento extends StatefulWidget {
  const ReproductorEvento({
    super.key,
    this.url,
    this.urlWebrtc,
    required this.encabezados,
    required this.etiqueta,
    this.cargando = false,
    this.mensaje,
    this.onReintentar,
  });

  final Uri? url;
  final Uri? urlWebrtc;
  final Map<String, String> encabezados;
  final String etiqueta;
  final bool cargando;
  final String? mensaje;
  final VoidCallback? onReintentar;

  @override
  State<ReproductorEvento> createState() => _ReproductorEventoState();
}

class _ReproductorEventoState extends State<ReproductorEvento> {
  ConexionWebrtc? _webrtc;
  bool _webrtcEnVivo = false;
  Player? _player;
  VideoController? _video;
  StreamSubscription<Duration>? _suscripcionPosicion;
  Timer? _reloj;
  DateTime? _ultimoAvance;
  Duration _ultimaPosicion = Duration.zero;
  bool _cargando = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.url != null) {
      _reloj = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted && (_webrtcEnVivo || _ultimoAvance != null)) {
          setState(() {});
        }
      });
      final urlWebrtc = widget.urlWebrtc;
      if (urlWebrtc != null &&
          const bool.fromEnvironment('VIDEO_WEBRTC', defaultValue: true)) {
        _cargando = true;
        late final ConexionWebrtc conexion;
        conexion = ConexionWebrtc(
          url: urlWebrtc,
          encabezados: widget.encabezados,
          onFallo: () => _usarHls(conexion),
        );
        _webrtc = conexion;
        unawaited(_abrirWebrtc(conexion));
      } else {
        unawaited(_abrirHls());
      }
    }
  }

  Future<void> _abrirWebrtc(ConexionWebrtc conexion) async {
    try {
      await conexion.abrir().timeout(const Duration(seconds: 30));
      if (mounted && _webrtc == conexion) {
        setState(() {
          _webrtcEnVivo = true;
          _cargando = false;
        });
      }
    } catch (error) {
      if (mounted && _webrtc == conexion) {
        debugPrint(
          'WebRTC: no se pudo iniciar el video (${error.runtimeType}).',
        );
      }
      _usarHls(conexion);
    }
  }

  void _usarHls(ConexionWebrtc conexion) {
    if (!mounted || _webrtc != conexion) return;
    setState(() {
      _webrtc = null;
      _webrtcEnVivo = false;
      _cargando = true;
    });
    unawaited(conexion.cerrar());
    unawaited(_abrirHls());
  }

  Future<void> _abrirHls() async {
    try {
      MediaKit.ensureInitialized();
      final player = Player(
        configuration: const PlayerConfiguration(bufferSize: 4 * 1024 * 1024),
      );
      _player = player;
      final video = VideoController(player);
      _video = video;
      _cargando = true;
      _suscripcionPosicion = player.stream.position.listen((posicion) {
        if (_ultimoAvance != null &&
            posicion > Duration.zero &&
            posicion != _ultimaPosicion) {
          _ultimoAvance = DateTime.now();
        }
        _ultimaPosicion = posicion;
      });

      final plataforma = player.platform;
      if (plataforma is NativePlayer) {
        await plataforma.setProperty('cache-secs', '2');
        await plataforma.setProperty('cache-on-disk', 'no');
        // Iniciar en el segmento HLS más reciente, conservando las demás
        // opciones de libavformat configuradas por media_kit.
        await plataforma.command([
          'change-list',
          'demuxer-lavf-o',
          'append',
          'live_start_index=-1',
        ]);
      }
      if (!mounted) return;

      await Future.wait([
        player.open(
          Media(widget.url.toString(), httpHeaders: widget.encabezados),
        ),
        video.waitUntilFirstFrameRendered.then((_) {
          if (mounted) {
            setState(() {
              _ultimoAvance = DateTime.now();
              _cargando = false;
              _error = null;
            });
          }
        }),
      ], eagerError: true).timeout(const Duration(seconds: 30));
    } catch (_) {
      if (mounted && _ultimoAvance == null) {
        setState(() {
          _cargando = false;
          _error = 'La cámara no está disponible.';
        });
      }
    }
  }

  @override
  void dispose() {
    _reloj?.cancel();
    unawaited(_webrtc?.cerrar());
    unawaited(_suscripcionPosicion?.cancel());
    final player = _player;
    if (player != null) unawaited(player.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hora = DateTime.now();
    final ultimoAvance = _ultimoAvance;
    final sinAvance = ultimoAvance == null
        ? Duration.zero
        : hora.difference(ultimoAvance);
    final esperando = sinAvance >= const Duration(seconds: 4);
    final interrumpido = sinAvance >= const Duration(seconds: 12);
    final error =
        _error ??
        widget.mensaje ??
        (interrumpido ? 'Se interrumpió la transmisión de la cámara.' : null);
    final enVivo =
        (_webrtcEnVivo || (ultimoAvance != null && !esperando)) &&
        error == null;
    final cargando =
        widget.cargando || _cargando || (esperando && error == null);
    final video = _video;
    final webrtc = _webrtc;
    final protocolo = widget.url == null
        ? ''
        : (webrtc != null ? ' · WebRTC' : ' · HLS');
    final horaLocal = [
      hora.hour,
      hora.minute,
      hora.second,
    ].map((valor) => valor.toString().padLeft(2, '0')).join(':');
    return Stack(
      fit: StackFit.expand,
      children: [
        if (webrtc != null)
          RTCVideoView(
            webrtc.renderer,
            objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitContain,
          )
        else if (video != null)
          Video(
            controller: video,
            controls: NoVideoControls,
            fit: BoxFit.contain,
          )
        else
          const Center(
            child: Icon(
              Icons.videocam_outlined,
              color: Colors.white24,
              size: 48,
            ),
          ),
        if (cargando || error != null)
          Center(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (cargando && error == null)
                    const CircularProgressIndicator(color: Colors.white),
                  if (error != null)
                    Text(
                      error,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white),
                    ),
                  if (error != null && widget.onReintentar != null)
                    TextButton(
                      onPressed: widget.onReintentar,
                      child: const Text(
                        'Reintentar',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                ],
              ),
            ),
          ),
        if (widget.etiqueta.isNotEmpty) ...[
          Positioned(
            top: 10,
            left: 10,
            right: 10,
            child: Align(
              alignment: Alignment.topLeft,
              child: _EtiquetaVideo(
                texto:
                    '${enVivo ? 'En vivo' : 'Video'} · ${widget.etiqueta.split(' · ').first}$protocolo',
                color: enVivo ? Colors.red : Colors.white54,
              ),
            ),
          ),
          if (enVivo)
            Positioned(
              top: 10,
              right: 10,
              child: Text(
                horaLocal,
                style: const TextStyle(color: Colors.white70, fontSize: 11),
              ),
            ),
          Positioned(
            bottom: 10,
            left: 10,
            right: 10,
            child: Align(
              alignment: Alignment.bottomLeft,
              child: _EtiquetaVideo(texto: widget.etiqueta),
            ),
          ),
        ],
      ],
    );
  }
}

class _EtiquetaVideo extends StatelessWidget {
  const _EtiquetaVideo({required this.texto, this.color});
  final String texto;
  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: Colors.black54,
      borderRadius: BorderRadius.circular(4),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (color != null) ...[
          Icon(Icons.circle, color: color, size: 8),
          const SizedBox(width: 4),
        ],
        Flexible(
          child: Text(
            texto,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white, fontSize: 11),
          ),
        ),
      ],
    ),
  );
}
