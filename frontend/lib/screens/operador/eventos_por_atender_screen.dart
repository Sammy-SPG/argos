import 'package:frontend/screens/operador/consulta_eventos.dart';
import 'package:frontend/services/operador/evento_service.dart';
import 'package:frontend/state/operador/controlador_evento.dart';
import 'package:frontend/screens/operador/atencion_evento_screen.dart';
import 'package:frontend/screens/operador/operador_base_structure.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

// Pantalla de lista de eventos para el operador.
class EventosPorAtenderScreen extends StatelessWidget {
  const EventosPorAtenderScreen({super.key, required this.controlador});

  final ControladorSesion controlador;

  static const _ruta = '/operador/eventos';

  static Route<void> crearRuta(ControladorSesion controlador) =>
      MaterialPageRoute(
        settings: const RouteSettings(name: _ruta),
        builder: (_) => EventosPorAtenderScreen(controlador: controlador),
      );

  static void volverAlListado(
    BuildContext context,
    ControladorSesion controlador,
  ) {
    final navegador = Navigator.of(context);
    var encontrado = false;
    navegador.popUntil((ruta) {
      encontrado = ruta.settings.name == _ruta;
      return encontrado || ruta.isFirst;
    });
    if (!encontrado) navegador.push(crearRuta(controlador));
  }

  @override
  Widget build(BuildContext context) => ConsultaEventos(
    sesion: controlador,
    builder: (context, consulta) => OperadorBaseStructure(
      controlador: controlador,
      seccion: SeccionOperador.eventos,
      nombreSucursal: consulta.listado?.sucursal,
      child: _AreaContenido(
        controlador: controlador,
        consulta: consulta,
        nombreCompleto: controlador.sesion?.nombreCompleto ?? 'Operador',
        numeroControl: controlador.sesion?.numeroControl ?? '',
      ),
    ),
  );
}

class _AreaContenido extends StatelessWidget {
  const _AreaContenido({
    required this.controlador,
    required this.consulta,
    required this.nombreCompleto,
    required this.numeroControl,
  });

  final ControladorSesion controlador;
  final ControladorEvento consulta;
  final String nombreCompleto;
  final String numeroControl;

  @override
  Widget build(BuildContext context) {
    final eventos = consulta.listado?.eventos ?? [];
    final tieneAtencion = eventos.any(
      (evento) =>
          evento.encargadoId == controlador.sesion?.usuarioId &&
          evento.encargadoId != null,
    );
    return SingleChildScrollView(
      padding: margenContenidoOperador(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Título de la sección
          const Text(
            'Eventos por atender',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 4),

          // Subtítulo con datos del operador
          // Reemplazar "Sucursal Centro" por nombre real
          Text(
            '${consulta.listado?.sucursal ?? 'Sucursal #${controlador.sesion?.sucursalId ?? '-'}'} · $nombreCompleto · $numeroControl',
            style: const TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
          const SizedBox(height: 20),

          _BannerInfo(
            texto: tieneAtencion ? 'Tienes una atención activa.' : 'Sin atención activa. Puedes consultar los eventos disponibles.',
          ),
          const SizedBox(height: 20),
          if (consulta.error != null) ...[
            _BannerInfo(texto: consulta.error!),
            TextButton(
              onPressed: consulta.actualizar,
              child: const Text('Reintentar'),
            ),
          ],
          if (consulta.cargando)
            const Center(child: CircularProgressIndicator())
          else if (eventos.isEmpty && consulta.error == null)
            const _BannerInfo(texto: 'Sin eventos en curso.')
          else
            for (final evento in eventos) ...[
              _TarjetaEvento(controlador: controlador, evento: evento),
              const SizedBox(height: 16),
            ],
        ],
      ),
    );
  }
}

// Banner azul de información sobre el estado de atención del operador.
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
        children: [
          const Icon(Icons.info_outline, color: Color(0xFF2563EB), size: 16),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              texto,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF1D4ED8),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Evento pendiente
class _TarjetaEvento extends StatelessWidget {
  const _TarjetaEvento({required this.controlador, required this.evento});

  final ControladorSesion controlador;
  final EventoResumen evento;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Anomalía y estado
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              BadgeRojo(texto: evento.anomaliaEtiqueta),
              if (evento.estado == 'pendiente')
                BadgeRojo(
                  texto: evento.estadoEncargado,
                  icono: Icons.info_outline,
                )
              else
                BadgeAzul(texto: evento.estadoEncargado),
            ],
          ),
          const SizedBox(height: 12),

          // Título del evento
          Text(
            '${evento.id} · ${evento.anomaliaEtiqueta}',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 6),

          // Ubicación
          Text(
            '${evento.zona} · Zona ${evento.numeroZona}',
            style: const TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
          const SizedBox(height: 4),

          // Fecha y hora
          Text(
            evento.fechaHora,
            style: const TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
          const SizedBox(height: 16),

          //  Botón de acción
          ElevatedButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => AtencionEventoScreen(
                  controlador: controlador,
                  eventoId: evento.id,
                ),
              ),
            ),
            icon: const Icon(Icons.open_in_new, size: 15),
            label: const Text(
              'Abrir evento',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: kBotonColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
