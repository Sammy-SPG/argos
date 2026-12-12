import 'package:frontend/screens/gerente/gerente_base_structure.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

class AgregarCamaraScreen extends StatefulWidget {
  const AgregarCamaraScreen({
    super.key,
    required this.controlador,
    required this.nombreZona,
    required this.estadoZona,
  });

  final ControladorSesion controlador;
  final String            nombreZona;
  final String            estadoZona;

  @override
  State<AgregarCamaraScreen> createState() => _AgregarCamaraScreenState();
}

class _AgregarCamaraScreenState extends State<AgregarCamaraScreen> {
  final TextEditingController _identificador = TextEditingController();
  final TextEditingController _ubicacion     = TextEditingController();
  final TextEditingController _url           = TextEditingController();
  final TextEditingController _prioridad     = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _identificador.dispose();
    _ubicacion.dispose();
    _url.dispose();
    _prioridad.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GerenteBaseStructure(
      controlador: widget.controlador,
      itemActivo:  3,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(32, 32, 32, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Agregar cámara',
              style: TextStyle(
                fontSize:   28,
                fontWeight: FontWeight.bold,
                color:      Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Zona ${widget.nombreZona} · ${widget.estadoZona}',
              style: const TextStyle(fontSize: 13, color: kTextoSecundario),
            ),
            const SizedBox(height: 24),

            _TarjetaDatosCamara(
              formKey:       _formKey,
              identificador: _identificador,
              ubicacion:     _ubicacion,
              url:           _url,
              prioridad:     _prioridad,
              nombreZona:    widget.nombreZona,
            ),
          ],
        ),
      ),
    );
  }
}

//Datos de la camara
class _TarjetaDatosCamara extends StatelessWidget {
  const _TarjetaDatosCamara({
    required this.formKey,
    required this.identificador,
    required this.ubicacion,
    required this.url,
    required this.prioridad,
    required this.nombreZona,
  });

  final GlobalKey<FormState>  formKey;
  final TextEditingController identificador;
  final TextEditingController ubicacion;
  final TextEditingController url;
  final TextEditingController prioridad;
  final String                nombreZona;

  static String? _validarObligatorio(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Este campo es obligatorio.';
    }
    return null;
  }

  static String? _validarUrl(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Este campo es obligatorio.';
    }
    final v = value.trim();
    if (!v.startsWith('rtsp://') && !v.startsWith('http://')) {
      return 'La URL debe comenzar con rtsp:// o http://';
    }
    return null;
  }

  static String? _validarPrioridad(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Este campo es obligatorio.';
    }
    final n = int.tryParse(value.trim());
    if (n == null || n <= 0) {
      return 'Debe ser un número entero positivo.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color:        Colors.white,
        borderRadius: BorderRadius.circular(10),
        border:       Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Datos de la cámara',
              style: TextStyle(
                fontSize:   16,
                fontWeight: FontWeight.bold,
                color:      Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Asocia la cámara a la zona $nombreZona. '
              'Verifica la URL de transmisión antes de guardar.',
              style: const TextStyle(
                fontSize: 13,
                color:    kTextoSecundario,
                height:   1.4,
              ),
            ),
            const SizedBox(height: 20),

            // Identificador y Ubicación
            Row(
              children: [
                Expanded(
                  child: _CampoTexto(
                    label:     'Identificador',
                    requerido: true,
                    controller: identificador,
                    hint:      'Ej. CAM-01',
                    validator: _validarObligatorio,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _CampoTexto(
                    label:     'Dirección / Ubicación',
                    requerido: true,
                    controller: ubicacion,
                    hint:      'Ej. Acceso principal',
                    validator: _validarObligatorio,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // URL de transmisión
            _CampoTexto(
              label:     'URL de transmisión',
              requerido: true,
              controller: url,
              hint:      'rtsp://192.168.1.100/stream',
              validator: _validarUrl,
            ),
            const SizedBox(height: 14),

            // Prioridad
            _CampoTexto(
              label:     'Prioridad',
              requerido: true,
              controller: prioridad,
              hint:      'Ej. 1',
              validator: _validarPrioridad,
              soloNumeros: true,
            ),
            const SizedBox(height: 24),

            // Botones de acción
            Wrap(
              spacing:    12,
              runSpacing: 10,
              children: [
                // Guardar cámara
                ElevatedButton(
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    final confirmado = await ArgosDialogo.mostrarConfirmacion(
                      context,
                      titulo:  '¿Guardar cámara?',
                      mensaje: 'La cámara quedará asociada a la zona $nombreZona.',
                    );
                    if (!context.mounted) return;
                    if (confirmado) {
                      // Llamar al API para guardar la cámara
                      await ArgosDialogo.mostrar(
                        context,
                        titulo:  'Cámara guardada',
                        mensaje: 'La cámara fue registrada correctamente.',
                        tipo:    TipoDialogoArgos.exito,
                      );
                      if (!context.mounted) return;
                      Navigator.of(context).pop();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kBotonColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 12,
                    ),
                    elevation: 1,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: const Text(
                    'Guardar cámara',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),

                // Cancelar
                TextButton(
                  onPressed: () async {
                    final confirmado = await ArgosDialogo.mostrarConfirmacion(
                      context,
                      titulo:  '¿Cancelar?',
                      mensaje: 'Se perderán los datos ingresados.',
                      tipo:    TipoDialogoArgos.cancelado,
                    );
                    if (!context.mounted) return;
                    if (confirmado) Navigator.of(context).pop();
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: kTextoSecundario,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12,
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

//Formularios
class _CampoTexto extends StatelessWidget {
  const _CampoTexto({
    required this.label,
    required this.controller,
    this.requerido   = false,
    this.hint,
    this.validator,
    this.soloNumeros = false,
  });

  final String                         label;
  final TextEditingController          controller;
  final bool                           requerido;
  final String?                        hint;
  final String? Function(String?)?     validator;
  final bool                           soloNumeros;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label,
            style: const TextStyle(
              fontSize:   13,
              fontWeight: FontWeight.w600,
              color:      Color(0xFF374151),
            ),
            children: requerido
                ? const [
                    TextSpan(
                      text:  ' *',
                      style: TextStyle(color: Colors.red),
                    ),
                  ]
                : [],
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller:  controller,
          validator:   validator,
          keyboardType: soloNumeros
              ? TextInputType.number
              : TextInputType.text,
          style: const TextStyle(fontSize: 14, color: Color(0xFF111827)),
          decoration: InputDecoration(
            hintText:  hint,
            hintStyle: const TextStyle(
              color: Color(0xFFADB5BD), fontSize: 14,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12, vertical: 12,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide:   const BorderSide(color: Color(0xFFCED4DA)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide:   const BorderSide(color: kBotonColor, width: 1.5),
            ),
            filled:    true,
            fillColor: Colors.white,
          ),
        ),
      ],
    );
  }
}
