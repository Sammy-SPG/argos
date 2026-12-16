import 'package:frontend/screens/operador/atencion_evento_confirmado_screen.dart';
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
  Widget build(BuildContext context) => OperadorBaseStructure(
    controlador: controlador,
    seccion: SeccionOperador.eventos,
    child: _AreaContenido(
      controlador: controlador,
      nombreCompleto: controlador.sesion?.nombreCompleto ?? 'Operador',
      numeroControl: controlador.sesion?.numeroControl ?? '',
    ),
  );
}

class _AreaContenido extends StatelessWidget {
  const _AreaContenido({
    required this.controlador,
    required this.nombreCompleto,
    required this.numeroControl,
  });

  final ControladorSesion controlador;
  final String nombreCompleto;
  final String numeroControl;

  @override
  Widget build(BuildContext context) {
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
            'Sucursal Centro · $nombreCompleto · $numeroControl',
            style: const TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
          const SizedBox(height: 20),

          // Banner de estado de atención
          // Mostrar solo cuando no hay evento en atención activa
          const _BannerInfo(
            texto: 'Sin atención activa. Puedes tomar un evento disponible.',
          ),
          const SizedBox(height: 20),

          // Evento pendiente
          //Generar dinámicamente desde la lista del API
          _TarjetaEvento(
            controlador: controlador,
            id: 1042,
            anomalia: 'Intrusión',
            estado: 'Pendiente · Sin encargado',
            ubicacion: 'Acceso principal · Zona 03',
            fechaHora: '31 de octubre de 2026 · 18:42 h',
          ),
          const SizedBox(height: 16),

          // Tarjeta de evento confirmado sin encargado
          // Generar dinámicamente desde la lista del API
          _TarjetaConfirmado(
            controlador: controlador,
            titulo: 'Confirmado sin encargado',
            descripcion: 'Variante del evento 1042',
            detalle:
                'Conserva su confirmación al liberarse. Otra persona puede '
                'tomar la atención sin volver a confirmar el incidente.',
          ),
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
  const _TarjetaEvento({
    required this.controlador,
    required this.id,
    required this.anomalia,
    required this.estado,
    required this.ubicacion,
    required this.fechaHora,
  });

  final ControladorSesion controlador;
  final int id;
  final String anomalia;
  final String estado;
  final String ubicacion;
  final String fechaHora;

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
              BadgeRojo(texto: anomalia),
              BadgeRojo(texto: estado, icono: Icons.info_outline),
            ],
          ),
          const SizedBox(height: 12),

          // Título del evento
          Text(
            '$id · $anomalia',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 6),

          // Ubicación
          Text(
            ubicacion,
            style: const TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
          const SizedBox(height: 4),

          // Fecha y hora
          Text(
            fechaHora,
            style: const TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
          const SizedBox(height: 16),

          //  Botón de acción
          ElevatedButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => AtencionEventoScreen(controlador: controlador),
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

// Evento confirmado sin encargado
// Recibir datos reales del API.
class _TarjetaConfirmado extends StatelessWidget {
  const _TarjetaConfirmado({
    required this.controlador,
    required this.titulo,
    required this.descripcion,
    required this.detalle,
  });

  final ControladorSesion controlador;
  final String titulo;
  final String descripcion;
  final String detalle;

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
          //  Título
          Text(
            titulo,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 10),

          // Badge de estado
          const BadgeAzul(texto: 'Confirmado · Sin encargado'),
          const SizedBox(height: 10),

          // Descripción
          Text(
            descripcion,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF374151),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),

          // Detalle explicativo
          Text(
            detalle,
            style: const TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
          const SizedBox(height: 16),

          OutlinedButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) =>
                    AtencionEventoConfirmadoScreen(controlador: controlador),
              ),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF374151),
              side: const BorderSide(color: Color(0xFFD1D5DB)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            child: const Text(
              'Ver caso',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
