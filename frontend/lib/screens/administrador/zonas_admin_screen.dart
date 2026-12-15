import 'package:frontend/screens/administrador/admin_base_structure.dart';
import 'package:frontend/screens/administrador/equipos_zona_admin_screen.dart';
import 'package:frontend/services/gerente/monitoreo_service.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

// Zonas de una particiÃƒÂ³n Ã¢â‚¬â€ vista del administrador.
class ZonasAdminScreen extends StatefulWidget {
  const ZonasAdminScreen({
    super.key,
    required this.controlador,
    required this.nombreSucursal,
    required this.particionId,
    required this.nombreParticion,
    required this.numeroCuenta,
    this.sucursalId = 0,
  });

  final ControladorSesion controlador;
  final String nombreSucursal;
  final int sucursalId;
  final int? particionId;
  final String nombreParticion;
  final String numeroCuenta;

  @override
  State<ZonasAdminScreen> createState() => _ZonasAdminScreenState();
}

class _ZonasAdminScreenState extends State<ZonasAdminScreen> {
  late final MonitoreoService _service;

  bool _cargando = true;
  String? _error;
  List<Zona> _zonas = [];
  Map<int, int> _conteoSensores = {};

  bool _agregando = false;
  final _formAlta = GlobalKey<FormState>();
  final _ctrlNumero = TextEditingController();
  final _ctrlNombre = TextEditingController();
  final _ctrlTipo = TextEditingController();
  final _ctrlDesc = TextEditingController();
  String _estadoNueva = 'Activa';

  int? _idEditando;
  final _formEdicion = GlobalKey<FormState>();
  final _ctrlEditNumero = TextEditingController();
  final _ctrlEditNombre = TextEditingController();
  final _ctrlEditTipo = TextEditingController();
  final _ctrlEditDesc = TextEditingController();
  String _estadoEdicion = 'Activa';

  @override
  void initState() {
    super.initState();
    _service = MonitoreoService(
      token: widget.controlador.token ?? '',
      sucursalId: widget.sucursalId,
    );
    _cargar();
  }

  @override
  void dispose() {
    _ctrlNumero.dispose();
    _ctrlNombre.dispose();
    _ctrlTipo.dispose();
    _ctrlDesc.dispose();
    _ctrlEditNumero.dispose();
    _ctrlEditNombre.dispose();
    _ctrlEditTipo.dispose();
    _ctrlEditDesc.dispose();
    super.dispose();
  }

