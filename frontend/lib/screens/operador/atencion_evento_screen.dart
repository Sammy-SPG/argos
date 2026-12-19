import 'dart:async';

import 'package:frontend/screens/administrador/admin_base_structure.dart';
import 'package:frontend/screens/gerente/gerente_base_structure.dart';
import 'package:frontend/screens/operador/operador_base_structure.dart';
import 'package:frontend/screens/operador/reproductor_evento.dart';
import 'package:frontend/screens/operador/video_fullscreen_screen.dart';
import 'package:frontend/services/operador/atencion_evento_service.dart';
import 'package:frontend/services/operador/evento_service.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/state/operador/controlador_atencion_evento.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

class AtencionEventoScreen extends StatefulWidget {
  const AtencionEventoScreen({
    super.key,
    required this.controlador,
    this.eventoId,
    this.eventoInicial,
  });

  final ControladorSesion controlador;
  final int? eventoId;
  final EventoResumen? eventoInicial;

  static Future<void> abrir(
    BuildContext context,
    ControladorSesion controlador,
    EventoResumen evento,
  ) => Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => AtencionEventoScreen(
        controlador: controlador,
        eventoId: evento.id,
        eventoInicial: evento,
      ),
    ),
  );

  @override
  State<AtencionEventoScreen> createState() => _AtencionEventoScreenState();
}

class _AtencionEventoScreenState extends State<AtencionEventoScreen> {
  ControladorAtencionEvento? _consulta;
  bool _pantallaCompleta = false;

  @override
  void initState() {
    super.initState();
    final id = widget.eventoId;
    final token = widget.controlador.token;
    if (id != null && token != null) {
      _consulta = ControladorAtencionEvento(
        AtencionEventoService(token: token),
        id,
      );
      unawaited(_consulta!.cargar());
    }
  }

  @override
  void dispose() {
    _consulta?.dispose();
    super.dispose();
  }

  Future<void> _verSoloVideo(
    ControladorAtencionEvento consulta,
    String etiqueta,
  ) async {
    final video = consulta.video;
    if (video == null) return;
    setState(() => _pantallaCompleta = true);
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VideoFullscreenScreen(
          etiquetaCamara: etiqueta,
          url: video.hls,
          urlWebrtc: video.webrtc,
          encabezados: consulta.encabezados,
        ),
      ),
    );
    if (mounted) setState(() => _pantallaCompleta = false);
  }

  @override
  Widget build(BuildContext context) {
    final consulta = _consulta;
    if (consulta == null) {
      return _estructura(
        const Center(child: Text('Selecciona un evento del listado.')),
        widget.eventoInicial,
      );
    }
    return ListenableBuilder(
      listenable: consulta,
      builder: (context, _) {
        final datos = consulta.contexto;
        return _estructura(
          consulta.cargando
              ? const Center(child: CircularProgressIndicator())
              : consulta.error != null || datos == null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(consulta.error ?? 'Evento no disponible.'),
                      TextButton(
                        onPressed: consulta.cargar,
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                )
              : _AreaContenido(
                  consulta: consulta,
                  datos: datos,
                  margen: widget.controlador.sesion?.rol == 'operador'
                      ? margenContenidoOperador(context)
                      : esPantallaMovil(context)
                      ? const EdgeInsets.fromLTRB(16, 20, 16, 24)
                      : const EdgeInsets.fromLTRB(32, 28, 32, 24),
                  pantallaCompleta: _pantallaCompleta,
                  onVerSoloVideo: _verSoloVideo,
                ),
          datos?.evento ?? widget.eventoInicial,
        );
      },
    );
  }

  Widget _estructura(Widget child, EventoResumen? evento) {
    switch (widget.controlador.sesion?.rol) {
      case 'administrador':
        return AdminBaseStructure(
          controlador: widget.controlador,
          tipo: AdminSidebarTipo.sucursal,
          itemActivoSucursal: 2,
          nombreSucursal: evento?.sucursal ?? 'Sucursal',
          sucursalId: evento?.sucursalId ?? 0,
          child: child,
        );
      case 'gerente':
        return GerenteBaseStructure(
          controlador: widget.controlador,
          itemActivo: 6,
          child: child,
        );
      default:
        return OperadorBaseStructure(
          controlador: widget.controlador,
          seccion: SeccionOperador.atencion,
          nombreSucursal: evento?.sucursal,
          child: child,
        );
    }
  }
}

class _AreaContenido extends StatelessWidget {
  const _AreaContenido({
    required this.consulta,
    required this.datos,
    required this.margen,
    required this.pantallaCompleta,
    required this.onVerSoloVideo,
  });
  final ControladorAtencionEvento consulta;
  final ContextoEvento datos;
  final EdgeInsets margen;
  final bool pantallaCompleta;
  final void Function(ControladorAtencionEvento, String) onVerSoloVideo;

