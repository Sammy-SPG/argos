import 'package:frontend/screens/administrador/admin_base_structure.dart';
import 'package:frontend/screens/administrador/atencion_evento_admin_screen.dart';
import 'package:frontend/screens/administrador/atencion_evento_confirmado_admin_screen.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

// Lista de eventos pendientes y confirmados sin encargado — vista del administrador.
// Idéntica en estructura a la del operador, con sidebar y subnavbar de sucursal.
class EventosPorAtenderAdminScreen extends StatelessWidget {
  const EventosPorAtenderAdminScreen({
    super.key,
    required this.controlador,
    this.nombreSucursal = 'Sucursal Centro',
    this.sucursalId = 0,
  });

  final ControladorSesion controlador;
  final String nombreSucursal;
  final int sucursalId;

  @override
  Widget build(BuildContext context) {
    final nombre = controlador.sesion?.nombre ?? '';
    final apellido = controlador.sesion?.apellido ?? '';
    final numeroControl = controlador.sesion?.numeroControl ?? '';

    return AdminBaseStructure(
      controlador: controlador,
      tipo: AdminSidebarTipo.sucursal,
      itemActivoSucursal: 1,
      nombreSucursal: nombreSucursal,
      sucursalId: sucursalId,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(32, 32, 32, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Eventos por atender',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '$nombreSucursal · $nombre $apellido · $numeroControl',
              style: const TextStyle(fontSize: 13, color: kTextoSecundario),
            ),
            const SizedBox(height: 20),

            // Banner: sin atención activa.
            const _BannerInfo(
              texto: 'Sin atención activa. Puedes tomar un evento disponible.',
            ),
            const SizedBox(height: 20),

            // Evento pendiente.
            _TarjetaEvento(
              controlador: controlador,
              nombreSucursal: nombreSucursal,
              id: 1042,
              anomalia: 'Intrusión',
              estado: 'Pendiente · Sin encargado',
              ubicacion: 'Acceso principal · Zona 03',
              fechaHora: '31 de octubre de 2026 · 18:42 h',
            ),
            const SizedBox(height: 16),

            // Evento confirmado sin encargado.
            _TarjetaConfirmado(
              controlador: controlador,
              nombreSucursal: nombreSucursal,
            ),
          ],
        ),
      ),
    );
  }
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

class _TarjetaEvento extends StatelessWidget {
  const _TarjetaEvento({
    required this.controlador,
    required this.nombreSucursal,
    required this.id,
    required this.anomalia,
    required this.estado,
    required this.ubicacion,
    required this.fechaHora,
  });

  final ControladorSesion controlador;
  final String nombreSucursal;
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
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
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
          ElevatedButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => AtencionEventoAdminScreen(
                  controlador: controlador,
                  nombreSucursal: nombreSucursal,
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

class _TarjetaConfirmado extends StatelessWidget {
  const _TarjetaConfirmado({
    required this.controlador,
    required this.nombreSucursal,
  });

  final ControladorSesion controlador;
  final String nombreSucursal;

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
          const Text(
            'Confirmado sin encargado',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 10),
          const BadgeAzul(texto: 'Confirmado · Sin encargado'),
          const SizedBox(height: 10),
          const Text(
            'Variante del evento 1042',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF374151),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Conserva su confirmación al liberarse. Otra persona puede '
            'tomar la atención sin volver a confirmar el incidente.',
            style: TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => AtencionEventoConfirmadoAdminScreen(
                  controlador: controlador,
                  nombreSucursal: nombreSucursal,
                ),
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
