import 'package:frontend/screens/gerente/gerente_base_structure.dart';
import 'package:frontend/screens/gerente/historial_eventos_screen.dart';
import 'package:frontend/screens/gerente/particiones_screen.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

//Principal
class DatosHorarioScreen extends StatefulWidget {
  const DatosHorarioScreen({super.key, required this.controlador});

  final ControladorSesion controlador;

  @override
  State<DatosHorarioScreen> createState() => _DatosHorarioScreenState();
}

class _DatosHorarioScreenState extends State<DatosHorarioScreen> {
  //  Controladores de los campos editables 
  // Inicializar con datos reales del API (ControladorDatosHorario)
  final TextEditingController _nombre    = TextEditingController();
  final TextEditingController _direccion = TextEditingController();
  final TextEditingController _ciudad    = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  String _zonaHoraria = 'America/Mexico_City';

  @override
  void initState() {
    super.initState();
    _nombre.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _nombre.dispose();
    _direccion.dispose();
    _ciudad.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GerenteBaseStructure(
      controlador: widget.controlador,
      itemActivo: 2,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(32, 32, 32, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Título y subtítulo 
            const Text(
              'Datos y horarios',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Sucursal Centro · Datos locales y horario de operación',
              style: TextStyle(fontSize: 13, color: kTextoSecundario),
            ),
            const SizedBox(height: 14),

            // Badge de estado 
            const BadgeVerde(texto: 'Sucursal activa'),
            const SizedBox(height: 20),

            // Tarjeta de datos de la sucursal 
            _TarjetaDatosSucursal(
              formKey: _formKey,
              nombre: _nombre,
              direccion: _direccion,
              ciudad: _ciudad,
              zonaHoraria: _zonaHoraria,
              onZonaHorariaCambiada: (v) {
                if (v != null) setState(() => _zonaHoraria = v);
              },
            ),
            const SizedBox(height: 20),

            // Tarjeta de horario semanal 
            const _TarjetaHorarioSemanal(),
            const SizedBox(height: 24),

            // Fila de botones de acción 
            _FilaBotonesAccion(
              controlador: widget.controlador,
              formKey: _formKey,
              nombreCtrl: _nombre,
            ),
          ],
        ),
      ),
    );
  }
}

//Datos de la sucursal
class _TarjetaDatosSucursal extends StatelessWidget {
  const _TarjetaDatosSucursal({
    required this.formKey,
    required this.nombre,
    required this.direccion,
    required this.ciudad,
    required this.zonaHoraria,
    required this.onZonaHorariaCambiada,
  });

  final GlobalKey<FormState>  formKey;
  final TextEditingController nombre;
  final TextEditingController direccion;
  final TextEditingController ciudad;
  final String zonaHoraria;
  final ValueChanged<String?> onZonaHorariaCambiada;

  static String? _validarObligatorio(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Este campo es obligatorio.';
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
              'Sucursal Centro',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 20),

