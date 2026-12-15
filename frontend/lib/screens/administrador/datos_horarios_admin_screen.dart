import 'package:frontend/screens/administrador/admin_base_structure.dart';
import 'package:frontend/screens/administrador/contactos_admin_screen.dart';
import 'package:frontend/screens/administrador/historial_eventos_admin_screen.dart';
import 'package:frontend/screens/administrador/particiones_admin_screen.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

// Datos y horarios de una sucursal vista desde el administrador.
// Misma estructura que la del gerente, pero con sidebar de administrador/sucursal.
class DatosHorariosAdminScreen extends StatefulWidget {
  const DatosHorariosAdminScreen({
    super.key,
    required this.controlador,
    this.nombreSucursal = 'Sucursal Centro',
    this.sucursalId = 0,
  });

  final ControladorSesion controlador;
  final String nombreSucursal;
  final int sucursalId;

  @override
  State<DatosHorariosAdminScreen> createState() =>
      _DatosHorariosAdminScreenState();
}

class _DatosHorariosAdminScreenState extends State<DatosHorariosAdminScreen> {
  final TextEditingController _nombre = TextEditingController(text: 'Centro');
  final TextEditingController _direccion = TextEditingController(
    text: 'Calle de ejemplo, #100',
  );
  final TextEditingController _ciudad = TextEditingController(
    text: 'Ciudad de México',
  );
  final _formKey = GlobalKey<FormState>();
  String _zonaHoraria = 'America/Mexico_City';
  bool _editandoHorario = false;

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

  static const List<String> _dias = ['Lunes a viernes', 'Sábado', 'Domingo'];
  static const List<String> _tipos = ['Laborable', 'Laborable', 'No laborable'];

