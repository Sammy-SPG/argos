import 'package:frontend/screens/operador/atencion_evento_screen.dart';
import 'package:frontend/screens/operador/operador_base_structure.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

class AtencionEventoConfirmadoScreen extends StatelessWidget {
  const AtencionEventoConfirmadoScreen({super.key, required this.controlador});

  final ControladorSesion controlador;

  @override
  Widget build(BuildContext context) => OperadorBaseStructure(
    controlador: controlador,
    seccion: SeccionOperador.atencion,
    child: _AreaContenido(controlador: controlador),
  );
}

class _AreaContenido extends StatelessWidget {
  const _AreaContenido({required this.controlador});

  final ControladorSesion controlador;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: margenContenidoOperador(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Badge superior
          const BadgeAzul(texto: 'Variante · Confirmado · Sin encargado'),
          const SizedBox(height: 16),

          // Título
          const Text(
            'Atención del evento',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 4),

          // Subtítulo
          const Text(
            'Sucursal Centro · Ana Pérez · OP-001 · Estado complementario',
            style: TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
          const SizedBox(height: 20),

          // Banner azul informativo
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

          // Badge de estado
          const BadgeAzul(texto: 'Confirmado · Sin encargado'),
          const SizedBox(height: 16),

          // Tarjeta blanca del evento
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
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    ElevatedButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              AtencionEventoScreen(controlador: controlador),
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
                    OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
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
    );
  }
}
