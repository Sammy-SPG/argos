import 'package:flutter/services.dart';
import 'package:frontend/screens/operador/decision_evento_screen.dart';
import 'package:frontend/screens/operador/video_fullscreen_screen.dart';
import 'package:frontend/screens/operador/operador_base_structure.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

//Camaras
const List<String> _camaras = [
  'Cámara 01 · Acceso principal',
  'Cámara 02 · Pasillo norte',
  'Cámara 03 · Estacionamiento',
];

class AtencionEventoScreen extends StatefulWidget {
  const AtencionEventoScreen({super.key, required this.controlador});

  final ControladorSesion controlador;

  @override
  State<AtencionEventoScreen> createState() => _AtencionEventoScreenState();
}

class _AtencionEventoScreenState extends State<AtencionEventoScreen> {
  // Índice de la cámara actualmente mostrada en el player.
  int _indiceCamara = 0;

  /// Avanza a la siguiente cámara
  void _cambiarCamara() {
    setState(() {
      _indiceCamara = (_indiceCamara + 1) % _camaras.length;
    });
  }

  /// Abre el video en pantalla completa.
  void _verSoloVideo(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            VideoFullscreenScreen(etiquetaCamara: _camaras[_indiceCamara]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => OperadorBaseStructure(
    controlador: widget.controlador,
    seccion: SeccionOperador.atencion,
    child: _AreaContenido(
      controlador: widget.controlador,
      indiceCamara: _indiceCamara,
      onCambiarCamara: _cambiarCamara,
      onVerSoloVideo: () => _verSoloVideo(context),
    ),
  );
}

class _AreaContenido extends StatelessWidget {
  const _AreaContenido({
    required this.controlador,
    required this.indiceCamara,
    required this.onCambiarCamara,
    required this.onVerSoloVideo,
  });

  final ControladorSesion controlador;
  final int indiceCamara;
  final VoidCallback onCambiarCamara;
  final VoidCallback onVerSoloVideo;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: margenContenidoOperador(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Encabezado
          const SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 4,
              children: [
                Text(
                  'Atención del evento',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF111827),
                  ),
                ),
                Text(
                  '31 de octubre de 2026 · 18:42 h',
                  style: TextStyle(fontSize: 13, color: kTextoSecundario),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Evento 1042 · Intrusión · Sucursal Centro · Zona 03 / Acceso principal',
            style: TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
          const SizedBox(height: 16),

          // Botón tomar atención
          _BotonTomarAtencion(
            onPressed: () async {
              await ArgosDialogo.mostrar(
                context,
                titulo: 'Operación completada',
                mensaje:
                    'Atención tomada con éxito\n\n'
                    'La atención del evento se te asignó correctamente.',
                tipo: TipoDialogoArgos.exito,
              );
              if (!context.mounted) return;
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      DecisionEventoScreen(controlador: controlador),
                ),
              );
            },
          ),
          const SizedBox(height: 16),

          // Banner
          const _BannerInfo(
            texto:
                'Evento disponible para atención\n'
                'Toma la atención para asumir el seguimiento. '
                'Si otra persona lo toma primero, se mostrará un aviso de asignación.',
          ),
          const SizedBox(height: 20),

          // Dos columnas
          LayoutBuilder(
            builder: (context, constraints) {
              final video = _ColumnaVideo(
                indiceCamara: indiceCamara,
                onCambiarCamara: onCambiarCamara,
                onVerSoloVideo: onVerSoloVideo,
              );
              final dosColumnas = constraints.maxWidth >= 640;
              if (dosColumnas) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 5, child: video),
                    const SizedBox(width: 20),
                    const Expanded(flex: 4, child: _ColumnaContexto()),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  video,
                  const SizedBox(height: 20),
                  const _ColumnaContexto(),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

// Columna video
class _ColumnaVideo extends StatelessWidget {
  const _ColumnaVideo({
    required this.indiceCamara,
    required this.onCambiarCamara,
    required this.onVerSoloVideo,
  });

  final int indiceCamara;
  final VoidCallback onCambiarCamara;
  final VoidCallback onVerSoloVideo;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Player
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xFF1F2937),
            borderRadius: BorderRadius.circular(8),
          ),
          constraints: const BoxConstraints(maxHeight: 260),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(
              children: [
                // TODO: widget de video real
                const Center(
                  child: Icon(
                    Icons.videocam_outlined,
                    color: Colors.white24,
                    size: 48,
                  ),
                ),

                // Badge cámara activa (cambia con _indiceCamara)
                Positioned(
                  top: 10,
                  left: 10,
                  right: 10,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.circle,
                                color: Colors.red,
                                size: 8,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  'En vivo · ${_camaras[indiceCamara].split(' · ').first}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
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
                        style: TextStyle(color: Colors.white70, fontSize: 11),
                      ),
                    ],
                  ),
                ),

