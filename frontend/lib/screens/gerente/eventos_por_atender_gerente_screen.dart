import 'package:frontend/screens/gerente/atencion_evento_confirmado_gerente_screen.dart';
import 'package:frontend/screens/gerente/atencion_evento_gerente_screen.dart';
import 'package:frontend/screens/gerente/gerente_base_structure.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

// Lista de eventos para el gerente.
class EventosPorAtenderGerenteScreen extends StatelessWidget {
  const EventosPorAtenderGerenteScreen({super.key, required this.controlador});

  final ControladorSesion controlador;

  @override
  Widget build(BuildContext context) {
    return GerenteBaseStructure(
      controlador: controlador,
      itemActivo:  5,
      child: _AreaContenido(controlador: controlador),
    );
  }
}

//Contenido
class _AreaContenido extends StatelessWidget {
  const _AreaContenido({required this.controlador});

  final ControladorSesion controlador;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 32, 32, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Título de la sección 
          const Text(
            'Eventos por atender',
            style: TextStyle(
              fontSize:   28,
              fontWeight: FontWeight.bold,
              color:      Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Sucursal Centro · Ana Pérez · OP-001',
            style: TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
          const SizedBox(height: 20),

          // Banner de estado de atención 
          // Mostrar solo cuando no hay evento en atención activa
          const _BannerInfo(
            texto: 'Sin atención activa. Puedes tomar un evento disponible.',
          ),
          const SizedBox(height: 20),

          // Tarjeta de evento pendiente 
          // Generar dinámicamente desde la lista del API
          _TarjetaEvento(
            controlador: controlador,
            id:        1042,
            anomalia:  'Intrusión',
            estado:    'Pendiente · Sin encargado',
            ubicacion: 'Acceso principal · Zona 03',
            fechaHora: '31 de octubre de 2026 · 18:42 h',
          ),
          const SizedBox(height: 16),

          // Tarjeta de evento confirmado sin encargado 
          _TarjetaConfirmado(
            controlador: controlador,
            titulo:      'Confirmado sin encargado',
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

//Informativo
class _BannerInfo extends StatelessWidget {
  const _BannerInfo({required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color:        const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(8),
        border:       Border.all(color: const Color(0xFFBFDBFE)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: Color(0xFF2563EB), size: 16),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              texto,
              style: const TextStyle(
                fontSize:   13,
                color:      Color(0xFF1D4ED8),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

//Evento pendiente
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
  final int    id;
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
        color:        Colors.white,
        borderRadius: BorderRadius.circular(10),
        border:       Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              BadgeRojo(texto: anomalia),
              const SizedBox(width: 8),
              BadgeRojo(texto: estado, icono: Icons.info_outline),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '$id · $anomalia',
            style: const TextStyle(
              fontSize:   20,
              fontWeight: FontWeight.bold,
              color:      Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            ubicacion,
            style: const TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
          const SizedBox(height: 4),
          Text(
            fechaHora,
            style: const TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
          const SizedBox(height: 16),
          // "Abrir evento" navega a AtencionEventoGerenteScreen
          ElevatedButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => AtencionEventoGerenteScreen(
                  controlador: controlador,
                ),
              ),
            ),
            icon:  const Icon(Icons.open_in_new, size: 15),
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

//Evento confirmado sin encargado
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
        color:        Colors.white,
        borderRadius: BorderRadius.circular(10),
        border:       Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(
              fontSize:   18,
              fontWeight: FontWeight.bold,
              color:      Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 10),
          const BadgeAzul(texto: 'Confirmado · Sin encargado'),
          const SizedBox(height: 10),
          Text(
            descripcion,
            style: const TextStyle(
              fontSize:   14,
              color:      Color(0xFF374151),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            detalle,
            style: const TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            // Navegar al detalle del evento confirmado
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => AtencionEventoConfirmadoGerenteScreen(
                  controlador: controlador,
                ),
              ),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF374151),
              side:    const BorderSide(color: Color(0xFFD1D5DB)),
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
