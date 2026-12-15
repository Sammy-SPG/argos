import 'package:frontend/screens/administrador/admin_base_structure.dart';
import 'package:frontend/screens/administrador/atencion_evento_admin_screen.dart';
import 'package:frontend/screens/administrador/eventos_por_atender_admin_screen.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

// Pantalla de atención del evento confirmado sin encargado — administrador.
// Se muestra cuando se libera una atención y el evento queda sin encargado.
class AtencionEventoConfirmadoAdminScreen extends StatelessWidget {
  const AtencionEventoConfirmadoAdminScreen({
    super.key,
    required this.controlador,
    this.nombreSucursal = 'Sucursal Centro',
  });

  final ControladorSesion controlador;
  final String nombreSucursal;

  @override
  Widget build(BuildContext context) {
    final nombre = controlador.sesion?.nombre ?? 'Administrador';
    final apellido = controlador.sesion?.apellido ?? '';
    final numeroControl = controlador.sesion?.numeroControl ?? '';

    return AdminBaseStructure(
      controlador: controlador,
      tipo: AdminSidebarTipo.sucursal,
      itemActivoSucursal: 2,
      nombreSucursal: nombreSucursal,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(32, 28, 32, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Badge superior.
            const BadgeAzul(texto: 'Variante · Confirmado · Sin encargado'),
            const SizedBox(height: 16),

            const Text(
              'Atención del evento',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '$nombreSucursal · $nombre $apellido · $numeroControl · '
              'Estado complementario',
              style: const TextStyle(fontSize: 13, color: kTextoSecundario),
            ),
            const SizedBox(height: 20),

            // Banner azul informativo.
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFBFDBFE)),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: 1),
                    child: Icon(
                      Icons.info_outline,
                      color: Color(0xFF2563EB),
                      size: 16,
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Atención liberada. La confirmación se conserva.\n'
                      'El incidente 1042 continúa confirmado y está disponible '
                      'para que otra persona tome la atención.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF1D4ED8),
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Badge de estado.
            const BadgeAzul(texto: 'Confirmado · Sin encargado'),
            const SizedBox(height: 16),

            // Tarjeta del evento.
            Container(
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
                    'Evento 1042 · Intrusión',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF111827),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Centro · Zona 03 / Acceso principal',
                    style: TextStyle(fontSize: 13, color: kTextoSecundario),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    '18:44 h · Incidente confirmado por Ana Pérez',
                    style: TextStyle(fontSize: 13, color: kTextoSecundario),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    '18:46 h · Atención liberada. Sin encargado.',
                    style: TextStyle(fontSize: 13, color: kTextoSecundario),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      ElevatedButton(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => AtencionEventoAdminScreen(
                              controlador: controlador,
                              nombreSucursal: nombreSucursal,
                            ),
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kBotonColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10,
                          ),
                          elevation: 1,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        child: const Text(
                          'Tomar atención',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      OutlinedButton(
                        onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(
                            builder: (_) => EventosPorAtenderAdminScreen(
                              controlador: controlador,
                              nombreSucursal: nombreSucursal,
                            ),
                          ),
                          (ruta) => ruta.isFirst,
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF374151),
                          side: const BorderSide(color: Color(0xFFD1D5DB)),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        child: const Text(
                          'Volver a eventos',
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
