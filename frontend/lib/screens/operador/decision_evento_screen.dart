import 'package:frontend/screens/operador/eventos_por_atender_screen.dart';
import 'package:frontend/screens/operador/operador_base_structure.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

class DecisionEventoScreen extends StatelessWidget {
  const DecisionEventoScreen({super.key, required this.controlador});

  final ControladorSesion controlador;

  @override
  Widget build(BuildContext context) => OperadorBaseStructure(
    controlador: controlador,
    seccion: SeccionOperador.decision,
    child: _AreaContenido(
      controlador: controlador,
      numeroControl: controlador.sesion?.numeroControl ?? '',
    ),
  );
}

class _AreaContenido extends StatelessWidget {
  const _AreaContenido({
    required this.controlador,
    required this.numeroControl,
  });

  final ControladorSesion controlador;
  final String numeroControl;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: margenContenidoOperador(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Título
          const Text(
            'Decisión del evento 1042',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Las decisiones corresponden al encargado vigente.',
            style: TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
          const SizedBox(height: 16),

          // Banner de estado actual
          // Datos reales del evento
          _BannerEstado(numeroControl: numeroControl),
          const SizedBox(height: 20),

          // Tarjeta de seguimiento del evento
          const _TarjetaSeguimiento(),
          const SizedBox(height: 20),

          // Formulario de decisión
          _FormularioDecision(controlador: controlador),
        ],
      ),
    );
  }
}

//Estado
class _BannerEstado extends StatelessWidget {
  const _BannerEstado({required this.numeroControl});

  final String numeroControl;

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
            // Encargado y estado real del evento
            child: Text(
              'Estado actual: En atención · '
              'Encargado vigente: $numeroControl. '
              'Revisa la decisión y documenta el motivo antes de registrarla.',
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

//Seguimiento del evento
class _TarjetaSeguimiento extends StatelessWidget {
  const _TarjetaSeguimiento();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Etiqueta superior
          const Text(
            'SEGUIMIENTO DEL EVENTO',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: kTextoSecundario,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 14),

          // Pasos
          // Paso activo dinámico según estado real del evento
          LayoutBuilder(
            builder: (context, constraints) {
              const separacion = 8.0;
              final columnas = constraints.maxWidth >= 560
                  ? 4
                  : constraints.maxWidth >= 230
                  ? 2
                  : 1;
              final ancho =
                  (constraints.maxWidth - separacion * (columnas - 1)) /
                  columnas;
              const pasos = [
                _PasoSeguimiento(
                  label: 'Pendiente',
                  icono: Icons.access_time_outlined,
                  activo: false,
                ),
                _PasoSeguimiento(
                  label: 'En atención',
                  icono: Icons.access_time_outlined,
                  activo: true,
                ),
                _PasoSeguimiento(
                  label: 'Confirmado',
                  icono: Icons.check_circle_outline,
                  activo: false,
                ),
                _PasoSeguimiento(
                  label: 'Resuelto',
                  icono: Icons.check_circle_outline,
                  activo: false,
                ),
              ];
              return Wrap(
                spacing: separacion,
                runSpacing: separacion,
                children: [
                  for (final paso in pasos) SizedBox(width: ancho, child: paso),
                ],
              );
            },
          ),
          const SizedBox(height: 14),

          // Estado actual con badge
          const Wrap(
            spacing: 10,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Estado actual',
                style: TextStyle(fontSize: 13, color: kTextoSecundario),
              ),
              BadgeAzul(texto: 'En atención'),
            ],
          ),
        ],
      ),
    );
  }
}

class _PasoSeguimiento extends StatelessWidget {
  const _PasoSeguimiento({
    required this.label,
    required this.icono,
    required this.activo,
  });

  final String label;
  final IconData icono;
  final bool activo;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: activo ? const Color(0xFFEFF6FF) : const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: activo ? const Color(0xFF2563EB) : const Color(0xFFE5E7EB),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icono,
            size: 14,
            color: activo ? const Color(0xFF2563EB) : kTextoSecundario,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: activo ? FontWeight.w600 : FontWeight.normal,
                color: activo ? const Color(0xFF1D4ED8) : kTextoSecundario,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

//Toma de decisión
class _FormularioDecision extends StatefulWidget {
  const _FormularioDecision({required this.controlador});

