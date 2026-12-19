import 'package:frontend/widgets/argos_layout.dart';
import 'package:frontend/screens/operador/reproductor_evento.dart';
import 'package:material_ui/material_ui.dart';

class VideoFullscreenScreen extends StatelessWidget {
  const VideoFullscreenScreen({
    super.key,
    required this.etiquetaCamara,
    this.url,
    this.urlWebrtc,
    this.encabezados = const {},
  });

  /// Etiqueta de la cámara activa, p. ej. "Cámara 01 - Acceso principal".
  final String etiquetaCamara;
  final Uri? url;
  final Uri? urlWebrtc;
  final Map<String, String> encabezados;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            if (url != null)
              Positioned.fill(
                child: ReproductorEvento(
                  url: url,
                  urlWebrtc: urlWebrtc,
                  encabezados: encabezados,
                  etiqueta: etiquetaCamara,
                ),
              )
            else
              const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.videocam_outlined,
                      color: Colors.white24,
                      size: 80,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Stream en vivo',
                      style: TextStyle(color: Colors.white38, fontSize: 16),
                    ),
                  ],
                ),
              ),

            if (url == null)
              Positioned(
                top: 16,
                left: 16,
                right: 16,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.circle,
                              color: Colors.red,
                              size: 9,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'En vivo · $etiquetaCamara',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      '18:42:16',
                      style: TextStyle(color: Colors.white54, fontSize: 13),
                    ),
                  ],
                ),
              ),

            //  Botón Regresar (esquina inferior izquierda)
            Positioned(
              bottom: 28,
              left: 20,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back, size: 18),
                label: const Text(
                  'Regresar',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kBotonColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
