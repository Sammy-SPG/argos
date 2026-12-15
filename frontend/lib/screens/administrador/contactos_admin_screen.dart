import 'package:frontend/screens/administrador/admin_base_structure.dart';
import 'package:frontend/services/gerente/contacto_service.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

// Contactos de sucursal Ã¢â‚¬â€ vista del administrador.
// Reutiliza ContactoService del gerente.
class ContactosAdminScreen extends StatefulWidget {
  const ContactosAdminScreen({
    super.key,
    required this.controlador,
    this.nombreSucursal = 'Sucursal Centro',
    this.sucursalId = 0,
  });

  final ControladorSesion controlador;
  final String nombreSucursal;
  final int sucursalId;

  @override
  State<ContactosAdminScreen> createState() => _ContactosAdminScreenState();
}

class _ContactosAdminScreenState extends State<ContactosAdminScreen> {
  late final ContactoService _service;

  bool _cargando = true;
  String? _error;
  List<ContactoSucursal> _contactos = [];

  bool _agregando = false;
  final _formAlta = GlobalKey<FormState>();
  final _ctrlNombre = TextEditingController();
  final _ctrlTelefono = TextEditingController();
  final _ctrlCorreo = TextEditingController();
  String _rolAlta = 'Emergencia';

  int? _idEditando;
  final _formEdicion = GlobalKey<FormState>();
  final _ctrlEditNombre = TextEditingController();
  final _ctrlEditTelefono = TextEditingController();
  final _ctrlEditCorreo = TextEditingController();
  String _rolEdicion = 'Emergencia';

  static const List<String> _opcionesRol = [
    'Emergencia',
    'Seguridad',
    'Administrativo',
  ];

  @override
  void initState() {
    super.initState();
    _service = ContactoService(
      token: widget.controlador.token ?? '',
      sucursalId: widget.sucursalId,
    );
    _cargar();
  }

  @override
  void dispose() {
    _ctrlNombre.dispose();
    _ctrlTelefono.dispose();
    _ctrlCorreo.dispose();
    _ctrlEditNombre.dispose();
    _ctrlEditTelefono.dispose();
    _ctrlEditCorreo.dispose();
    super.dispose();
  }