            // Nombre y Dirección
            Row(
              children: [
                Expanded(
                  child: _CampoTexto(
                    label: 'Nombre',
                    requerido: true,
                    controller: nombre,
                    hint: 'Nombre de la sucursal',
                    validator: _validarObligatorio,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _CampoTexto(
                    label: 'Dirección',
                    requerido: true,
                    controller: direccion,
                    hint: 'Calle, número, colonia',
                    validator: _validarObligatorio,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Ciudad / Estado y Zona horaria
            Row(
              children: [
                Expanded(
                  child: _CampoTexto(
                    label: 'Ciudad / Estado',
                    requerido: true,
                    controller: ciudad,
                    hint: 'Ciudad de México',
                    validator: _validarObligatorio,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _CampoDropdown(
                    label: 'Zona horaria',
                    requerido: true,
                    opciones: const ['America/Mexico_City'],
                    valorActual: zonaHoraria,
                    // Solo hay una opción, el campo queda efectivamente de solo lectura.
                    onCambiado: onZonaHorariaCambiada,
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

//Horario Semanal
class _TarjetaHorarioSemanal extends StatefulWidget {
  const _TarjetaHorarioSemanal();

  @override
  State<_TarjetaHorarioSemanal> createState() => _TarjetaHorarioSemanalState();
}

class _TarjetaHorarioSemanalState extends State<_TarjetaHorarioSemanal> {
  bool _editandoHorario = false;

  // Controllers para edición 
  final List<TextEditingController> _apertura = [
    TextEditingController(text: '9:00 h'),
    TextEditingController(text: '9:00 h'),
    TextEditingController(text: '—'),
  ];
  final List<TextEditingController> _cierre = [
    TextEditingController(text: '18:00 h'),
    TextEditingController(text: '14:00 h'),
    TextEditingController(text: '—'),
  ];

  static const List<String> _dias = [
    'Lunes a viernes',
    'Sábado',
    'Domingo',
  ];
  static const List<String> _tipos = [
    'Laborable',
    'Laborable',
    'No laborable',
  ];

  @override
  void dispose() {
    for (final c in _apertura) { c.dispose(); }
    for (final c in _cierre) { c.dispose(); }
    super.dispose();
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Horario semanal',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 16),

          // Encabezados de la tabla 
          const Row(
            children: [
              Expanded(
                flex: 3,
                child: Text(
                  'Días',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: kTextoSecundario,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'Apertura',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: kTextoSecundario,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'Cierre',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: kTextoSecundario,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'Tipo de día',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: kTextoSecundario,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 16),

          //  Filas de horario 
          for (int i = 0; i < _dias.length; i++) ...[
            if (i > 0) const Divider(height: 12),
            _editandoHorario
                ? _FilaHorarioEditable(
                    dias:      _dias[i],
                    apertura:  _apertura[i],
                    cierre:    _cierre[i],
                    tipo:      _tipos[i],
                  )
                : _FilaHorario(
                    dias:     _dias[i],
                    apertura: _apertura[i].text,
                    cierre:   _cierre[i].text,
                    tipo:     _tipos[i],
                  ),
          ],
          const SizedBox(height: 16),

          // Botones de horario 
          if (_editandoHorario)
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                ElevatedButton(
                  onPressed: () async {
                    setState(() => _editandoHorario = false);
                    await ArgosDialogo.mostrar(
                      context,
                      titulo:  'Horario guardado',
                      mensaje: 'El horario semanal fue actualizado.',
                      tipo:    TipoDialogoArgos.exito,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kBotonColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 10,
                    ),
                    elevation: 1,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: const Text(
                    'Guardar horario',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),
                OutlinedButton(
                  onPressed: () => setState(() => _editandoHorario = false),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF374151),
                    side: const BorderSide(color: Color(0xFFD1D5DB)),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: const Text('Cancelar', style: TextStyle(fontSize: 13)),
                ),
              ],
            )
          else
            OutlinedButton(
              onPressed: () => setState(() => _editandoHorario = true),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF374151),
                side: const BorderSide(color: Color(0xFFD1D5DB)),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              child: const Text('Editar horario', style: TextStyle(fontSize: 13)),
            ),
        ],
      ),
    );
  }
}

// Fila de la tabla de horario semanal (lectura)
class _FilaHorario extends StatelessWidget {
  const _FilaHorario({
    required this.dias,
    required this.apertura,
    required this.cierre,
    required this.tipo,
  });

  final String dias;
  final String apertura;
  final String cierre;
  final String tipo;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: Text(
            dias,
            style: const TextStyle(fontSize: 13, color: Color(0xFF111827)),
          ),
        ),
        Expanded(
          flex: 2,
          child: Text(
            apertura,
            style: const TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
        ),
        Expanded(
          flex: 2,
          child: Text(
            cierre,
            style: const TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
        ),
        Expanded(
          flex: 2,
          child: Text(
            tipo,
            style: const TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
        ),
      ],
    );
  }
}

// Fila de la tabla de horario semanal (edicion)
class _FilaHorarioEditable extends StatelessWidget {
  const _FilaHorarioEditable({
    required this.dias,
    required this.apertura,
    required this.cierre,
    required this.tipo,
  });

  final String dias;
  final TextEditingController apertura;
  final TextEditingController cierre;
  final String tipo;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(6),
      borderSide: const BorderSide(color: Color(0xFFCED4DA)),
    );
    final focusedBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(6),
      borderSide: const BorderSide(color: kBotonColor, width: 1.5),
    );
    const inputDeco = InputDecoration(
      hintText: '09:00 h',
      hintStyle: TextStyle(color: Color(0xFFADB5BD), fontSize: 13),
      contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      isDense: true,
    );

    return Row(
      children: [
        Expanded(
          flex: 3,
          child: Text(
            dias,
            style: const TextStyle(fontSize: 13, color: Color(0xFF111827)),
          ),
        ),
        Expanded(
          flex: 2,
          child: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextFormField(
              controller: apertura,
              style: const TextStyle(fontSize: 13),
              decoration: inputDeco.copyWith(
                enabledBorder: border,
                focusedBorder: focusedBorder,
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ),
        ),
        Expanded(
          flex: 2,
          child: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextFormField(
              controller: cierre,
              style: const TextStyle(fontSize: 13),
              decoration: inputDeco.copyWith(
                enabledBorder: border,
                focusedBorder: focusedBorder,
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ),
        ),
        Expanded(
          flex: 2,
          child: Text(
            tipo,
            style: const TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
        ),
      ],
    );
  }
}

// Botones de accion
class _FilaBotonesAccion extends StatelessWidget {
  const _FilaBotonesAccion({
    required this.controlador,
    required this.formKey,
    required this.nombreCtrl,
  });

  final ControladorSesion    controlador;
  final GlobalKey<FormState> formKey;
  final TextEditingController nombreCtrl;

  void _confirmarDesactivar(BuildContext context) async {
    final confirmado = await ArgosDialogo.mostrarConfirmacion(
      context,
      titulo: '¿Está seguro de desactivar la sucursal?',
      mensaje: 'La sucursal quedará inactiva.',
      tipo: TipoDialogoArgos.error,
    );
    if (!context.mounted) return;
    if (confirmado) {
      // Llamar al API para desactivar la sucursal
      await ArgosDialogo.mostrar(
        context,
        titulo: 'Sucursal desactivada',
        mensaje: 'La sucursal fue desactivada correctamente.',
        tipo: TipoDialogoArgos.exito,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 10,
      children: [
        // Guardar cambios
        ElevatedButton(
          onPressed: () async {
            if (!formKey.currentState!.validate()) return;
            final confirmado = await ArgosDialogo.mostrarConfirmacion(
              context,
              titulo: '¿Desea guardar los cambios?',
              mensaje:
                  'Los cambios se aplicarán a los datos de la sucursal.',
            );
            if (!context.mounted) return;
            if (confirmado) {
              // llamar al API para guardar los datos (ControladorDatosHorario)
              await ArgosDialogo.mostrar(
                context,
                titulo: 'Cambios guardados',
                mensaje:
                    'Los datos de la sucursal se actualizaron correctamente.',
                tipo: TipoDialogoArgos.exito,
              );
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: kBotonColor,
            foregroundColor: Colors.white,
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          child: const Text(
            'Guardar cambios',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ),

        // Desactivar sucursal
        OutlinedButton(
          onPressed: nombreCtrl.text.trim().isNotEmpty
              ? () => _confirmarDesactivar(context)
              : null,
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFFDC2626),
            side: const BorderSide(color: Color(0xFFFCA5A5)),
            backgroundColor: const Color(0xFFFFF1F2),
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          child: const Text(
            'Desactivar sucursal',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          ),
        ),

        // Zonas y equipos
        OutlinedButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) =>
                  ParticionesScreen(controlador: controlador),
            ),
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF374151),
            side: const BorderSide(color: Color(0xFFD1D5DB)),
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          child: const Text('Zonas y equipos', style: TextStyle(fontSize: 13)),
        ),

        // Ver historial
        OutlinedButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) =>
                  HistorialEventosScreen(controlador: controlador),
            ),
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF374151),
            side: const BorderSide(color: Color(0xFFD1D5DB)),
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          child: const Text('Ver historial', style: TextStyle(fontSize: 13)),
        ),
      ],
    );
  }
}

//Formularios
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
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF111827),
          ),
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
              borderSide:
                  const BorderSide(color: kBotonColor, width: 1.5),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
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
              borderSide:
                  const BorderSide(color: kBotonColor, width: 1.5),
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
