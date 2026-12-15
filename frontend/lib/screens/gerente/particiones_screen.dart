import 'package:frontend/screens/gerente/gerente_base_structure.dart';
import 'package:frontend/screens/gerente/zonas_particion_screen.dart';
import 'package:frontend/services/gerente/monitoreo_service.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

// Particiones de la sucursal: listar, crear y editar.
class ParticionesScreen extends StatefulWidget {
  const ParticionesScreen({super.key, required this.controlador});

  final ControladorSesion controlador;

  @override
  State<ParticionesScreen> createState() => _ParticionesScreenState();
}

class _ParticionesScreenState extends State<ParticionesScreen> {
  late final MonitoreoService _service;

  bool _cargando = true;
  String? _error;
  List<Particion> _particiones = [];
  List<Zona> _zonas = [];

  // Alta de partición.
  bool _agregandoParticion = false;
  final _formAlta = GlobalKey<FormState>();
  final _ctrlNumero = TextEditingController();
  final _ctrlCuenta = TextEditingController();
  String _estadoNuevaParticion = 'Activa';

  // Edición inline.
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
      sucursalId: widget.controlador.sesion?.sucursalId ?? 0,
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
      _particiones = [];
      _zonas = [];
    } catch (_) {
      _error = 'Ocurrió un error inesperado.';
      _particiones = [];
      _zonas = [];
    }
    if (mounted) setState(() => _cargando = false);
  }

  Future<void> _guardarNuevaParticion() async {
    if (!_formAlta.currentState!.validate()) return;
    try {
      await _service.crearParticion(
        codigoCuenta: _ctrlCuenta.text,
        numero: _ctrlNumero.text,
        estado: _estadoNuevaParticion,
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
      _agregandoParticion = false;
      _estadoNuevaParticion = 'Activa';
      _ctrlNumero.clear();
      _ctrlCuenta.clear();
    });
    await ArgosDialogo.mostrar(
      context,
      titulo: 'Partición creada',
      mensaje:
          'La partición fue agregada correctamente. '
          'Agrega ahora sus zonas desde "Ver zonas".',
      tipo: TipoDialogoArgos.exito,
    );
    await _cargar();
  }

  void _iniciarEdicion(Particion particion) {
    setState(() {
      _idEditando = particion.id;
      _ctrlEditNumero.text = particion.numero ?? '';
      _ctrlEditCuenta.text = particion.codigoCuenta;
      _estadoEdicion = particion.estadoEtiqueta;
    });
  }

  Future<void> _guardarEdicion(Particion particion) async {
    if (!_formEdicion.currentState!.validate()) return;
    try {
      await _service.actualizarParticion(
        particion.id,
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
      titulo: 'Partición actualizada',
      mensaje: 'Los cambios fueron guardados correctamente.',
      tipo: TipoDialogoArgos.exito,
    );
    await _cargar();
  }

  int _zonasDe(int? particionId) =>
      _zonas.where((z) => z.particionId == particionId).length;

  @override
  Widget build(BuildContext context) {
    final zonasSinParticion = _zonas.where((z) => z.particionId == null).length;

    return GerenteBaseStructure(
      controlador: widget.controlador,
      itemActivo: 4,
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
              '${_zonas.length} zonas en la sucursal · '
              '${_particiones.length} particiones',
              style: const TextStyle(fontSize: 13, color: kTextoSecundario),
            ),
            const SizedBox(height: 20),

            _TarjetaMetricasParticion(
              particiones: _particiones.length,
              zonasAsignadas: _zonas.length - zonasSinParticion,
            ),
            const SizedBox(height: 16),

            ElevatedButton(
              onPressed: _agregandoParticion
                  ? null
                  : () => setState(() => _agregandoParticion = true),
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
                '+ Agregar partición',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 20),

            if (_cargando)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  _error!,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFFDC2626),
                  ),
                ),
              )
            else ...[
              if (_agregandoParticion) ...[
                _TarjetaAltaParticion(
                  formKey: _formAlta,
                  ctrlNumero: _ctrlNumero,
                  ctrlCuenta: _ctrlCuenta,
                  estado: _estadoNuevaParticion,
                  onEstadoCambiado: (v) {
                    if (v != null) {
                      setState(() => _estadoNuevaParticion = v);
                    }
                  },
                  onGuardar: _guardarNuevaParticion,
                  onCancelar: () => setState(() {
                    _agregandoParticion = false;
                    _ctrlNumero.clear();
                    _ctrlCuenta.clear();
                  }),
                ),
                const SizedBox(height: 20),
              ],

              _TarjetaListaParticiones(
                controlador: widget.controlador,
                particiones: _particiones,
                zonas: _zonas,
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
                zonasSinParticion: zonasSinParticion,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// Métricas de la sección.
class _TarjetaMetricasParticion extends StatelessWidget {
  const _TarjetaMetricasParticion({
    required this.particiones,
    required this.zonasAsignadas,
  });

  final int particiones;
  final int zonasAsignadas;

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
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$particiones',
                  style: const TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 4),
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
          Container(width: 1, height: 48, color: const Color(0xFFE5E7EB)),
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
                  const SizedBox(height: 4),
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
    );
  }
}