  @override
  Widget build(BuildContext context) {
    final evento = datos.evento;
    final camara = consulta.camaraActiva;
    final etiqueta = camara == null
        ? ''
        : '${camara.etiqueta} · ${evento.zona}';
    return SingleChildScrollView(
      padding: margen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 4,
              children: [
                const Text(
                  'Atención del evento',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF111827),
                  ),
                ),
                Text(
                  evento.fechaHora,
                  style: const TextStyle(fontSize: 13, color: kTextoSecundario),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Evento ${evento.id} · ${evento.anomaliaEtiqueta} · ${evento.sucursal} · Zona ${evento.numeroZona} / ${evento.zona}',
            style: const TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
          const SizedBox(height: 16),
          const _BotonTomarAtencion(onPressed: null),
          const SizedBox(height: 16),
          _BannerInfo(
            texto: evento.encargadoId == null
                ? 'Evento ${evento.estadoEtiqueta.toLowerCase()} · Sin encargado\nPuedes consultar el contexto y el video en vivo.'
                : '${evento.estadoEtiqueta} · Con encargado\nPuedes consultar el contexto y el video en vivo.',
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final video = _ColumnaVideo(
                consulta: consulta,
                etiqueta: etiqueta,
                pantallaCompleta: pantallaCompleta,
                onVerSoloVideo: () => onVerSoloVideo(consulta, etiqueta),
              );
              final contexto = _ColumnaContexto(datos: datos);
              if (constraints.maxWidth >= 640) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 5, child: video),
                    const SizedBox(width: 20),
                    Expanded(flex: 4, child: contexto),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [video, const SizedBox(height: 20), contexto],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ColumnaVideo extends StatelessWidget {
  const _ColumnaVideo({
    required this.consulta,
    required this.etiqueta,
    required this.pantallaCompleta,
    required this.onVerSoloVideo,
  });
  final ControladorAtencionEvento consulta;
  final String etiqueta;
  final bool pantallaCompleta;
  final VoidCallback onVerSoloVideo;

  @override
  Widget build(BuildContext context) {
    final video = pantallaCompleta ? null : consulta.video;
    final sinCamara = consulta.camaraActiva == null;
    final accion = OutlinedButton.styleFrom(
      foregroundColor: const Color(0xFF374151),
      side: const BorderSide(color: Color(0xFFD1D5DB)),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xFF1F2937),
            borderRadius: BorderRadius.circular(8),
          ),
          constraints: const BoxConstraints(maxHeight: 260),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: ReproductorEvento(
                key: ValueKey((video, consulta.revisionVideo)),
                url: video?.hls,
                urlWebrtc: video?.webrtc,
                encabezados: consulta.encabezados,
                etiqueta: etiqueta,
                cargando: consulta.cargandoVideo,
                mensaje: sinCamara
                    ? 'No hay cámaras disponibles para esta zona.'
                    : consulta.errorVideo,
                onReintentar: sinCamara ? null : consulta.cargarVideo,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            OutlinedButton(
              onPressed: consulta.puedeCambiarCamara
                  ? consulta.cambiarCamara
                  : null,
              style: accion,
              child: const Text(
                'Cambiar cámara',
                style: TextStyle(fontSize: 13),
              ),
            ),
            OutlinedButton(
              onPressed: consulta.video != null ? onVerSoloVideo : null,
              style: accion,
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
  const _ColumnaContexto({required this.datos});
  final ContextoEvento datos;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _TarjetaBlanca(
        titulo: 'Contexto y contactos',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Zona ${datos.evento.numeroZona} · ${datos.evento.zona}',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            if (datos.numeroParticion != null)
              Text(
                'Partición ${datos.numeroParticion} · Cuenta ${datos.cuenta ?? '-'}',
                style: const TextStyle(fontSize: 13, color: kTextoSecundario),
              ),
            if (datos.codigo != null)
              Text(
                'Señal ${datos.formato ?? ''} · Código ${datos.codigo}',
                style: const TextStyle(fontSize: 13, color: kTextoSecundario),
              ),
            const SizedBox(height: 10),
            if (datos.sensores.isEmpty)
              const Text(
                'Sin sensores asociados.',
                style: TextStyle(fontSize: 13, color: kTextoSecundario),
              ),
            for (final sensor in datos.sensores) ...[
              Text(
                sensor.etiqueta,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${sensor.tipo ?? 'Sensor'} · ${sensor.estado}',
                style: const TextStyle(fontSize: 13, color: kTextoSecundario),
              ),
              if (sensor.descripcion.isNotEmpty)
                Text(
                  sensor.descripcion,
                  style: const TextStyle(fontSize: 12, color: kTextoSecundario),
                ),
              const SizedBox(height: 6),
            ],
            const SizedBox(height: 12),
            const Text(
              'Contactos pendientes de integrar',
              style: TextStyle(fontSize: 13, color: kTextoSecundario),
            ),
            const SizedBox(height: 12),
            const _BotonContacto(
              texto: 'Copiar teléfono · Windows',
              onPressed: null,
            ),
            const SizedBox(height: 8),
            const _BotonContacto(texto: 'Llamar · Android', onPressed: null),
          ],
        ),
      ),
      const SizedBox(height: 16),
      _TarjetaBlanca(
        titulo: 'Actividad del evento',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (datos.historial.isEmpty)
              const Text(
                'Sin actividad registrada.',
                style: TextStyle(fontSize: 13, color: kTextoSecundario),
              ),
            for (final registro in datos.historial) ...[
              _FilaActividad(
                hora: registro.fechaHora,
                texto: registro.etiqueta,
              ),
              if (registro.observacion != null)
                Text(
                  registro.observacion!,
                  style: const TextStyle(fontSize: 12, color: kTextoSecundario),
                ),
              const SizedBox(height: 6),
            ],
          ],
        ),
      ),
    ],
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
  final VoidCallback? onPressed;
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
  final VoidCallback? onPressed;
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