  @override
  void dispose() {
    _nombre.dispose();
    _direccion.dispose();
    _ciudad.dispose();
    for (final c in _apertura) {
      c.dispose();
    }
    for (final c in _cierre) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _guardarDatos() async {
    if (!_formKey.currentState!.validate()) return;
    final confirmado = await ArgosDialogo.mostrarConfirmacion(
      context,
      titulo: '¿Desea guardar los cambios?',
      mensaje: 'Los cambios se aplicarán a los datos de la sucursal.',
    );
    if (!mounted || !confirmado) return;
    await ArgosDialogo.mostrar(
      context,
      titulo: 'Cambios guardados',
      mensaje: 'Los datos de la sucursal se actualizaron correctamente.',
      tipo: TipoDialogoArgos.exito,
    );
  }

  Future<void> _guardarHorario() async {
    setState(() => _editandoHorario = false);
    await ArgosDialogo.mostrar(
      context,
      titulo: 'Horario guardado',
      mensaje: 'El horario semanal fue actualizado.',
      tipo: TipoDialogoArgos.exito,
    );
  }

  Future<void> _confirmarDesactivar() async {
    final confirmado = await ArgosDialogo.mostrarConfirmacion(
      context,
      titulo: '¿Está seguro de desactivar la sucursal?',
      mensaje: 'La sucursal quedará inactiva.',
      tipo: TipoDialogoArgos.error,
    );
    if (!mounted || !confirmado) return;
    await ArgosDialogo.mostrar(
      context,
      titulo: 'Sucursal desactivada',
      mensaje: 'La sucursal fue desactivada correctamente.',
      tipo: TipoDialogoArgos.exito,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AdminBaseStructure(
      controlador: widget.controlador,
      tipo: AdminSidebarTipo.sucursal,
      itemActivoSucursal: 4,
      nombreSucursal: widget.nombreSucursal,
      sucursalId: widget.sucursalId,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(32, 32, 32, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Datos y horarios',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${widget.nombreSucursal} · Datos locales y horario de operación',
              style: const TextStyle(fontSize: 13, color: kTextoSecundario),
            ),
            const SizedBox(height: 14),
            const BadgeVerde(texto: 'Sucursal activa'),
            const SizedBox(height: 20),

            // Tarjeta de datos.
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
                    Text(
                      widget.nombreSucursal,
                      style: const TextStyle(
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
                            label: 'Nombre',
                            requerido: true,
                            controller: _nombre,
                            hint: 'Nombre de la sucursal',
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Obligatorio'
                                : null,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _Campo(
                            label: 'Dirección',
                            requerido: true,
                            controller: _direccion,
                            hint: 'Calle, número, colonia',
                            validator: (v) => (v == null || v.trim().isEmpty)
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
                            label: 'Ciudad / Estado',
                            requerido: true,
                            controller: _ciudad,
                            hint: 'Ciudad de México',
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Obligatorio'
                                : null,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _CampoDropdownLocal(
                            label: 'Zona horaria',
                            requerido: true,
                            opciones: const ['America/Mexico_City'],
                            valorActual: _zonaHoraria,
                            onCambiado: (v) {
                              if (v != null) {
                                setState(() => _zonaHoraria = v);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Tarjeta de horario semanal.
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
                    'Horario semanal',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF111827),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Text('Días', style: _encabezado),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text('Apertura', style: _encabezado),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text('Cierre', style: _encabezado),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text('Tipo de día', style: _encabezado),
                      ),
                    ],
                  ),
                  const Divider(height: 16),
                  for (int i = 0; i < _dias.length; i++) ...[
                    if (i > 0) const Divider(height: 12),
                    _editandoHorario
                        ? _FilaHorarioEditable(
                            dias: _dias[i],
                            apertura: _apertura[i],
                            cierre: _cierre[i],
                            tipo: _tipos[i],
                          )
                        : _FilaHorario(
                            dias: _dias[i],
                            apertura: _apertura[i].text,
                            cierre: _cierre[i].text,
                            tipo: _tipos[i],
                          ),
                  ],
                  const SizedBox(height: 16),
                  if (_editandoHorario)
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        ElevatedButton(
                          onPressed: _guardarHorario,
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
                            'Guardar horario',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        OutlinedButton(
                          onPressed: () =>
                              setState(() => _editandoHorario = false),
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
                            'Cancelar',
                            style: TextStyle(fontSize: 13),
                          ),
                        ),
                      ],
                    )
                  else
                    OutlinedButton(
                      onPressed: () => setState(() => _editandoHorario = true),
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
                        'Editar horario',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Botones de acción.
            Wrap(
              spacing: 12,
              runSpacing: 10,
              children: [
                ElevatedButton(
                  onPressed: _guardarDatos,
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
                    'Guardar cambios',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),
                OutlinedButton(
                  onPressed: _confirmarDesactivar,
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
                    'Desactivar sucursal',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                ),
                OutlinedButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ContactosAdminScreen(
                        controlador: widget.controlador,
                        nombreSucursal: widget.nombreSucursal,
                        sucursalId: widget.sucursalId,
                      ),
                    ),
                  ),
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
                    'Contactos',
                    style: TextStyle(fontSize: 13),
                  ),
                ),
                OutlinedButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ParticionesAdminScreen(
                        controlador: widget.controlador,
                        nombreSucursal: widget.nombreSucursal,
                        sucursalId: widget.sucursalId,
                      ),
                    ),
                  ),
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
                    'Zonas y equipos',
                    style: TextStyle(fontSize: 13),
                  ),
                ),
                OutlinedButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => HistorialEventosAdminScreen(
                        controlador: widget.controlador,
                      ),
                    ),
                  ),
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
                    'Ver historial',
                    style: TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static const TextStyle _encabezado = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    color: kTextoSecundario,
  );
}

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

  static InputDecoration _deco(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Color(0xFFADB5BD), fontSize: 13),
    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    isDense: true,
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
  );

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
          child: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextFormField(
              controller: apertura,
              style: const TextStyle(fontSize: 13),
              decoration: _deco('09:00 h'),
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
              decoration: _deco('18:00 h'),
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

class _Campo extends StatelessWidget {
  const _Campo({
    required this.label,
    required this.controller,
    required this.hint,
    this.requerido = false,
    this.validator,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final bool requerido;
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
