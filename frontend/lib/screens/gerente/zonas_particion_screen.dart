import 'package:frontend/screens/gerente/equipos_zona_screen.dart';
import 'package:frontend/screens/gerente/gerente_base_structure.dart';
import 'package:frontend/services/gerente/monitoreo_service.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

// Zonas de una partición o de la sucursal cuando particionId es null.
class ZonasParticionScreen extends StatefulWidget {
  const ZonasParticionScreen({
    super.key,
    required this.controlador,
    required this.particionId,
    required this.nombreParticion,
    required this.numeroCuenta,
  });

  final ControladorSesion controlador;
  final int? particionId;
  final String nombreParticion;
  final String numeroCuenta;

  @override
  State<ZonasParticionScreen> createState() => _ZonasParticionScreenState();
}

class _ZonasParticionScreenState extends State<ZonasParticionScreen> {
  late final MonitoreoService _service;

  bool _cargando = true;
  String? _error;
  List<Zona> _zonas = [];
  Map<int, int> _conteoSensores = {};

  // Alta de zona.
  bool _agregandoZona = false;
  final _formAlta = GlobalKey<FormState>();
  final _ctrlNumero = TextEditingController();
  final _ctrlNombre = TextEditingController();
  final _ctrlTipo = TextEditingController();
  final _ctrlDescripcion = TextEditingController();
  String _estadoNuevaZona = 'Activa';

