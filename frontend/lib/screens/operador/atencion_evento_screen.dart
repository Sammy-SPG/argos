import 'package:flutter/services.dart';
import 'package:frontend/screens/operador/decision_evento_screen.dart';
import 'package:frontend/screens/operador/video_fullscreen_screen.dart';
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
        builder: (_) => VideoFullscreenScreen(
          etiquetaCamara: _camaras[_indiceCamara],
        ),
      ),
    );
  }

  /// Cierra sesión: limpia toda la pila de navegación y vuelve al Login.
  Future<void> _cerrarSesion(BuildContext context) async {
    await widget.controlador.cerrarSesion();
    if (!context.mounted) return;
    // Elimina todas las rutas y deja que _RaizNavegacion muestre el Login.
    Navigator.of(context).popUntil((ruta) => ruta.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final nombre        = widget.controlador.sesion?.nombre        ?? '';
    final apellido      = widget.controlador.sesion?.apellido      ?? '';
    final numeroControl = widget.controlador.sesion?.numeroControl ?? '';

    return Scaffold(
      backgroundColor: kFondoColor,
      body: Column(
        children: [
          // Cerrar sesión limpia la pila
          ArgosNavbar(
            nombreUsuario:  '$nombre $apellido · $numeroControl',
            onCerrarSesion: () => _cerrarSesion(context),
          ),
          const ArgosSubNavbar(texto: 'Operador · Sucursal Centro'),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _Sidebar(),
                Expanded(
                  child: _AreaContenido(
                    controlador:    widget.controlador,
                    indiceCamara:   _indiceCamara,
                    onCambiarCamara: _cambiarCamara,
                    onVerSoloVideo: () => _verSoloVideo(context),
                  ),
                ),
              ],
            ),
          ),
          const ArgosFooter(),
        ],
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar();

  @override
  Widget build(BuildContext context) {
    return Container(
      width:       160,
      color:       kSidebarColor,
      constraints: const BoxConstraints(minHeight: double.infinity),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 20, 16, 12),
            child: Text(
              'SUCURSAL CENTRO',
              style: TextStyle(
                color: Colors.white38, fontSize: 10,
                fontWeight: FontWeight.w600, letterSpacing: 1.2,
              ),
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(20),
              border: const Border(left: BorderSide(color: kBotonColor, width: 3)),
            ),
            child: const Row(
              children: [
                Icon(Icons.person_outline, color: Colors.white, size: 16),
                SizedBox(width: 10),
                Flexible(
                  child: Text('Atención del evento',
                      style: TextStyle(color: Colors.white, fontSize: 13,
                          fontWeight: FontWeight.w500)),
                ),
              ],
            ),
          ),
          const Spacer(),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [Icon(Icons.wifi, color: Colors.white38, size: 14)]),
                SizedBox(height: 4),
                Text('Monitoreo conectado',
                    style: TextStyle(color: Colors.white54, fontSize: 11)),
                SizedBox(height: 2),
                Text('31 oct 2026 · 18:42 h',
                    style: TextStyle(color: Colors.white38, fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AreaContenido extends StatelessWidget {
  const _AreaContenido({
    required this.controlador,
    required this.indiceCamara,
    required this.onCambiarCamara,
    required this.onVerSoloVideo,
  });

  final ControladorSesion controlador;
  final int               indiceCamara;
  final VoidCallback      onCambiarCamara;
  final VoidCallback      onVerSoloVideo;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Encabezado
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text('Atención del evento',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold,
                      color: Color(0xFF111827))),
              Text('31 de octubre de 2026 · 18:42 h',
                  style: TextStyle(fontSize: 13, color: kTextoSecundario)),
            ],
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
                titulo:  'Operación completada',
                mensaje: 'Atención tomada con éxito\n\n'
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
            texto: 'Evento disponible para atención\n'
                'Toma la atención para asumir el seguimiento. '
                'Si otra persona lo toma primero, se mostrará un aviso de asignación.',
          ),
          const SizedBox(height: 20),

          // Dos columnas
          LayoutBuilder(builder: (context, constraints) {
            final dosColumnas = constraints.maxWidth >= 640;
            if (dosColumnas) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 5,
                    child: _ColumnaVideo(
                      indiceCamara:    indiceCamara,
                      onCambiarCamara: onCambiarCamara,
                      onVerSoloVideo:  onVerSoloVideo,
                    ),
                  ),
                  const SizedBox(width: 20),
                  const Expanded(flex: 4, child: _ColumnaContexto()),
                ],
              );
            }
            return Column(children: [
              _ColumnaVideo(
                indiceCamara:    indiceCamara,
                onCambiarCamara: onCambiarCamara,
                onVerSoloVideo:  onVerSoloVideo,
              ),
              const SizedBox(height: 20),
              const _ColumnaContexto(),
            ]);
          }),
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

  final int          indiceCamara;
  final VoidCallback onCambiarCamara;
  final VoidCallback onVerSoloVideo;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Player
        Container(
          width: double.infinity, height: 220,
          decoration: BoxDecoration(
            color: const Color(0xFF1F2937),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Stack(
            children: [
              // TODO: widget de video real
              const Center(child: Icon(Icons.videocam_outlined,
                  color: Colors.white24, size: 48)),

              // Badge cámara activa (cambia con _indiceCamara)
              Positioned(
                top: 10, left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.circle, color: Colors.red, size: 8),
                    const SizedBox(width: 4),
                    Text('En vivo · ${_camaras[indiceCamara].split(' · ').first}',
                        style: const TextStyle(color: Colors.white, fontSize: 11)),
                  ]),
                ),
              ),

              const Positioned(
                top: 10, right: 10,
                child: Text('18:42:16',
                    style: TextStyle(color: Colors.white70, fontSize: 11)),
              ),

              Positioned(
                bottom: 10, left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  // Muestra la etiqueta de la cámara activa
                  child: Text(_camaras[indiceCamara],
                      style: const TextStyle(color: Colors.white, fontSize: 11)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        Row(
          children: [
            // Cambiar cámara: cicla entre las cámaras disponibles
            OutlinedButton(
              onPressed: onCambiarCamara,
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF374151),
                side: const BorderSide(color: Color(0xFFD1D5DB)),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
              ),
              child: const Text('Cambiar cámara', style: TextStyle(fontSize: 13)),
            ),
            const SizedBox(width: 10),
            // Ver solo el video: abre VideoFullscreenScreen
            OutlinedButton(
              onPressed: onVerSoloVideo,
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF374151),
                side: const BorderSide(color: Color(0xFFD1D5DB)),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
              ),
              child: const Text('Ver solo el video', style: TextStyle(fontSize: 13)),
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
              const Text('Sensor · 03 · Apertura de puerta',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600,
                      color: Color(0xFF111827))),
              const SizedBox(height: 4),
              const Text('Señal fuera de horario',
                  style: TextStyle(fontSize: 13, color: kTextoSecundario)),
              const SizedBox(height: 10),
              const Text('María López · Gerente',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500,
                      color: Color(0xFF111827))),
              const SizedBox(height: 2),
              const Text('Contacto de seguridad',
                  style: TextStyle(fontSize: 12, color: kTextoSecundario)),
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