  Future<void> _cargar() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final todas = await _service.listarZonas();
      _zonas = todas
          .where((z) => z.particionId == widget.particionId)
          .toList();
      final conteo = <int, int>{};
      for (final z in _zonas) {
        final d = await _service.consultarZona(z.id);
        conteo[z.id] = d.sensores.length;
      }
      _conteoSensores = conteo;
    } on MonitoreoException catch (e) {
      _error = e.mensaje;
    } catch (_) {
      _error = 'OcurriÃƒÂ³ un error inesperado.';
    }
    if (mounted) setState(() => _cargando = false);
  }

  Future<void> _guardarNueva() async {
    if (!_formAlta.currentState!.validate()) return;
    try {
      await _service.crearZona(
        particionId: widget.particionId,
        tipo: _ctrlTipo.text,
        nombre: _ctrlNombre.text,
        numero: _ctrlNumero.text,
        descripcion: _ctrlDesc.text,
        estado: _estadoNueva,
      );
    } on MonitoreoException catch (e) {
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
      _ctrlNumero.clear();
      _ctrlNombre.clear();
      _ctrlTipo.clear();
      _ctrlDesc.clear();
      _estadoNueva = 'Activa';
    });
    await ArgosDialogo.mostrar(
      context,
      titulo: 'Zona guardada',
      mensaje: 'La zona fue agregada correctamente.',
      tipo: TipoDialogoArgos.exito,
    );
    await _cargar();
  }

  void _iniciarEdicion(Zona zona) {
    setState(() {
      _idEditando = zona.id;
      _ctrlEditNumero.text = zona.numero;
      _ctrlEditNombre.text = zona.nombre;
      _ctrlEditTipo.text = zona.tipo;
      _ctrlEditDesc.text = zona.descripcion;
      _estadoEdicion = zona.estadoEtiqueta;
    });
  }

  Future<void> _guardarEdicion(Zona zona) async {
    if (!_formEdicion.currentState!.validate()) return;
    try {
      await _service.actualizarZona(
        zona.id,
        numero: _ctrlEditNumero.text,
        nombre: _ctrlEditNombre.text,
        tipo: _ctrlEditTipo.text,
        descripcion: _ctrlEditDesc.text,
        estado: _estadoEdicion,
      );
    } on MonitoreoException catch (e) {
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
      titulo: 'Zona actualizada',
      mensaje: 'Los cambios fueron guardados.',
      tipo: TipoDialogoArgos.exito,
    );
    await _cargar();
  }

  @override
  Widget build(BuildContext context) {
    final totalSensores =
        _conteoSensores.values.fold<int>(0, (s, n) => s + n);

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
            Text(
              'Zonas de ${widget.nombreParticion}',
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${widget.nombreSucursal} Ã‚Â· Cuenta ${widget.numeroCuenta}',
              style: const TextStyle(fontSize: 13, color: kTextoSecundario),
            ),
            const SizedBox(height: 20),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFBFDBFE)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline,
                    color: Color(0xFF2563EB),
                    size: 16,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '${_zonas.length} zonas Ã‚Â· $totalSensores sensores Ã‚Â· '
                    'cÃƒÂ¡maras pendientes en el API',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF1D4ED8),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            ElevatedButton.icon(
              onPressed: _agregando
                  ? null
                  : () => setState(() => _agregando = true),
              icon: const Icon(Icons.add, size: 16),
              label: const Text(
                'Agregar zona',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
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
            ),
            const SizedBox(height: 20),

            if (_cargando)
              const Center(child: CircularProgressIndicator())
            else if (_error != null)
              Text(
                _error!,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFFDC2626),
                ),
              )
            else ...[
              if (_agregando) ...[
                _FormularioZona(
                  titulo: 'Nueva zona',
                  formKey: _formAlta,
                  ctrlNumero: _ctrlNumero,
                  ctrlNombre: _ctrlNombre,
                  ctrlTipo: _ctrlTipo,
                  ctrlDesc: _ctrlDesc,
                  estado: _estadoNueva,
                  onEstadoCambiado: (v) {
                    if (v != null) setState(() => _estadoNueva = v);
                  },
                  onGuardar: _guardarNueva,
                  onCancelar: () => setState(() {
                    _agregando = false;
                    _ctrlNumero.clear();
                    _ctrlNombre.clear();
                    _ctrlTipo.clear();
                    _ctrlDesc.clear();
                  }),
                ),
                const SizedBox(height: 20),
              ],

              // Tabla de zonas.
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
                      'Zonas asignadas',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF111827),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Row(
                      children: [
                        SizedBox(width: 64, child: Text('NÃƒÂºmero', style: _enc)),
                        Expanded(
                          flex: 3,
                          child: Text('Zona', style: _enc),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text('Estado', style: _enc),
                        ),
                        Expanded(
                          flex: 1,
                          child: Text('Sensores', style: _enc),
                        ),
                        Expanded(
                          flex: 1,
                          child: Text('CÃƒÂ¡maras', style: _enc),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text('Acciones', style: _enc),
                        ),
                      ],
                    ),
                    const Divider(height: 16),

                    if (_zonas.isEmpty)
                      const Text(
                        'No hay zonas registradas aquÃƒÂ­.',
                        style: TextStyle(
                          fontSize: 13,
                          color: kTextoSecundario,
                        ),
                      ),

                    for (int i = 0; i < _zonas.length; i++) ...[
                      if (i > 0) const Divider(height: 12),
                      if (_idEditando == _zonas[i].id)
                        Form(
                          key: _formEdicion,
                          child: _FormularioZona(
                            titulo: '',
                            formKey: _formEdicion,
                            ctrlNumero: _ctrlEditNumero,
                            ctrlNombre: _ctrlEditNombre,
                            ctrlTipo: _ctrlEditTipo,
                            ctrlDesc: _ctrlEditDesc,
                            estado: _estadoEdicion,
                            onEstadoCambiado: (v) {
                              if (v != null) {
                                setState(() => _estadoEdicion = v);
                              }
                            },
                            onGuardar: () => _guardarEdicion(_zonas[i]),
                            onCancelar: () =>
                                setState(() => _idEditando = null),
                          ),
                        )
                      else
                        Row(
                          children: [
                            SizedBox(
                              width: 64,
                              child: Text(
                                _zonas[i].numero,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF111827),
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: Text(
                                _zonas[i].nombre,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF111827),
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: _zonas[i].estado == 'activa'
                                    ? const BadgeVerde(texto: 'Activo')
                                    : const BadgeRojo(texto: 'Inactivo'),
                              ),
                            ),
                            Expanded(
                              flex: 1,
                              child: Text(
                                '${_conteoSensores[_zonas[i].id] ?? 0}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: kTextoSecundario,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 1,
                              child: const Text(
                                'Ã¢â‚¬â€',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: kTextoSecundario,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: Wrap(
                                spacing: 8,
                                children: [
                                  OutlinedButton(
                                    onPressed: () =>
                                        Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            EquiposZonaAdminScreen(
                                          controlador: widget.controlador,
                                          nombreSucursal:
                                              widget.nombreSucursal,
                                          zonaId: _zonas[i].id,
                                          numeroZona: _zonas[i].numero,
                                          nombreZona: _zonas[i].nombre,
                                          estadoZona:
                                              _zonas[i].estadoEtiqueta,
                                        ),
                                      ),
                                    ),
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
                                        borderRadius:
                                            BorderRadius.circular(6),
                                      ),
                                    ),
                                    child: const Text(
                                      'Ver equipos',
                                      style: TextStyle(fontSize: 12),
                                    ),
                                  ),
                                  OutlinedButton(
                                    onPressed: () =>
                                        _iniciarEdicion(_zonas[i]),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor:
                                          const Color(0xFF374151),
                                      side: const BorderSide(
                                        color: Color(0xFFD1D5DB),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(6),
                                      ),
                                    ),
                                    child: const Text(
                                      'Editar',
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
              ),
              const SizedBox(height: 16),

              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text(
                  'Ã¢â€ Â Volver a particiones',
                  style: TextStyle(fontSize: 13, color: kBotonColor),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  static const TextStyle _enc = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    color: kTextoSecundario,
  );
}

class _FormularioZona extends StatelessWidget {
  const _FormularioZona({
    required this.titulo,
    required this.formKey,
    required this.ctrlNumero,
    required this.ctrlNombre,
    required this.ctrlTipo,
    required this.ctrlDesc,
    required this.estado,
    required this.onEstadoCambiado,
    required this.onGuardar,
    required this.onCancelar,
  });

  final String titulo;
  final GlobalKey<FormState> formKey;
  final TextEditingController ctrlNumero;
  final TextEditingController ctrlNombre;
  final TextEditingController ctrlTipo;
  final TextEditingController ctrlDesc;
  final String estado;
  final ValueChanged<String?> onEstadoCambiado;
  final VoidCallback onGuardar;
  final VoidCallback onCancelar;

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
      padding: const EdgeInsets.all(20),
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
            if (titulo.isNotEmpty) ...[
              Text(
                titulo,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF111827),
                ),
              ),
              const SizedBox(height: 12),
            ],
            Row(
              children: [
                SizedBox(
                  width: 120,
                  child: TextFormField(
                    controller: ctrlNumero,
                    style: const TextStyle(fontSize: 13),
                    decoration: _deco('NÃƒÂºmero *'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Obligatorio' : null,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: ctrlNombre,
                    style: const TextStyle(fontSize: 13),
                    decoration: _deco('Nombre *'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Obligatorio' : null,
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 200,
                  child: TextFormField(
                    controller: ctrlTipo,
                    style: const TextStyle(fontSize: 13),
                    decoration: _deco('Tipo *'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Obligatorio' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: ctrlDesc,
              style: const TextStyle(fontSize: 13),
              maxLines: 2,
              decoration: _deco('DescripciÃƒÂ³n *'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Obligatorio' : null,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                SizedBox(
                  width: 200,
                  child: DropdownButtonFormField<String>(
                    initialValue: estado,
                    decoration: _deco('Estado'),
                    style: const TextStyle(fontSize: 13),
                    items: ['Activa', 'Inactiva']
                        .map((op) => DropdownMenuItem(
                              value: op,
                              child: Text(op),
                            ))
                        .toList(),
                    onChanged: onEstadoCambiado,
                  ),
                ),
                const SizedBox(width: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    ElevatedButton(
                      onPressed: onGuardar,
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
                      onPressed: onCancelar,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF374151),
                        side: const BorderSide(color: Color(0xFFD1D5DB)),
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
              ],
            ),
          ],
        ),
      ),
    );
  }
}