  // Edición inline.
  int? _idEditando;
  final _formEdicion = GlobalKey<FormState>();
  final _ctrlEditNumero = TextEditingController();
  final _ctrlEditNombre = TextEditingController();
  final _ctrlEditTipo = TextEditingController();
  final _ctrlEditDescripcion = TextEditingController();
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
    _ctrlNombre.dispose();
    _ctrlTipo.dispose();
    _ctrlDescripcion.dispose();
    _ctrlEditNumero.dispose();
    _ctrlEditNombre.dispose();
    _ctrlEditTipo.dispose();
    _ctrlEditDescripcion.dispose();
    super.dispose();
  }

  Future<void> _cargar() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final todas = await _service.listarZonas();
      _zonas = todas.where((z) => z.particionId == widget.particionId).toList();

      // Cantidad de sensores por zona para la columna de equipos.
      final conteo = <int, int>{};
      for (final zona in _zonas) {
        final detalle = await _service.consultarZona(zona.id);
        conteo[zona.id] = detalle.sensores.length;
      }
      _conteoSensores = conteo;
    } on MonitoreoException catch (e) {
      _error = e.mensaje;
      _zonas = [];
      _conteoSensores = {};
    } catch (_) {
      _error = 'Ocurrió un error inesperado.';
      _zonas = [];
      _conteoSensores = {};
    }
    if (mounted) setState(() => _cargando = false);
  }

  Future<void> _guardarNuevaZona() async {
    if (!_formAlta.currentState!.validate()) return;
    try {
      await _service.crearZona(
        particionId: widget.particionId,
        tipo: _ctrlTipo.text,
        nombre: _ctrlNombre.text,
        numero: _ctrlNumero.text,
        descripcion: _ctrlDescripcion.text,
        estado: _estadoNuevaZona,
      );
    } on MonitoreoException catch (e) {
      if (!mounted) return;
      await ArgosDialogo.mostrar(
        context,
        titulo: 'No se pudo crear la zona',
        mensaje: e.mensaje,
        tipo: TipoDialogoArgos.error,
      );
      return;
    }
    if (!mounted) return;
    setState(() {
      _agregandoZona = false;
      _ctrlNumero.clear();
      _ctrlNombre.clear();
      _ctrlTipo.clear();
      _ctrlDescripcion.clear();
      _estadoNuevaZona = 'Activa';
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
      _ctrlEditDescripcion.text = zona.descripcion;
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
        descripcion: _ctrlEditDescripcion.text,
        estado: _estadoEdicion,
      );
    } on MonitoreoException catch (e) {
      if (!mounted) return;
      await ArgosDialogo.mostrar(
        context,
        titulo: 'No se pudo actualizar la zona',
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
      mensaje: 'Los cambios fueron guardados correctamente.',
      tipo: TipoDialogoArgos.exito,
    );
    await _cargar();
  }

  @override
  Widget build(BuildContext context) {
    final totalSensores = _conteoSensores.values.fold<int>(
      0,
      (suma, n) => suma + n,
    );

    return GerenteBaseStructure(
      controlador: widget.controlador,
      itemActivo: 4,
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
              'Sucursal asignada · Cuenta ${widget.numeroCuenta}',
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
                    '${_zonas.length} zonas · $totalSensores sensores · '
                    'cámaras pendientes en el API',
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

            ElevatedButton(
              onPressed: _agregandoZona
                  ? null
                  : () => setState(() => _agregandoZona = true),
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
                '+ Agregar zona',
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
              if (_agregandoZona) ...[
                _TarjetaFormularioZona(
                  titulo: 'Nueva zona',
                  formKey: _formAlta,
                  ctrlNumero: _ctrlNumero,
                  ctrlNombre: _ctrlNombre,
                  ctrlTipo: _ctrlTipo,
                  ctrlDescripcion: _ctrlDescripcion,
                  estado: _estadoNuevaZona,
                  onEstadoCambiado: (v) {
                    if (v != null) setState(() => _estadoNuevaZona = v);
                  },
                  etiquetaGuardar: 'Guardar zona',
                  onGuardar: _guardarNuevaZona,
                  onCancelar: () => setState(() {
                    _agregandoZona = false;
                    _ctrlNumero.clear();
                    _ctrlNombre.clear();
                    _ctrlTipo.clear();
                    _ctrlDescripcion.clear();
                  }),
                ),
                const SizedBox(height: 20),
              ],

              _TarjetaListaZonas(
                controlador: widget.controlador,
                zonas: _zonas,
                conteoSensores: _conteoSensores,
                idEditando: _idEditando,
                formEdicion: _formEdicion,
                ctrlEditNumero: _ctrlEditNumero,
                ctrlEditNombre: _ctrlEditNombre,
                ctrlEditTipo: _ctrlEditTipo,
                ctrlEditDescripcion: _ctrlEditDescripcion,
                estadoEdicion: _estadoEdicion,
                onEstadoEdicionCambiado: (v) {
                  if (v != null) setState(() => _estadoEdicion = v);
                },
                onIniciarEdicion: _iniciarEdicion,
                onGuardarEdicion: _guardarEdicion,
                onCancelarEdicion: () => setState(() => _idEditando = null),
              ),
              const SizedBox(height: 16),

              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text(
                  '← Volver a particiones',
                  style: TextStyle(fontSize: 13, color: kBotonColor),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// Formulario de alta o edición de una zona.
class _TarjetaFormularioZona extends StatelessWidget {
  const _TarjetaFormularioZona({
    required this.titulo,
    required this.formKey,
    required this.ctrlNumero,
    required this.ctrlNombre,
    required this.ctrlTipo,
    required this.ctrlDescripcion,
    required this.estado,
    required this.onEstadoCambiado,
    required this.etiquetaGuardar,
    required this.onGuardar,
    required this.onCancelar,
  });

  final String titulo;
  final GlobalKey<FormState> formKey;
  final TextEditingController ctrlNumero;
  final TextEditingController ctrlNombre;
  final TextEditingController ctrlTipo;
  final TextEditingController ctrlDescripcion;
  final String estado;
  final ValueChanged<String?> onEstadoCambiado;
  final String etiquetaGuardar;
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

  // Decoración pública para reutilizar en la fila de edición.
  static InputDecoration decoracion(String hint) => _inputDeco(hint);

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
            Text(
              titulo,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                SizedBox(
                  width: 120,
                  child: TextFormField(
                    controller: ctrlNumero,
                    style: const TextStyle(fontSize: 13),
                    decoration: _inputDeco('Número *'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Obligatorio' : null,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: ctrlNombre,
                    style: const TextStyle(fontSize: 13),
                    decoration: _inputDeco('Nombre de la zona *'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Obligatorio' : null,
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 220,
                  child: TextFormField(
                    controller: ctrlTipo,
                    style: const TextStyle(fontSize: 13),
                    decoration: _inputDeco('Tipo de zona *'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Obligatorio' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: ctrlDescripcion,
              style: const TextStyle(fontSize: 13),
              maxLines: 2,
              decoration: _inputDeco('Descripción de la zona *'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Obligatorio' : null,
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: 220,
              child: DropdownButtonFormField<String>(
                initialValue: estado,
                decoration: _inputDeco('Estado *'),
                style: const TextStyle(fontSize: 13),
                items: ['Activa', 'Inactiva']
                    .map((op) => DropdownMenuItem(value: op, child: Text(op)))
                    .toList(),
                onChanged: onEstadoCambiado,
              ),
            ),
            const SizedBox(height: 16),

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
                  child: Text(
                    etiquetaGuardar,
                    style: const TextStyle(fontSize: 12),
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
                  child: const Text('Cancelar', style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Lista de zonas con edición inline.
class _TarjetaListaZonas extends StatelessWidget {
  const _TarjetaListaZonas({
    required this.controlador,
    required this.zonas,
    required this.conteoSensores,
    required this.idEditando,
    required this.formEdicion,
    required this.ctrlEditNumero,
    required this.ctrlEditNombre,
    required this.ctrlEditTipo,
    required this.ctrlEditDescripcion,
    required this.estadoEdicion,
    required this.onEstadoEdicionCambiado,
    required this.onIniciarEdicion,
    required this.onGuardarEdicion,
    required this.onCancelarEdicion,
  });

  final ControladorSesion controlador;
  final List<Zona> zonas;
  final Map<int, int> conteoSensores;
  final int? idEditando;
  final GlobalKey<FormState> formEdicion;
  final TextEditingController ctrlEditNumero;
  final TextEditingController ctrlEditNombre;
  final TextEditingController ctrlEditTipo;
  final TextEditingController ctrlEditDescripcion;
  final String estadoEdicion;
  final ValueChanged<String?> onEstadoEdicionCambiado;
  final void Function(Zona) onIniciarEdicion;
  final Future<void> Function(Zona) onGuardarEdicion;
  final VoidCallback onCancelarEdicion;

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
              SizedBox(width: 64, child: Text('Número', style: _encabezado)),
              Expanded(flex: 3, child: Text('Zona', style: _encabezado)),
              Expanded(flex: 2, child: Text('Estado', style: _encabezado)),
              Expanded(flex: 1, child: Text('Sensores', style: _encabezado)),
              Expanded(flex: 1, child: Text('Cámaras', style: _encabezado)),
              Expanded(flex: 3, child: Text('Acciones', style: _encabezado)),
            ],
          ),
          const Divider(height: 16),

          if (zonas.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Text(
                'Todavía no hay zonas registradas aquí.',
                style: TextStyle(fontSize: 13, color: kTextoSecundario),
              ),
            ),

          for (int i = 0; i < zonas.length; i++) ...[
            if (i > 0) const Divider(height: 12),
            if (idEditando == zonas[i].id)
              Form(
                key: formEdicion,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        SizedBox(
                          width: 120,
                          child: TextFormField(
                            controller: ctrlEditNumero,
                            style: const TextStyle(fontSize: 13),
                            decoration: _TarjetaFormularioZona.decoracion(
                              'Número',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            controller: ctrlEditNombre,
                            style: const TextStyle(fontSize: 13),
                            decoration: _TarjetaFormularioZona.decoracion(
                              'Nombre',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 220,
                          child: TextFormField(
                            controller: ctrlEditTipo,
                            style: const TextStyle(fontSize: 13),
                            decoration: _TarjetaFormularioZona.decoracion(
                              'Tipo',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: ctrlEditDescripcion,
                      style: const TextStyle(fontSize: 13),
                      maxLines: 2,
                      decoration: _TarjetaFormularioZona.decoracion(
                        'Descripción',
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        SizedBox(
                          width: 220,
                          child: DropdownButtonFormField<String>(
                            initialValue: estadoEdicion,
                            decoration: _TarjetaFormularioZona.decoracion(
                              'Estado',
                            ),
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
                        const SizedBox(width: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            ElevatedButton(
                              onPressed: () => onGuardarEdicion(zonas[i]),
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
                      ],
                    ),
                  ],
                ),
              )
            else
              Row(
                children: [
                  SizedBox(
                    width: 64,
                    child: Text(
                      zonas[i].numero,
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
                      zonas[i].nombre,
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
                      child: zonas[i].estado == 'activa'
                          ? const BadgeVerde(texto: 'Activa')
                          : const BadgeRojo(texto: 'Inactiva'),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Text(
                      '${conteoSensores[zonas[i].id] ?? 0}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: kTextoSecundario,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Text(
                      '—',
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
                              builder: (_) => EquiposZonaScreen(
                                controlador: controlador,
                                zonaId: zonas[i].id,
                                numeroZona: zonas[i].numero,
                                nombreZona: zonas[i].nombre,
                                estadoZona: zonas[i].estadoEtiqueta,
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
                            'Ver equipos',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                        OutlinedButton(
                          onPressed: () => onIniciarEdicion(zonas[i]),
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
