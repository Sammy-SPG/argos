import 'package:frontend/screens/administrador/admin_base_structure.dart';
import 'package:frontend/screens/administrador/zonas_admin_screen.dart';
import 'package:frontend/services/gerente/monitoreo_service.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

// Particiones Ã¢â‚¬â€ vista del administrador.
// Mismo contenido que la del gerente, con sidebar de sucursal del administrador.
class ParticionesAdminScreen extends StatefulWidget {
  const ParticionesAdminScreen({
    super.key,
    required this.controlador,
    this.nombreSucursal = 'Sucursal Centro',
    this.sucursalId = 0,
  });

  final ControladorSesion controlador;
  final String nombreSucursal;
  final int sucursalId;

  @override
  State<ParticionesAdminScreen> createState() => _ParticionesAdminScreenState();
}

class _ParticionesAdminScreenState extends State<ParticionesAdminScreen> {
  late final MonitoreoService _service;

  bool _cargando = true;
  String? _error;
  List<Particion> _particiones = [];
  List<Zona> _zonas = [];

  bool _agregando = false;
  final _formAlta = GlobalKey<FormState>();
  final _ctrlNumero = TextEditingController();
  final _ctrlCuenta = TextEditingController();
  String _estadoNueva = 'Activa';

  int? _idEditando;
  final _formEdicion = GlobalKey<FormState>();
  final _ctrlEditNumero = TextEditingController();
  final _ctrlEditCuenta = TextEditingController();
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
    _ctrlCuenta.dispose();
    _ctrlEditNumero.dispose();
    _ctrlEditCuenta.dispose();
    super.dispose();
  }

  Future<void> _cargar() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      _particiones = await _service.listarParticiones();
      _zonas = await _service.listarZonas();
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
      await _service.crearParticion(
        codigoCuenta: _ctrlCuenta.text,
        numero: _ctrlNumero.text,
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
      _estadoNueva = 'Activa';
      _ctrlNumero.clear();
      _ctrlCuenta.clear();
    });
    await ArgosDialogo.mostrar(
      context,
      titulo: 'ParticiÃƒÂ³n creada',
      mensaje: 'Agrega sus zonas desde "Ver zonas".',
      tipo: TipoDialogoArgos.exito,
    );
    await _cargar();
  }

  void _iniciarEdicion(Particion p) {
    setState(() {
      _idEditando = p.id;
      _ctrlEditNumero.text = p.numero ?? '';
      _ctrlEditCuenta.text = p.codigoCuenta;
      _estadoEdicion = p.estadoEtiqueta;
    });
  }

  Future<void> _guardarEdicion(Particion p) async {
    if (!_formEdicion.currentState!.validate()) return;
    try {
      await _service.actualizarParticion(
        p.id,
        codigoCuenta: _ctrlEditCuenta.text,
        numero: _ctrlEditNumero.text,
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
      titulo: 'ParticiÃƒÂ³n actualizada',
      mensaje: 'Los cambios fueron guardados.',
      tipo: TipoDialogoArgos.exito,
    );
    await _cargar();
  }

  int _zonasDe(int? particionId) =>
      _zonas.where((z) => z.particionId == particionId).length;

  @override
  Widget build(BuildContext context) {
    final sinParticion = _zonas.where((z) => z.particionId == null).length;
    final zonasAsignadas = _zonas.length - sinParticion;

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
              'Particiones',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.nombreSucursal,
              style: const TextStyle(fontSize: 13, color: kTextoSecundario),
            ),
            const SizedBox(height: 20),

            // MÃƒÂ©tricas.
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_particiones.length}',
                          style: const TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF111827),
                          ),
                        ),
                        const Text(
                          'Particiones',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: kTextoSecundario,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 48,
                    color: const Color(0xFFE5E7EB),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$zonasAsignadas',
                            style: const TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF111827),
                            ),
                          ),
                          const Text(
                            'Zonas asignadas',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: kTextoSecundario,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // BotÃƒÂ³n agregar.
            ElevatedButton.icon(
              onPressed: _agregando
                  ? null
                  : () => setState(() => _agregando = true),
              icon: const Icon(Icons.add, size: 16),
              label: const Text(
                'Agregar particiÃƒÂ³n',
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
                style: const TextStyle(fontSize: 13, color: Color(0xFFDC2626)),
              )
            else ...[
              if (_agregando) ...[
                _TarjetaAlta(
                  formKey: _formAlta,
                  ctrlNumero: _ctrlNumero,
                  ctrlCuenta: _ctrlCuenta,
                  estado: _estadoNueva,
                  onEstadoCambiado: (v) {
                    if (v != null) setState(() => _estadoNueva = v);
                  },
                  onGuardar: _guardarNueva,
                  onCancelar: () => setState(() {
                    _agregando = false;
                    _ctrlNumero.clear();
                    _ctrlCuenta.clear();
                  }),
                ),
                const SizedBox(height: 20),
              ],

              _TarjetaLista(
                controlador: widget.controlador,
                nombreSucursal: widget.nombreSucursal,
                particiones: _particiones,
                idEditando: _idEditando,
                formEdicion: _formEdicion,
                ctrlEditNumero: _ctrlEditNumero,
                ctrlEditCuenta: _ctrlEditCuenta,
                estadoEdicion: _estadoEdicion,
                onEstadoEdicionCambiado: (v) {
                  if (v != null) setState(() => _estadoEdicion = v);
                },
                onIniciarEdicion: _iniciarEdicion,
                onGuardarEdicion: _guardarEdicion,
                onCancelarEdicion: () => setState(() => _idEditando = null),
                zonasDe: _zonasDe,
                sinParticion: sinParticion,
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
    required this.ctrlNumero,
    required this.ctrlCuenta,
    required this.estado,
    required this.onEstadoCambiado,
    required this.onGuardar,
    required this.onCancelar,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController ctrlNumero;
  final TextEditingController ctrlCuenta;
  final String estado;
  final ValueChanged<String?> onEstadoCambiado;
  final VoidCallback onGuardar;
  final VoidCallback onCancelar;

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
            const Text(
              'Nueva particiÃƒÂ³n',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: TextFormField(
                      controller: ctrlNumero,
                      style: const TextStyle(fontSize: 13),
                      decoration: _deco('NÃƒÂºmero de particiÃƒÂ³n *'),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Obligatorio'
                          : null,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: TextFormField(
                      controller: ctrlCuenta,
                      style: const TextStyle(fontSize: 13),
                      decoration: _deco('NÃƒÂºmero de cuenta *'),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Obligatorio'
                          : null,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: DropdownButtonFormField<String>(
                      initialValue: estado,
                      decoration: _deco('Estado'),
                      style: const TextStyle(fontSize: 13),
                      items: ['Activa', 'Inactiva']
                          .map(
                            (op) =>
                                DropdownMenuItem(value: op, child: Text(op)),
                          )
                          .toList(),
                      onChanged: onEstadoCambiado,
                    ),
                  ),
                ),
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

class _TarjetaLista extends StatelessWidget {
  const _TarjetaLista({
    required this.controlador,
    required this.nombreSucursal,
    required this.particiones,
    required this.idEditando,
    required this.formEdicion,
    required this.ctrlEditNumero,
    required this.ctrlEditCuenta,
    required this.estadoEdicion,
    required this.onEstadoEdicionCambiado,
    required this.onIniciarEdicion,
    required this.onGuardarEdicion,
    required this.onCancelarEdicion,
    required this.zonasDe,
    required this.sinParticion,
  });

  final ControladorSesion controlador;
  final String nombreSucursal;
  final List<Particion> particiones;
  final int? idEditando;
  final GlobalKey<FormState> formEdicion;
  final TextEditingController ctrlEditNumero;
  final TextEditingController ctrlEditCuenta;
  final String estadoEdicion;
  final ValueChanged<String?> onEstadoEdicionCambiado;
  final void Function(Particion) onIniciarEdicion;
  final Future<void> Function(Particion) onGuardarEdicion;
  final VoidCallback onCancelarEdicion;
  final int Function(int?) zonasDe;
  final int sinParticion;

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
            'Particiones de la sucursal',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 16),
          const Row(
            children: [
              Expanded(flex: 3, child: Text('ParticiÃƒÂ³n', style: _enc)),
              Expanded(
                flex: 2,
                child: Text('NÃƒÂºmero de cuenta', style: _enc),
              ),
              Expanded(flex: 2, child: Text('Estado', style: _enc)),
              Expanded(flex: 1, child: Text('Zonas', style: _enc)),
              Expanded(flex: 3, child: Text('Acciones', style: _enc)),
            ],
          ),
          const Divider(height: 16),

          for (int i = 0; i < particiones.length; i++) ...[
            if (i > 0) const Divider(height: 12),
            if (idEditando == particiones[i].id)
              Form(
                key: formEdicion,
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: TextFormField(
                          controller: ctrlEditNumero,
                          style: const TextStyle(fontSize: 13),
                          decoration: _deco('NÃƒÂºmero'),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: TextFormField(
                          controller: ctrlEditCuenta,
                          style: const TextStyle(fontSize: 13),
                          decoration: _deco('Cuenta'),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: DropdownButtonFormField<String>(
                          initialValue: estadoEdicion,
                          decoration: _deco('Estado'),
                          style: const TextStyle(fontSize: 13),
                          items: ['Activa', 'Inactiva']
                              .map(
                                (op) => DropdownMenuItem(
                                  value: op,
                                  child: Text(op),
                                ),
                              )
                              .toList(),
                          onChanged: onEstadoEdicionCambiado,
                        ),
                      ),
                    ),
                    const Expanded(flex: 1, child: SizedBox()),
                    Expanded(
                      flex: 3,
                      child: Wrap(
                        spacing: 8,
                        children: [
                          ElevatedButton(
                            onPressed: () => onGuardarEdicion(particiones[i]),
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
                      particiones[i].etiqueta,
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
                      particiones[i].codigoCuenta,
                      style: const TextStyle(
                        fontSize: 13,
                        color: kTextoSecundario,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: particiones[i].estado == 'activa'
                        ? const BadgeVerde(texto: 'Activa')
                        : const BadgeRojo(texto: 'Inactiva'),
                  ),
                  Expanded(
                    flex: 1,
                    child: Text(
                      '${zonasDe(particiones[i].id)}',
                      style: const TextStyle(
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
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ZonasAdminScreen(
                                controlador: controlador,
                                nombreSucursal: nombreSucursal,
                                particionId: particiones[i].id,
                                nombreParticion: particiones[i].etiqueta,
                                numeroCuenta: particiones[i].codigoCuenta,
                              ),
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: kBotonColor,
                            side: const BorderSide(color: Color(0xFFBFDBFE)),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          child: const Text(
                            'Ver zona',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                        OutlinedButton(
                          onPressed: () => onIniciarEdicion(particiones[i]),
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

          const Divider(height: 12),
          Row(
            children: [
              const Expanded(
                flex: 3,
                child: Text(
                  'Zonas sin particiÃƒÂ³n',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF111827),
                  ),
                ),
              ),
              const Expanded(
                flex: 2,
                child: Text(
                  'Ã¢â‚¬â€',
                  style: TextStyle(fontSize: 13, color: kTextoSecundario),
                ),
              ),
              const Expanded(flex: 2, child: SizedBox()),
              Expanded(
                flex: 1,
                child: Text(
                  '$sinParticion',
                  style: const TextStyle(fontSize: 13, color: kTextoSecundario),
                ),
              ),
              Expanded(
                flex: 3,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ZonasAdminScreen(
                        controlador: controlador,
                        nombreSucursal: nombreSucursal,
                        particionId: null,
                        nombreParticion: 'Zonas de la sucursal',
                        numeroCuenta: 'Ã¢â‚¬â€',
                      ),
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: kBotonColor,
                    side: const BorderSide(color: Color(0xFFBFDBFE)),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: const Text(
                    'Ver zonas',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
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
