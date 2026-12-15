import 'package:frontend/screens/administrador/admin_base_structure.dart';
import 'package:frontend/screens/administrador/eventos_por_atender_admin_screen.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

// Pantalla de decisión y cierre del evento — administrador.
// Idéntica en estructura a la del operador.
class DecisionEventoAdminScreen extends StatefulWidget {
  const DecisionEventoAdminScreen({
    super.key,
    required this.controlador,
    this.nombreSucursal = 'Sucursal Centro',
  });

  final ControladorSesion controlador;
  final String nombreSucursal;

  @override
  State<DecisionEventoAdminScreen> createState() =>
      _DecisionEventoAdminScreenState();
}

class _DecisionEventoAdminScreenState
    extends State<DecisionEventoAdminScreen> {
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
    final numeroControl =
        widget.controlador.sesion?.numeroControl ?? '';

    return AdminBaseStructure(
      controlador: widget.controlador,
      tipo: AdminSidebarTipo.sucursal,
      itemActivoSucursal: 3,
      nombreSucursal: widget.nombreSucursal,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(32, 28, 32, 24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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

              // Banner de estado.
              _BannerEstado(numeroControl: numeroControl),
              const SizedBox(height: 20),

              // Tarjeta de seguimiento.
              const _TarjetaSeguimiento(),
              const SizedBox(height: 20),

              // Formulario de decisión.
              Container(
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
                    const Text(
                      'Registrar decisión',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF111827),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Decisión.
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
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide:
                              const BorderSide(color: Color(0xFFCED4DA)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: const BorderSide(
                            color: kBotonColor,
                            width: 1.5,
                          ),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      items: _opciones
                          .map(
                            (op) => DropdownMenuItem(
                              value: op,
                              child: Text(
                                op,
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

                    // Observación.
                    RichText(
                      text: const TextSpan(
                        text:
                            'Observación, motivo o resultado de gestión.',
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
                          borderSide:
                              const BorderSide(color: Color(0xFFCED4DA)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: const BorderSide(
                            color: kBotonColor,
                            width: 1.5,
                          ),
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
                        // Registrar decisión.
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
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(
                                builder: (_) => EventosPorAtenderAdminScreen(
                                  controlador: widget.controlador,
                                  nombreSucursal: widget.nombreSucursal,
                                ),
                              ),
                              (ruta) => ruta.isFirst,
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
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),

                        // Volver al evento.
                        OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF374151),
                            side: const BorderSide(
                              color: Color(0xFFD1D5DB),
                            ),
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

                        // Liberar atención.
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
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(
                                builder: (_) => EventosPorAtenderAdminScreen(
                                  controlador: widget.controlador,
                                  nombreSucursal: widget.nombreSucursal,
                                ),
                              ),
                              (ruta) => ruta.isFirst,
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFFDC2626),
                            side: const BorderSide(
                              color: Color(0xFFFCA5A5),
                            ),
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
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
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
      ),
    );
  }
}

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
          Row(
            children: const [
              Expanded(
                child: _Paso(
                  label: 'Pendiente',
                  icono: Icons.access_time_outlined,
                  activo: false,
                ),
              ),
              Expanded(
                child: _Paso(
                  label: 'En atención',
                  icono: Icons.access_time_outlined,
                  activo: true,
                ),
              ),
              Expanded(
                child: _Paso(
                  label: 'Confirmado',
                  icono: Icons.check_circle_outline,
                  activo: false,
                ),
              ),
              Expanded(
                child: _Paso(
                  label: 'Resuelto',
                  icono: Icons.check_circle_outline,
                  activo: false,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Row(
            children: [
              Text(
                'Estado actual',
                style: TextStyle(fontSize: 13, color: kTextoSecundario),
              ),
              SizedBox(width: 10),
              BadgeAzul(texto: 'En atención'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Paso extends StatelessWidget {
  const _Paso({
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
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: activo
            ? const Color(0xFFEFF6FF)
            : const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: activo
              ? const Color(0xFF2563EB)
              : const Color(0xFFE5E7EB),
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
                fontWeight:
                    activo ? FontWeight.w600 : FontWeight.normal,
                color: activo
                    ? const Color(0xFF1D4ED8)
                    : kTextoSecundario,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
