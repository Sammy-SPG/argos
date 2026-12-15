import 'package:frontend/screens/administrador/admin_base_structure.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

// Pantalla de avisos y escalamiento de la sucursal — administrador.
class AvisosEscalamientoAdminScreen extends StatefulWidget {
  const AvisosEscalamientoAdminScreen({
    super.key,
    required this.controlador,
  });

  final ControladorSesion controlador;

  @override
  State<AvisosEscalamientoAdminScreen> createState() =>
      _AvisosEscalamientoAdminScreenState();
}

class _AvisosEscalamientoAdminScreenState
    extends State<AvisosEscalamientoAdminScreen> {
  String _sucursalSeleccionada = 'Centro';
  final TextEditingController _espera = TextEditingController();
  final TextEditingController _repeticion = TextEditingController();
  final TextEditingController _sustituto = TextEditingController();
  String _destinatario = 'Por definir';

  static const List<String> _sucursales = ['Centro', 'Norte', 'Sur'];
  static const List<String> _opcionesDestinatario = [
    'Por definir',
    'Gerente local',
    'Administrador',
    'Operadores activos',
  ];

  @override
  void dispose() {
    _espera.dispose();
    _repeticion.dispose();
    _sustituto.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AdminBaseStructure(
      controlador: widget.controlador,
      tipo: AdminSidebarTipo.global,
      itemActivoGlobal: 3,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(32, 32, 32, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Avisos y escalamiento',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Política de la sucursal seleccionada',
              style: TextStyle(fontSize: 13, color: kTextoSecundario),
            ),
            const SizedBox(height: 20),

            // Banner de advertencia.
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFFEFCE8),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFFDE047)),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: 1),
                    child: Icon(
                      Icons.warning_amber_outlined,
                      color: Color(0xFF854D0E),
                      size: 16,
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Jerarquía y plazos de ejemplo · por acordar',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF854D0E),
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Los tiempos siguen Por definir. Esta vista no '
                          'representa acuerdos de servicio aprobados.',
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF854D0E),
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Selector de sucursal.
            const Text(
              'Sucursal',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF374151),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _sucursalSeleccionada,
                  isExpanded: true,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF111827),
                  ),
                  items: _sucursales
                      .map(
                        (s) => DropdownMenuItem(value: s, child: Text(s)),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _sucursalSeleccionada = v);
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Jerarquía de aviso.
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(20, 20, 20, 12),
                    child: Text(
                      'Jerarquía de aviso',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF111827),
                      ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Text(
                            'Nivel',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: kTextoSecundario,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(
                            'Destinatario',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: kTextoSecundario,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(
                            'Espera sin encargado',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: kTextoSecundario,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 16),
                  for (final fila in _jerarquia)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: Text(
                              fila.$1,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF111827),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Text(
                              fila.$2,
                              style: const TextStyle(
                                fontSize: 13,
                                color: kTextoSecundario,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Text(
                              fila.$3,
                              style: const TextStyle(
                                fontSize: 13,
                                color: kTextoSecundario,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Plazos y destinatarios.
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Plazos y destinatarios',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF111827),
                    ),
                  ),
                  const SizedBox(height: 20),

                  Row(
                    children: [
                      Expanded(
                        child: _Campo(
                          label: 'Espera para escalar (minutos)',
                          requerido: true,
                          controller: _espera,
                          hint: 'Por definir',
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _Campo(
                          label: 'Repetición del aviso (minutos)',
                          requerido: true,
                          controller: _repeticion,
                          hint: 'Por definir',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(
                        child: _CampoDropdownLocal(
                          label: 'Destinatario del siguiente nivel',
                          requerido: true,
                          opciones: _opcionesDestinatario,
                          valorActual: _destinatario,
                          onCambiado: (v) {
                            if (v != null) {
                              setState(() => _destinatario = v);
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _Campo(
                          label: 'Sustituto',
                          requerido: true,
                          controller: _sustituto,
                          hint: 'Por definir',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Nota informativa.
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFBFDBFE)),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: Color(0xFF2563EB),
                          size: 16,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'La repetición y la escalada se detienen mientras '
                            'exista encargado.',
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF1D4ED8),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Botón guardar política.
                  ElevatedButton(
                    onPressed: () async {
                      await ArgosDialogo.mostrar(
                        context,
                        titulo: 'Operación completada',
                        mensaje: 'Política guardada con éxito\n\n'
                            'La política se guardó correctamente.',
                        tipo: TipoDialogoArgos.exito,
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
                      'Guardar política',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static const List<(String, String, String)> _jerarquia = [
    ('Inicial', 'Operadores activos', 'Al registrar el evento'),
    ('Siguiente', 'Gerente local', 'Por definir'),
    ('Último', 'Administrador', 'Por definir'),
  ];
}

// Campo de texto reutilizable dentro de esta pantalla.
class _Campo extends StatelessWidget {
  const _Campo({
    required this.label,
    required this.controller,
    required this.hint,
    this.requerido = false,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final bool requerido;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF374151),
            ),
            children: requerido
                ? const [
                    TextSpan(
                      text: ' *',
                      style: TextStyle(color: Colors.red),
                    ),
                  ]
                : [],
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          style: const TextStyle(fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              color: Color(0xFFADB5BD),
              fontSize: 14,
            ),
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
        ),
      ],
    );
  }
}

class _CampoDropdownLocal extends StatelessWidget {
  const _CampoDropdownLocal({
    required this.label,
    required this.opciones,
    required this.valorActual,
    required this.onCambiado,
    this.requerido = false,
  });

  final String label;
  final List<String> opciones;
  final String valorActual;
  final ValueChanged<String?> onCambiado;
  final bool requerido;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF374151),
            ),
            children: requerido
                ? const [
                    TextSpan(
                      text: ' *',
                      style: TextStyle(color: Colors.red),
                    ),
                  ]
                : [],
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: valorActual,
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
          items: opciones
              .map(
                (op) => DropdownMenuItem(
                  value: op,
                  child: Text(op, style: const TextStyle(fontSize: 14)),
                ),
              )
              .toList(),
          onChanged: onCambiado,
        ),
      ],
    );
  }
}