                Positioned(
                  bottom: 10,
                  left: 10,
                  right: 10,
                  child: Align(
                    alignment: Alignment.bottomLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      // Muestra la etiqueta de la cámara activa
                      child: Text(
                        _camaras[indiceCamara],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),

        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            // Cambiar cámara: cicla entre las cámaras disponibles
            OutlinedButton(
              onPressed: onCambiarCamara,
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF374151),
                side: const BorderSide(color: Color(0xFFD1D5DB)),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              child: const Text(
                'Cambiar cámara',
                style: TextStyle(fontSize: 13),
              ),
            ),
            // Ver solo el video: abre VideoFullscreenScreen
            OutlinedButton(
              onPressed: onVerSoloVideo,
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF374151),
                side: const BorderSide(color: Color(0xFFD1D5DB)),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              child: const Text(
                'Ver solo el video',
                style: TextStyle(fontSize: 13),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ColumnaContexto extends StatelessWidget {
  const _ColumnaContexto();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _TarjetaBlanca(
          titulo: 'Contexto y contactos',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Sensor · 03 · Apertura de puerta',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF111827),
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Señal fuera de horario',
                style: TextStyle(fontSize: 13, color: kTextoSecundario),
              ),
              const SizedBox(height: 10),
              const Text(
                'María López · Gerente',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF111827),
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Contacto de seguridad',
                style: TextStyle(fontSize: 12, color: kTextoSecundario),
              ),
              const SizedBox(height: 12),
              _BotonContacto(
                texto: 'Copiar teléfono · Windows',
                onPressed: () => _mostrarMenuCopiar(context),
              ),
              const SizedBox(height: 8),
              _BotonContacto(
                texto: 'Llamar · Android',
                onPressed: () => _mostrarMenuLlamadas(context),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const _TarjetaBlanca(
          titulo: 'Actividad del evento',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _FilaActividad(hora: '18:42 h', texto: 'Evento registrado'),
              SizedBox(height: 6),
              _FilaActividad(hora: '', texto: 'Pendiente de asignación'),
            ],
          ),
        ),
      ],
    );
  }
}

const _contactos = [
  (
    icono: Icons.local_fire_department_outlined,
    nombre: 'Bomberos',
    numero: '068',
  ),
  (
    icono: Icons.local_police_outlined,
    nombre: 'Seguridad Pública',
    numero: '911',
  ),
  (
    icono: Icons.medical_services_outlined,
    nombre: 'Cruz Roja / Ambulancia',
    numero: '065',
  ),
  (
    icono: Icons.person_outline,
    nombre: 'Encargado / Gerente',
    numero: 'TODO: número real del API',
  ),
];

/// Muestra un diálogo con opciones de número de emergencia para copiar.
void _mostrarMenuCopiar(BuildContext context) {
  showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      scrollable: true,
      title: const Text(
        'Copiar número telefónico',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      contentPadding: const EdgeInsets.fromLTRB(0, 12, 0, 0),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: _contactos.map((c) {
          return ListTile(
            leading: Icon(c.icono, size: 20),
            title: Text(
              c.nombre,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
            subtitle: Text(
              c.numero,
              style: const TextStyle(fontSize: 12, color: kTextoSecundario),
            ),
            onTap: () {
              Navigator.of(dialogContext).pop();
              Clipboard.setData(ClipboardData(text: c.numero));
              ArgosDialogo.mostrar(
                context,
                titulo: 'Número copiado',
                mensaje: 'El número ${c.numero} fue copiado al portapapeles.',
                tipo: TipoDialogoArgos.exito,
              );
            },
          );
        }).toList(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('Cancelar'),
        ),
      ],
    ),
  );
}

//Menu de llamadas: Android
/// Muestra un diálogo con opciones de contacto de emergencia.
void _mostrarMenuLlamadas(BuildContext context) {
  showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      scrollable: true,
      title: const Text(
        'Seleccionar contacto',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      contentPadding: const EdgeInsets.fromLTRB(0, 12, 0, 0),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: _contactos.map((c) {
          return ListTile(
            leading: Icon(c.icono, size: 20),
            title: Text(
              c.nombre,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
            subtitle: Text(
              c.numero,
              style: const TextStyle(fontSize: 12, color: kTextoSecundario),
            ),
            onTap: () {
              Navigator.of(dialogContext).pop();
              // TODO: en Android real usaría url_launcher con tel:
              ArgosDialogo.mostrar(
                context,
                titulo: 'Llamada iniciada',
                mensaje:
                    'En dispositivos móviles se abrirá la app de teléfono '
                    'con el número seleccionado.',
                tipo: TipoDialogoArgos.info,
              );
            },
          );
        }).toList(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('Cancelar'),
        ),
      ],
    ),
  );
}

class _BannerInfo extends StatelessWidget {
  const _BannerInfo({required this.texto});
  final String texto;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFBFDBFE)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(Icons.info_outline, color: Color(0xFF2563EB), size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              texto,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF1D4ED8),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TarjetaBlanca extends StatelessWidget {
  const _TarjetaBlanca({required this.titulo, required this.child});
  final String titulo;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _BotonContacto extends StatelessWidget {
  const _BotonContacto({required this.texto, required this.onPressed});
  final String texto;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: kBotonColor,
          side: const BorderSide(color: Color(0xFFBFDBFE)),
          padding: const EdgeInsets.symmetric(vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
        child: Text(
          texto,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}

class _FilaActividad extends StatelessWidget {
  const _FilaActividad({required this.hora, required this.texto});
  final String hora;
  final String texto;
  @override
  Widget build(BuildContext context) {
    return Text(
      hora.isEmpty ? texto : '$hora · $texto',
      style: const TextStyle(fontSize: 13, color: Color(0xFF374151)),
    );
  }
}

class _BotonTomarAtencion extends StatelessWidget {
  const _BotonTomarAtencion({required this.onPressed});
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.person_add_outlined, size: 18),
      label: const Text(
        'Tomar atención',
        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: kBotonColor,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
    );
  }
}