  final ControladorSesion controlador;

  @override
  State<_FormularioDecision> createState() => _FormularioDecisionState();
}

class _FormularioDecisionState extends State<_FormularioDecision> {
  //Decision:
  // TODO: estas opciones corresponden a las acciones del backend:
  //       confirmar incidente real → evento_confirmacion
  //       descartar (falsa alarma) → evento_descarte
  //       resolver el evento       → evento_resolucion
  static const List<String> _opciones = [
    'Confirmar incidente real',
    'Descartar · Falsa alarma',
    'Resolver el evento',
  ];

  String _decisionSeleccionada = 'Confirmar incidente real';
  final TextEditingController _observacion = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _observacion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Título del formulario
            const Text(
              'Registrar decisión',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 20),

            // Decisión
            RichText(
              text: const TextSpan(
                text: 'Decisión',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF374151),
                ),
                children: [
                  TextSpan(
                    text: ' *',
                    style: TextStyle(color: Colors.red),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              initialValue: _decisionSeleccionada,
              isExpanded: true,
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: Color(0xFFCED4DA)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: kBotonColor, width: 1.5),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              items: _opciones
                  .map(
                    (opcion) => DropdownMenuItem(
                      value: opcion,
                      child: Text(
                        opcion,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (valor) {
                if (valor != null) {
                  setState(() => _decisionSeleccionada = valor);
                }
              },
            ),
            const SizedBox(height: 16),

            //  Observación
            RichText(
              text: const TextSpan(
                text: 'Observación, motivo o resultado de gestión.',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF374151),
                ),
                children: [
                  TextSpan(
                    text: ' *',
                    style: TextStyle(color: Colors.red),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _observacion,
              maxLines: 5,
              style: const TextStyle(fontSize: 14),
              validator: (valor) {
                if (valor == null || valor.trim().isEmpty) {
                  return 'Este campo es obligatorio.';
                }
                return null;
              },
              decoration: InputDecoration(
                hintText: 'Describe la decisión y su motivo',
                hintStyle: const TextStyle(
                  color: Color(0xFFADB5BD),
                  fontSize: 14,
                ),
                contentPadding: const EdgeInsets.all(12),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: Color(0xFFCED4DA)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: kBotonColor, width: 1.5),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 24),

            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                // Registrar decisión (azul)
                ElevatedButton(
                  onPressed: () async {
                    if (!_formKey.currentState!.validate()) return;
                    await ArgosDialogo.mostrar(
                      context,
                      titulo: 'Operación completada',
                      mensaje:
                          'Decisión registrada con éxito\n\n'
                          'La decisión se registró correctamente.',
                      tipo: TipoDialogoArgos.exito,
                    );
                    if (!context.mounted) return;

                    EventosPorAtenderScreen.volverAlListado(
                      context,
                      widget.controlador,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kBotonColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    elevation: 1,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: const Text(
                    'Registrar decisión',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),

                // Volver al evento
                OutlinedButton(
                  // Regresa a la pantalla anterior en la pila de navegación
                  onPressed: () => Navigator.of(context).pop(),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF374151),
                    side: const BorderSide(color: Color(0xFFD1D5DB)),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: const Text(
                    'Volver al evento',
                    style: TextStyle(fontSize: 13),
                  ),
                ),

                // Liberar atención
                OutlinedButton(
                  onPressed: () async {
                    await ArgosDialogo.mostrar(
                      context,
                      titulo: 'Operación completada',
                      mensaje:
                          'Atención liberada con éxito\n\n'
                          'La liberación se completó correctamente.',
                      tipo: TipoDialogoArgos.exito,
                    );
                    if (!context.mounted) return;
                    EventosPorAtenderScreen.volverAlListado(
                      context,
                      widget.controlador,
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFDC2626),
                    side: const BorderSide(color: Color(0xFFFCA5A5)),
                    backgroundColor: const Color(0xFFFFF1F2),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: const Text(
                    'Liberar atención',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
