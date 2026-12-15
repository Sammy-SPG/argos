import 'package:frontend/screens/administrador/admin_base_structure.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

// Alta de cÃƒÂ¡mara desde el perfil de administrador.
// El API de cÃƒÂ¡maras estÃƒÂ¡ pendiente; el formulario es esqueleto funcional.
class AgregarCamaraAdminScreen extends StatefulWidget {
  const AgregarCamaraAdminScreen({
    super.key,
    required this.controlador,
    required this.nombreSucursal,
    required this.nombreZona,
    required this.estadoZona,
    this.sucursalId = 0,
  });

  final ControladorSesion controlador;
  final String nombreSucursal;
  final int sucursalId;
  final String nombreZona;
  final String estadoZona;

  @override
  State<AgregarCamaraAdminScreen> createState() =>
      _AgregarCamaraAdminScreenState();
}

class _AgregarCamaraAdminScreenState extends State<AgregarCamaraAdminScreen> {
  final _identificador = TextEditingController();
  final _ubicacion = TextEditingController();
  final _url = TextEditingController(text: 'rtsp://');
  final _prioridad = TextEditingController(text: '1');
  String _estado = 'Activa';
  final _formKey = GlobalKey<FormState>();

  static const _opcionesEstado = ['Activa', 'Inactiva', 'Mantenimiento'];

  @override
  void dispose() {
    _identificador.dispose();
    _ubicacion.dispose();
    _url.dispose();
    _prioridad.dispose();
    super.dispose();
  }

  Future<void> _probarAcceso() async {
    await ArgosDialogo.mostrar(
      context,
      titulo: 'Probar acceso',
      mensaje: 'La prueba de acceso a la cÃƒÂ¡mara estarÃƒÂ¡ disponible cuando '
          'el API de cÃƒÂ¡maras estÃƒÂ© implementado.',
      tipo: TipoDialogoArgos.info,
    );
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await ArgosDialogo.mostrarConfirmacion(
      context,
      titulo: 'Ã‚Â¿Guardar cÃƒÂ¡mara?',
      mensaje:
          'La cÃƒÂ¡mara quedarÃƒÂ¡ asociada a la zona ${widget.nombreZona}.',
    );
    if (!mounted || !ok) return;
    // TODO: POST al API de cÃƒÂ¡maras cuando estÃƒÂ© disponible.
    await ArgosDialogo.mostrar(
      context,
      titulo: 'CÃƒÂ¡mara guardada',
      mensaje: 'La cÃƒÂ¡mara fue registrada correctamente.',
      tipo: TipoDialogoArgos.exito,
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AdminBaseStructure(
      controlador: widget.controlador,
      tipo: AdminSidebarTipo.sucursal,
      itemActivoSucursal: 5,
      nombreSucursal: widget.nombreSucursal,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(32, 32, 32, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Agregar cÃƒÂ¡mara',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Zona ${widget.nombreZona} Ã‚Â· ${widget.estadoZona}',
              style: const TextStyle(fontSize: 13, color: kTextoSecundario),
            ),
            const SizedBox(height: 20),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Datos de la cÃƒÂ¡mara',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF111827),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Configura la transmisiÃƒÂ³n y prueba el acceso antes '
                      'de guardar la cÃƒÂ¡mara.',
                      style: const TextStyle(
                        fontSize: 13,
                        color: kTextoSecundario,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 20),

                    Row(
                      children: [
                        Expanded(
                          child: _Campo(
                            label: 'Identificador',
                            requerido: true,
                            controller: _identificador,
                            hint: 'Identificador de la cÃƒÂ¡mara',
                            validator: (v) =>
                                (v == null || v.trim().isEmpty)
                                    ? 'Obligatorio'
                                    : null,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _Campo(
                            label: 'DirecciÃƒÂ³n / UbicaciÃƒÂ³n',
                            requerido: true,
                            controller: _ubicacion,
                            hint: 'Ej. Acceso al almacÃƒÂ©n',
                            validator: (v) =>
                                (v == null || v.trim().isEmpty)
                                    ? 'Obligatorio'
                                    : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    Row(
                      children: [
                        Expanded(
                          child: _Campo(
                            label: 'URL de transmisiÃƒÂ³n',
                            requerido: true,
                            controller: _url,
                            hint: 'rtsp://',
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) {
                                return 'Obligatorio';
                              }
                              if (!v.trim().startsWith('rtsp://') &&
                                  !v.trim().startsWith('http://')) {
                                return 'Debe comenzar con rtsp:// o http://';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _Campo(
                            label: 'Prioridad de visualizaciÃƒÂ³n',
                            requerido: true,
                            controller: _prioridad,
                            hint: '1',
                            validator: (v) {
                              final n = int.tryParse(v?.trim() ?? '');
                              if (n == null || n < 1) {
                                return 'Entero positivo';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    _Dropdown(
                      label: 'Estado',
                      requerido: true,
                      opciones: _opcionesEstado,
                      valorActual: _estado,
                      onCambiado: (v) {
                        if (v != null) setState(() => _estado = v);
                      },
                    ),
                    const SizedBox(height: 24),

                    Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _probarAcceso,
                          icon: const Icon(
                            Icons.wifi_tethering_outlined,
                            size: 16,
                          ),
                          label: const Text(
                            'Probar acceso',
                            style: TextStyle(fontSize: 13),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF374151),
                            side: const BorderSide(color: Color(0xFFD1D5DB)),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),
                        ElevatedButton(
                          onPressed: _guardar,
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
                            'Guardar cÃƒÂ¡mara',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: TextButton.styleFrom(
                            foregroundColor: kTextoSecundario,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                          child: const Text(
                            'Cancelar',
                            style: TextStyle(fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Campo extends StatelessWidget {
  const _Campo({
    required this.label,
    required this.controller,
    this.requerido = false,
    this.hint,
    this.validator,
  });

  final String label;
  final TextEditingController controller;
  final bool requerido;
  final String? hint;
  final String? Function(String?)? validator;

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
          validator: validator,
          style: const TextStyle(fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFFADB5BD), fontSize: 14),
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

class _Dropdown extends StatelessWidget {
  const _Dropdown({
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
