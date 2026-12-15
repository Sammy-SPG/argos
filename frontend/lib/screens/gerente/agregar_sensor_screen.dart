import 'package:frontend/screens/gerente/gerente_base_structure.dart';
import 'package:frontend/services/gerente/monitoreo_service.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

// Alta de un sensor en la zona indicada.
class AgregarSensorScreen extends StatefulWidget {
  const AgregarSensorScreen({
    super.key,
    required this.controlador,
    required this.zonaId,
    required this.nombreZona,
  });

  final ControladorSesion controlador;
  final int zonaId;
  final String nombreZona;

  @override
  State<AgregarSensorScreen> createState() => _AgregarSensorScreenState();
}

class _AgregarSensorScreenState extends State<AgregarSensorScreen> {
  late final MonitoreoService _service;

  final TextEditingController _etiqueta = TextEditingController();
  final TextEditingController _identificador = TextEditingController();
  final TextEditingController _numeroSerie = TextEditingController();
  final TextEditingController _descripcion = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  String _tipoSensor = 'Movimiento';
  String _estadoSensor = 'Activo';

  static const List<String> _opcionesTipo = [
    'Movimiento',
    'Apertura de puerta',
    'Humo',
    'Temperatura',
    'Vibración',
    'Otro',
  ];

  static const List<String> _opcionesEstado = [
    'Activo',
    'Inactivo',
    'Mantenimiento',
  ];

  @override
  void initState() {
    super.initState();
    _service = MonitoreoService(
      token: widget.controlador.token ?? '',
      sucursalId: widget.controlador.sesion?.sucursalId ?? 0,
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
    final confirmado = await ArgosDialogo.mostrarConfirmacion(
      context,
      titulo: '¿Guardar sensor?',
      mensaje: 'El sensor quedará asociado a la zona ${widget.nombreZona}.',
    );
    if (!mounted || !confirmado) return;

    try {
      await _service.crearSensor(
        widget.zonaId,
        tipo: _tipoSensor,
        etiqueta: _etiqueta.text,
        descripcion: _descripcion.text,
        identificadorSenal: _identificador.text,
        numeroSerie: _numeroSerie.text,
        estado: _estadoSensor,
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
    return GerenteBaseStructure(
      controlador: widget.controlador,
      itemActivo: 4,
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

            _TarjetaDatosSensor(
              formKey: _formKey,
              etiqueta: _etiqueta,
              identificador: _identificador,
              numeroSerie: _numeroSerie,
              descripcion: _descripcion,
              tipoSensor: _tipoSensor,
              estadoSensor: _estadoSensor,
              opcionesTipo: _opcionesTipo,
              opcionesEstado: _opcionesEstado,
              nombreZona: widget.nombreZona,
              onTipoCambiado: (v) {
                if (v != null) setState(() => _tipoSensor = v);
              },
              onEstadoCambiado: (v) {
                if (v != null) setState(() => _estadoSensor = v);
              },
              onGuardar: _guardar,
            ),
          ],
        ),
      ),
    );
  }
}

// Datos del sensor nuevo.
class _TarjetaDatosSensor extends StatelessWidget {
  const _TarjetaDatosSensor({
    required this.formKey,
    required this.etiqueta,
    required this.identificador,
    required this.numeroSerie,
    required this.descripcion,
    required this.tipoSensor,
    required this.estadoSensor,
    required this.opcionesTipo,
    required this.opcionesEstado,
    required this.nombreZona,
    required this.onTipoCambiado,
    required this.onEstadoCambiado,
    required this.onGuardar,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController etiqueta;
  final TextEditingController identificador;
  final TextEditingController numeroSerie;
  final TextEditingController descripcion;
  final String tipoSensor;
  final String estadoSensor;
  final List<String> opcionesTipo;
  final List<String> opcionesEstado;
  final String nombreZona;
  final ValueChanged<String?> onTipoCambiado;
  final ValueChanged<String?> onEstadoCambiado;
  final VoidCallback onGuardar;

  static String? _validarObligatorio(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Este campo es obligatorio.';
    }
    return null;
  }

  static String? _validarIdentificador(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    if (!RegExp(r'^[a-zA-Z0-9\-]+$').hasMatch(value.trim())) {
      return 'Solo se permiten letras, números y guiones.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Form(
        key: formKey,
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
              'Asocia el sensor a la zona $nombreZona. '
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
                  child: _CampoTexto(
                    label: 'Etiqueta',
                    requerido: true,
                    controller: etiqueta,
                    hint: 'Ej. Sensor de movimiento',
                    validator: _validarObligatorio,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _CampoDropdown(
                    label: 'Tipo de sensor',
                    requerido: true,
                    opciones: opcionesTipo,
                    valorActual: tipoSensor,
                    onCambiado: onTipoCambiado,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: _CampoTexto(
                    label: 'Identificador de señales (opcional)',
                    controller: identificador,
                    hint: 'Ej. 5-04',
                    validator: _validarIdentificador,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _CampoTexto(
                    label: 'Número de serie (opcional)',
                    controller: numeroSerie,
                    hint: 'Número de serie del equipo',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            _CampoTexto(
              label: 'Descripción',
              requerido: true,
              controller: descripcion,
              hint: 'Qué vigila este sensor dentro de la zona',
              validator: _validarObligatorio,
            ),
            const SizedBox(height: 14),

            _CampoDropdown(
              label: 'Estado',
              requerido: true,
              opciones: opcionesEstado,
              valorActual: estadoSensor,
              onCambiado: onEstadoCambiado,
            ),
            const SizedBox(height: 24),

            Wrap(
              spacing: 12,
              runSpacing: 10,
              children: [
                ElevatedButton(
                  onPressed: onGuardar,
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
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),
                TextButton(
                  onPressed: () async {
                    final confirmado = await ArgosDialogo.mostrarConfirmacion(
                      context,
                      titulo: '¿Cancelar?',
                      mensaje: 'Se perderán los datos ingresados.',
                      tipo: TipoDialogoArgos.cancelado,
                    );
                    if (context.mounted && confirmado) {
                      Navigator.of(context).pop();
                    }
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: kTextoSecundario,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  child: const Text('Cancelar', style: TextStyle(fontSize: 13)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Campos reutilizables.
class _CampoTexto extends StatelessWidget {
  const _CampoTexto({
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

class _CampoDropdown extends StatelessWidget {
  const _CampoDropdown({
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