  Future<void> _cargar() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      _contactos = await _service.listar();
    } on ContactoException catch (e) {
      _error = e.mensaje;
    } catch (_) {
      _error = 'OcurriÃƒÂ³ un error inesperado.';
    }
    if (mounted) setState(() => _cargando = false);
  }

  Future<void> _guardarNuevo() async {
    if (!_formAlta.currentState!.validate()) return;
    try {
      await _service.crear(
        nombre: _ctrlNombre.text,
        telefono: _ctrlTelefono.text,
        rol: _rolAlta,
        correo: _ctrlCorreo.text,
      );
    } on ContactoException catch (e) {
      if (!mounted) return;
      await ArgosDialogo.mostrar(
        context,
        titulo: 'No se pudo crear',
        mensaje: e.mensaje,
        tipo: TipoDialogoArgos.error,
      );
      return;
    }
    if (!mounted) return;
    setState(() {
      _agregando = false;
      _ctrlNombre.clear();
      _ctrlTelefono.clear();
      _ctrlCorreo.clear();
      _rolAlta = 'Emergencia';
    });
    await ArgosDialogo.mostrar(
      context,
      titulo: 'Contacto creado',
      mensaje: 'El contacto quedÃƒÂ³ asociado a la sucursal.',
      tipo: TipoDialogoArgos.exito,
    );
    await _cargar();
  }

  void _iniciarEdicion(ContactoSucursal contacto) {
    setState(() {
      _idEditando = contacto.id;
      _ctrlEditNombre.text = contacto.nombre;
      _ctrlEditTelefono.text = contacto.telefono;
      _ctrlEditCorreo.text = contacto.correo ?? '';
      _rolEdicion = contacto.rolEtiqueta;
    });
  }

  Future<void> _guardarEdicion(int id) async {
    if (!_formEdicion.currentState!.validate()) return;
    try {
      await _service.actualizar(
        id,
        nombre: _ctrlEditNombre.text,
        telefono: _ctrlEditTelefono.text,
        rol: _rolEdicion,
        correo: _ctrlEditCorreo.text,
      );
    } on ContactoException catch (e) {
      if (!mounted) return;
      await ArgosDialogo.mostrar(
        context,
        titulo: 'No se pudo actualizar',
        mensaje: e.mensaje,
        tipo: TipoDialogoArgos.error,
      );
      return;
    }
    if (!mounted) return;
    setState(() => _idEditando = null);
    await ArgosDialogo.mostrar(
      context,
      titulo: 'Contacto actualizado',
      mensaje: 'Los cambios fueron guardados correctamente.',
      tipo: TipoDialogoArgos.exito,
    );
    await _cargar();
  }

  Future<void> _retirar(ContactoSucursal contacto) async {
    final confirmado = await ArgosDialogo.mostrarConfirmacion(
      context,
      titulo: 'Ã‚Â¿Retirar el contacto?',
      mensaje:
          '${contacto.nombre} dejarÃƒÂ¡ de estar disponible para la sucursal.',
      tipo: TipoDialogoArgos.error,
    );
    if (!mounted || !confirmado) return;
    try {
      await _service.retirar(contacto.id);
    } on ContactoException catch (e) {
      if (!mounted) return;
      await ArgosDialogo.mostrar(
        context,
        titulo: 'No se pudo retirar',
        mensaje: e.mensaje,
        tipo: TipoDialogoArgos.error,
      );
      return;
    }
    if (!mounted) return;
    await ArgosDialogo.mostrar(
      context,
      titulo: 'Contacto retirado',
      mensaje: 'El contacto fue retirado de la sucursal.',
      tipo: TipoDialogoArgos.exito,
    );
    await _cargar();
  }

  @override
  Widget build(BuildContext context) {
    return AdminBaseStructure(
      controlador: widget.controlador,
      tipo: AdminSidebarTipo.sucursal,
      itemActivoSucursal: 4,
      nombreSucursal: widget.nombreSucursal,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(32, 32, 32, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Contactos',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${widget.nombreSucursal} Ã‚Â· Contactos para atenciÃƒÂ³n de eventos',
              style: const TextStyle(fontSize: 13, color: kTextoSecundario),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _agregando
                  ? null
                  : () => setState(() => _agregando = true),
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
                '+ Agregar contacto',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 20),
            if (_cargando)
              const Center(child: CircularProgressIndicator())
            else if (_error != null)
              Text(
                _error!,
                style: const TextStyle(fontSize: 13, color: Color(0xFFDC2626)),
              )
            else ...[
              if (_agregando) ...[
                _TarjetaAlta(
                  formKey: _formAlta,
                  ctrlNombre: _ctrlNombre,
                  ctrlTelefono: _ctrlTelefono,
                  ctrlCorreo: _ctrlCorreo,
                  rol: _rolAlta,
                  opcionesRol: _opcionesRol,
                  onRolCambiado: (v) {
                    if (v != null) setState(() => _rolAlta = v);
                  },
                  onGuardar: _guardarNuevo,
                  onCancelar: () => setState(() => _agregando = false),
                ),
                const SizedBox(height: 20),
              ],
              _TarjetaLista(
                contactos: _contactos,
                idEditando: _idEditando,
                formEdicion: _formEdicion,
                ctrlEditNombre: _ctrlEditNombre,
                ctrlEditTelefono: _ctrlEditTelefono,
                ctrlEditCorreo: _ctrlEditCorreo,
                rolEdicion: _rolEdicion,
                opcionesRol: _opcionesRol,
                onRolEdicionCambiado: (v) {
                  if (v != null) setState(() => _rolEdicion = v);
                },
                onIniciarEdicion: _iniciarEdicion,
                onGuardarEdicion: _guardarEdicion,
                onCancelarEdicion: () => setState(() => _idEditando = null),
                onRetirar: _retirar,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TarjetaAlta extends StatelessWidget {
  const _TarjetaAlta({
    required this.formKey,
    required this.ctrlNombre,
    required this.ctrlTelefono,
    required this.ctrlCorreo,
    required this.rol,
    required this.opcionesRol,
    required this.onRolCambiado,
    required this.onGuardar,
    required this.onCancelar,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController ctrlNombre;
  final TextEditingController ctrlTelefono;
  final TextEditingController ctrlCorreo;
  final String rol;
  final List<String> opcionesRol;
  final ValueChanged<String?> onRolCambiado;
  final VoidCallback onGuardar;
  final VoidCallback onCancelar;

  static String? _validarNombre(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Obligatorio' : null;
  static String? _validarTelefono(String? v) =>
      (v == null || !RegExp(r'^\d{10}$').hasMatch(v.trim()))
          ? '10 dÃƒÂ­gitos'
          : null;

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
              'Nuevo contacto',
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
                    label: 'Nombre',
                    requerido: true,
                    controller: ctrlNombre,
                    hint: 'Nombre del contacto',
                    validator: _validarNombre,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _Campo(
                    label: 'TelÃƒÂ©fono',
                    requerido: true,
                    controller: ctrlTelefono,
                    hint: '10 dÃƒÂ­gitos',
                    validator: _validarTelefono,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _Campo(
                    label: 'Correo (opcional)',
                    controller: ctrlCorreo,
                    hint: 'correo@ejemplo.com',
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _CampoDropdown(
                    label: 'Rol',
                    requerido: true,
                    opciones: opcionesRol,
                    valorActual: rol,
                    onCambiado: onRolCambiado,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 10,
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
                    'Guardar contacto',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),
                OutlinedButton(
                  onPressed: onCancelar,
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

class _TarjetaLista extends StatelessWidget {
  const _TarjetaLista({
    required this.contactos,
    required this.idEditando,
    required this.formEdicion,
    required this.ctrlEditNombre,
    required this.ctrlEditTelefono,
    required this.ctrlEditCorreo,
    required this.rolEdicion,
    required this.opcionesRol,
    required this.onRolEdicionCambiado,
    required this.onIniciarEdicion,
    required this.onGuardarEdicion,
    required this.onCancelarEdicion,
    required this.onRetirar,
  });

  final List<ContactoSucursal> contactos;
  final int? idEditando;
  final GlobalKey<FormState> formEdicion;
  final TextEditingController ctrlEditNombre;
  final TextEditingController ctrlEditTelefono;
  final TextEditingController ctrlEditCorreo;
  final String rolEdicion;
  final List<String> opcionesRol;
  final ValueChanged<String?> onRolEdicionCambiado;
  final void Function(ContactoSucursal) onIniciarEdicion;
  final Future<void> Function(int) onGuardarEdicion;
  final VoidCallback onCancelarEdicion;
  final Future<void> Function(ContactoSucursal) onRetirar;

  static InputDecoration _deco(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFFADB5BD), fontSize: 13),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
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
            'Contactos de la sucursal',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 16),
          const Row(
            children: [
              Expanded(flex: 3, child: Text('Contacto', style: _enc)),
              Expanded(flex: 2, child: Text('TelÃƒÂ©fono', style: _enc)),
              Expanded(flex: 2, child: Text('Rol', style: _enc)),
              Expanded(flex: 3, child: Text('Acciones', style: _enc)),
            ],
          ),
          const Divider(height: 16),
          if (contactos.isEmpty)
            const Text(
              'No hay contactos activos.',
              style: TextStyle(fontSize: 13, color: kTextoSecundario),
            ),
          for (int i = 0; i < contactos.length; i++) ...[
            if (i > 0) const Divider(height: 12),
            if (idEditando == contactos[i].id)
              Form(
                key: formEdicion,
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: TextFormField(
                              controller: ctrlEditNombre,
                              style: const TextStyle(fontSize: 13),
                              decoration: _deco('Nombre'),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: TextFormField(
                              controller: ctrlEditTelefono,
                              style: const TextStyle(fontSize: 13),
                              decoration: _deco('TelÃƒÂ©fono'),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: DropdownButtonFormField<String>(
                              initialValue: rolEdicion,
                              decoration: _deco('Rol'),
                              style: const TextStyle(fontSize: 13),
                              items: opcionesRol
                                  .map((op) => DropdownMenuItem(
                                        value: op,
                                        child: Text(op),
                                      ))
                                  .toList(),
                              onChanged: onRolEdicionCambiado,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Wrap(
                            spacing: 8,
                            children: [
                              ElevatedButton(
                                onPressed: () =>
                                    onGuardarEdicion(contactos[i].id),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: kBotonColor,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  elevation: 1,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                                child: const Text(
                                  'Guardar',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ),
                              OutlinedButton(
                                onPressed: onCancelarEdicion,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFF374151),
                                  side: const BorderSide(
                                    color: Color(0xFFD1D5DB),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                                child: const Text(
                                  'Cancelar',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              )
            else
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Text(
                      contactos[i].nombre,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF111827),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      contactos[i].telefono,
                      style: const TextStyle(
                        fontSize: 13,
                        color: kTextoSecundario,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: BadgeAzul(texto: contactos[i].rolEtiqueta),
                  ),
                  Expanded(
                    flex: 3,
                    child: Wrap(
                      spacing: 8,
                      children: [
                        OutlinedButton(
                          onPressed: () => onIniciarEdicion(contactos[i]),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: kBotonColor,
                            side: const BorderSide(
                              color: Color(0xFFBFDBFE),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          child: const Text(
                            'Editar',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                        OutlinedButton(
                          onPressed: () => onRetirar(contactos[i]),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFFDC2626),
                            side: const BorderSide(
                              color: Color(0xFFFCA5A5),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          child: const Text(
                            'Retirar',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
          ],
        ],
      ),
    );
  }

  static const TextStyle _enc = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    color: kTextoSecundario,
  );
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