//Copiar telefono
/// Muestra un diálogo con opciones de número de emergencia para copiar.
void _mostrarMenuCopiar(BuildContext context) {
  const contactos = [
    (icono: '🚒', nombre: 'Bomberos',               numero: '068'),
    (icono: '🚔', nombre: 'Seguridad Pública',       numero: '911'),
    (icono: '🚑', nombre: 'Cruz Roja / Ambulancia',  numero: '065'),
    (icono: '👤', nombre: 'Encargado / Gerente',     numero: 'TODO: número real del API'),
  ];

  showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text(
        'Copiar número telefónico',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      contentPadding: const EdgeInsets.fromLTRB(0, 12, 0, 0),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: contactos.map((c) {
          return ListTile(
            leading: Text(c.icono, style: const TextStyle(fontSize: 20)),
            title: Text(c.nombre,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
            subtitle: Text(c.numero,
                style: const TextStyle(fontSize: 12, color: kTextoSecundario)),
            onTap: () {
              Navigator.of(dialogContext).pop();
              Clipboard.setData(ClipboardData(text: c.numero));
              ArgosDialogo.mostrar(
                context,
                titulo:  'Número copiado',
                mensaje: 'El número ${c.numero} fue copiado al portapapeles.',
                tipo:    TipoDialogoArgos.exito,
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
  const contactos = [
    (icono: '🚒', nombre: 'Bomberos',               numero: '068'),
    (icono: '🚔', nombre: 'Seguridad Pública',       numero: '911'),
    (icono: '🚑', nombre: 'Cruz Roja / Ambulancia',  numero: '065'),
    (icono: '👤', nombre: 'Encargado / Gerente',     numero: 'TODO: número real del API'),
  ];

  showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text(
        'Seleccionar contacto',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      contentPadding: const EdgeInsets.fromLTRB(0, 12, 0, 0),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: contactos.map((c) {
          return ListTile(
            leading: Text(c.icono, style: const TextStyle(fontSize: 20)),
            title: Text(c.nombre,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
            subtitle: Text(c.numero,
                style: const TextStyle(fontSize: 12, color: kTextoSecundario)),
            onTap: () {
              Navigator.of(dialogContext).pop();
              // TODO: en Android real usaría url_launcher con tel:
              ArgosDialogo.mostrar(
                context,
                titulo:  'Llamada iniciada',
                mensaje: 'En dispositivos móviles se abrirá la app de teléfono '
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
          const Padding(padding: EdgeInsets.only(top: 1),
              child: Icon(Icons.info_outline, color: Color(0xFF2563EB), size: 16)),
          const SizedBox(width: 10),
          Expanded(child: Text(texto,
              style: const TextStyle(fontSize: 13, color: Color(0xFF1D4ED8), height: 1.5))),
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
          Text(titulo, style: const TextStyle(fontSize: 15,
              fontWeight: FontWeight.bold, color: Color(0xFF111827))),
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
        child: Text(texto,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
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
    return Text(hora.isEmpty ? texto : '$hora · $texto',
        style: const TextStyle(fontSize: 13, color: Color(0xFF374151)));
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
      label: const Text('Tomar atención',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
      style: ElevatedButton.styleFrom(
        backgroundColor: kBotonColor, foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
    );
  }
}
