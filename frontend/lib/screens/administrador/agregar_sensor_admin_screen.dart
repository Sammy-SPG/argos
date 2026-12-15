import 'package:frontend/screens/administrador/admin_base_structure.dart';
import 'package:frontend/services/gerente/monitoreo_service.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

// Alta de sensor desde el perfil de administrador.
class AgregarSensorAdminScreen extends StatefulWidget {
  const AgregarSensorAdminScreen({
    super.key,
    required this.controlador,
    required this.nombreSucursal,
    required this.zonaId,
    required this.nombreZona,
    this.sucursalId = 0,
  });

  final ControladorSesion controlador;
  final String nombreSucursal;
  final int sucursalId;
  final int zonaId;
  final String nombreZona;

  @override
  State<AgregarSensorAdminScreen> createState() =>
      _AgregarSensorAdminScreenState();
}

class _AgregarSensorAdminScreenState extends State<AgregarSensorAdminScreen> {
  late final MonitoreoService _service;

  final _etiqueta = TextEditingController();
  final _identificador = TextEditingController();
  final _numeroSerie = TextEditingController();
  final _descripcion = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  String _tipo = 'Movimiento';
  String _estado = 'Activo';

  static const _opcionesTipo = [
    'Movimiento',
    'Apertura de puerta',
    'Humo',
    'Temperatura',
    'VibraciÃƒÂ³n',
    'Otro',
  ];

  static const _opcionesEstado = ['Activo', 'Inactivo', 'Mantenimiento'];

  @override
  void initState() {
    super.initState();
    _service = MonitoreoService(
      token: widget.controlador.token ?? '',
      sucursalId: widget.sucursalId,
    );
  }

  @override
  void dispose() {
    _etiqueta.dispose();
    _identificador.dispose();
    _numeroSerie.dispose();
    _descripcion.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await ArgosDialogo.mostrarConfirmacion(
      context,
      titulo: 'Ã‚Â¿Guardar sensor?',
      mensaje: 'El sensor quedarÃƒÂ¡ asociado a la zona ${widget.nombreZona}.',
    );
    if (!mounted || !ok) return;

    try {
      await _service.crearSensor(
        widget.zonaId,
        tipo: _tipo,
        etiqueta: _etiqueta.text,
        descripcion: _descripcion.text,
        identificadorSenal: _identificador.text,
        numeroSerie: _numeroSerie.text,
        estado: _estado,
      );
    } on MonitoreoException catch (e) {
      if (!mounted) return;
      await ArgosDialogo.mostrar(
        context,
        titulo: 'No se pudo guardar',
        mensaje: e.mensaje,
        tipo: TipoDialogoArgos.error,
      );
      return;
    }
    if (!mounted) return;
    await ArgosDialogo.mostrar(
      context,
      titulo: 'Sensor guardado',
      mensaje: 'El sensor fue registrado correctamente.',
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
              'Agregar sensor',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Zona ${widget.nombreZona}',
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
                      'Datos del sensor',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF111827),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Asocia el sensor a la zona ${widget.nombreZona}. '
                      'Revisa su identificador antes de guardar.',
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
                            label: 'Etiqueta',
                            requerido: true,
                            controller: _etiqueta,
                            hint: 'Ej. Sensor de movimiento',
                            validator: (v) =>
                                (v == null || v.trim().isEmpty)
                                    ? 'Obligatorio'
                                    : null,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _Dropdown(
                            label: 'Tipo de sensor',
                            requerido: true,
                            opciones: _opcionesTipo,
                            valorActual: _tipo,
                            onCambiado: (v) {
                              if (v != null) setState(() => _tipo = v);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    Row(
                      children: [
                        Expanded(
                          child: _Campo(
                            label: 'Identificador de seÃƒÂ±ales',
                            requerido: true,
                            controller: _identificador,
                            hint: 'Ej. 5-04',
                            validator: (v) =>
                                (v == null || v.trim().isEmpty)
                                    ? 'Obligatorio'
                                    : null,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _Campo(
                            label: 'NÃƒÂºmero de serie (opcional)',
                            controller: _numeroSerie,
                            hint: 'NÃƒÂºmero de serie del equipo',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    _Campo(
                      label: 'DescripciÃƒÂ³n',
                      requerido: true,
                      controller: _descripcion,
                      hint: 'QuÃƒÂ© vigila este sensor',
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Obligatorio' : null,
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
                      children: [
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
                            'Guardar sensor',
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
          style: const TextStyle(fontSize: 14, color: Color(0xFF111827)),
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