// Alta de partición: número, cuenta y estado.
class _TarjetaAltaParticion extends StatelessWidget {
  const _TarjetaAltaParticion({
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

  static InputDecoration _inputDeco(String hint) => InputDecoration(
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
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Nueva partición',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Las zonas se agregan después, una por una, dentro de la '
              'partición.',
              style: TextStyle(fontSize: 12, color: kTextoSecundario),
            ),
            const SizedBox(height: 16),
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
                      decoration: _inputDeco('Número de partición *'),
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
                      decoration: _inputDeco('Número de cuenta *'),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Obligatorio'
                          : null,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<String>(
                    initialValue: estado,
                    decoration: _inputDeco('Estado *'),
                    style: const TextStyle(fontSize: 13),
                    items: ['Activa', 'Inactiva']
                        .map(
                          (op) => DropdownMenuItem(value: op, child: Text(op)),
                        )
                        .toList(),
                    onChanged: onEstadoCambiado,
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Wrap(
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
                            'Guardar partición',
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

// Lista de particiones con edición inline.
class _TarjetaListaParticiones extends StatelessWidget {
  const _TarjetaListaParticiones({
    required this.controlador,
    required this.particiones,
    required this.zonas,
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
    required this.zonasSinParticion,
  });

  final ControladorSesion controlador;
  final List<Particion> particiones;
  final List<Zona> zonas;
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
  final int zonasSinParticion;

  static InputDecoration _inputDeco(String hint) => InputDecoration(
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
              Expanded(flex: 3, child: Text('Partición', style: _encabezado)),
              Expanded(flex: 2, child: Text('Cuenta', style: _encabezado)),
              Expanded(flex: 2, child: Text('Estado', style: _encabezado)),
              Expanded(flex: 1, child: Text('Zonas', style: _encabezado)),
              Expanded(flex: 3, child: Text('Acciones', style: _encabezado)),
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
                          decoration: _inputDeco('Número'),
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
                          decoration: _inputDeco('Cuenta'),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: DropdownButtonFormField<String>(
                          initialValue: estadoEdicion,
                          decoration: _inputDeco('Estado'),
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
              _FilaParticion(
                nombre: particiones[i].etiqueta,
                numeroCuenta: particiones[i].codigoCuenta,
                estadoActivo: particiones[i].estado == 'activa',
                zonas: '${zonasDe(particiones[i].id)}',
                onVerZona: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ZonasParticionScreen(
                      controlador: controlador,
                      particionId: particiones[i].id,
                      nombreParticion: particiones[i].etiqueta,
                      numeroCuenta: particiones[i].codigoCuenta,
                    ),
                  ),
                ),
                onEditar: () => onIniciarEdicion(particiones[i]),
              ),
          ],

          const Divider(height: 12),
          _FilaParticion(
            nombre: 'Zonas sin partición',
            numeroCuenta: '—',
            estadoActivo: null,
            zonas: '$zonasSinParticion',
            onVerZona: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ZonasParticionScreen(
                  controlador: controlador,
                  particionId: null,
                  nombreParticion: 'Zonas de la sucursal',
                  numeroCuenta: '—',
                ),
              ),
            ),
            etiquetaVerZona: 'Ver zonas',
            onEditar: null,
          ),
        ],
      ),
    );
  }

  static const TextStyle _encabezado = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    color: kTextoSecundario,
  );
}

// Fila de una partición.
class _FilaParticion extends StatelessWidget {
  const _FilaParticion({
    required this.nombre,
    required this.numeroCuenta,
    required this.estadoActivo,
    required this.zonas,
    required this.onVerZona,
    this.onEditar,
    this.etiquetaVerZona = 'Ver zonas',
  });

  final String nombre;
  final String numeroCuenta;
  final bool? estadoActivo;
  final String zonas;
  final VoidCallback onVerZona;
  final VoidCallback? onEditar;
  final String etiquetaVerZona;

  @override
  Widget build(BuildContext context) {
    final Widget estadoWidget = switch (estadoActivo) {
      null => const SizedBox.shrink(),
      true => const BadgeVerde(texto: 'Activa'),
      false => const BadgeRojo(texto: 'Inactiva'),
    };

    return Row(
      children: [
        Expanded(
          flex: 3,
          child: Text(
            nombre,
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
            numeroCuenta,
            style: const TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
        ),
        Expanded(
          flex: 2,
          child: Align(alignment: Alignment.centerLeft, child: estadoWidget),
        ),
        Expanded(
          flex: 1,
          child: Text(
            zonas,
            style: const TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
        ),
        Expanded(
          flex: 3,
          child: Wrap(
            spacing: 8,
            children: [
              OutlinedButton(
                onPressed: onVerZona,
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
                child: Text(
                  etiquetaVerZona,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
              if (onEditar != null)
                OutlinedButton(
                  onPressed: onEditar,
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
                  child: const Text('Editar', style: TextStyle(fontSize: 12)),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
