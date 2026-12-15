import 'package:frontend/screens/administrador/admin_base_structure.dart';
import 'package:frontend/screens/administrador/agregar_camara_admin_screen.dart';
import 'package:frontend/screens/administrador/agregar_sensor_admin_screen.dart';
import 'package:frontend/services/gerente/monitoreo_service.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

// Equipos de una zona ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â vista del administrador.
// Mismo contenido que la del gerente, con sidebar de sucursal del administrador.
class EquiposZonaAdminScreen extends StatefulWidget {
  const EquiposZonaAdminScreen({
    super.key,
    required this.controlador,
    required this.nombreSucursal,
    required this.zonaId,
    required this.numeroZona,
    required this.nombreZona,
    required this.estadoZona,
    this.sucursalId = 0,
  });

  final ControladorSesion controlador;
  final String nombreSucursal;
  final int sucursalId;
  final int zonaId;
  final String numeroZona;
  final String nombreZona;
  final String estadoZona;

  @override
  State<EquiposZonaAdminScreen> createState() => _EquiposZonaAdminScreenState();
}

class _EquiposZonaAdminScreenState extends State<EquiposZonaAdminScreen> {
  late final MonitoreoService _service;

  int _tabActivo = 0;
  bool _cargando = true;
  String? _error;
  List<Sensor> _sensores = [];

  int? _idEditando;
  String _estadoEditando = 'Activo';
  final _ctrlEtiqueta = TextEditingController();
  final _ctrlTipo = TextEditingController();
  final _ctrlIdentificador = TextEditingController();
  final _ctrlDesc = TextEditingController();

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
    _ctrlEtiqueta.dispose();
    _ctrlTipo.dispose();
    _ctrlIdentificador.dispose();
    _ctrlDesc.dispose();
    super.dispose();
  }

  Future<void> _cargar() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      _sensores = await _service.listarSensores(widget.zonaId);
    } on MonitoreoException catch (e) {
      _error = e.mensaje;
    } catch (_) {
      _error = 'OcurriÃƒÆ’Ã‚Â³ un error inesperado.';
    }
    if (mounted) setState(() => _cargando = false);
  }

  void _iniciarEdicion(Sensor s) {
    setState(() {
      _idEditando = s.id;
      _ctrlEtiqueta.text = s.etiqueta;
      _ctrlTipo.text = s.tipo ?? '';
      _ctrlIdentificador.text = s.identificadorSenal ?? '';
      _ctrlDesc.text = s.descripcion;
      _estadoEditando = s.estadoEtiqueta;
    });
  }

  Future<void> _guardarEdicion(Sensor s) async {
    try {
      await _service.actualizarSensor(
        widget.zonaId,
        s.id,
        etiqueta: _ctrlEtiqueta.text,
        tipo: _ctrlTipo.text,
        identificadorSenal: _ctrlIdentificador.text,
        descripcion: _ctrlDesc.text,
        estado: _estadoEditando,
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
      titulo: 'Sensor actualizado',
      mensaje: 'Los cambios fueron guardados.',
      tipo: TipoDialogoArgos.exito,
    );
    await _cargar();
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
            Text(
              'Equipos de la zona ${widget.numeroZona}',
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Zona ${widget.nombreZona} Ãƒâ€šÃ‚Â· ${widget.estadoZona}',
              style: const TextStyle(fontSize: 13, color: kTextoSecundario),
            ),
            const SizedBox(height: 20),

            // Tabs.
            Row(
              children: [
                _Tab(
                  label: 'Sensores (${_sensores.length})',
                  activo: _tabActivo == 0,
                  onTap: () => setState(() => _tabActivo = 0),
                ),
                const SizedBox(width: 8),
                _Tab(
                  label: 'CÃƒÆ’Ã‚Â¡maras (0)',
                  activo: _tabActivo == 1,
                  onTap: () => setState(() => _tabActivo = 1),
                ),
              ],
            ),
            const SizedBox(height: 20),

            if (_tabActivo == 0)
              _ContenidoSensores(
                controlador: widget.controlador,
                nombreSucursal: widget.nombreSucursal,
                zonaId: widget.zonaId,
                nombreZona: widget.nombreZona,
                cargando: _cargando,
                error: _error,
                sensores: _sensores,
                idEditando: _idEditando,
                estadoEditando: _estadoEditando,
                ctrlEtiqueta: _ctrlEtiqueta,
                ctrlTipo: _ctrlTipo,
                ctrlIdentificador: _ctrlIdentificador,
                ctrlDesc: _ctrlDesc,
                onIniciarEdicion: _iniciarEdicion,
                onGuardarEdicion: _guardarEdicion,
                onCancelarEdicion: () => setState(() => _idEditando = null),
                onEstadoCambiado: (v) {
                  if (v != null) setState(() => _estadoEditando = v);
                },
              )
            else
              _ContenidoCamaras(
                controlador: widget.controlador,
                nombreSucursal: widget.nombreSucursal,
                numeroZona: widget.numeroZona,
                nombreZona: widget.nombreZona,
                estadoZona: widget.estadoZona,
              ),
            const SizedBox(height: 16),

            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'ÃƒÂ¢Ã¢â‚¬Â Ã‚Â Volver a zonas',
                style: TextStyle(fontSize: 13, color: kBotonColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.label, required this.activo, required this.onTap});

  final String label;
  final bool activo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: activo ? Colors.white : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: activo ? kBotonColor : const Color(0xFFD1D5DB),
            width: activo ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: activo ? FontWeight.w600 : FontWeight.normal,
            color: activo ? kBotonColor : const Color(0xFF374151),
          ),
        ),
      ),
    );
  }
}

class _ContenidoSensores extends StatelessWidget {
  const _ContenidoSensores({
    required this.controlador,
    required this.nombreSucursal,
    required this.zonaId,
    required this.nombreZona,
    required this.cargando,
    required this.error,
    required this.sensores,
    required this.idEditando,
    required this.estadoEditando,
    required this.ctrlEtiqueta,
    required this.ctrlTipo,
    required this.ctrlIdentificador,
    required this.ctrlDesc,
    required this.onIniciarEdicion,
    required this.onGuardarEdicion,
    required this.onCancelarEdicion,
    required this.onEstadoCambiado,
  });

  final ControladorSesion controlador;
  final String nombreSucursal;
  final int zonaId;
  final String nombreZona;
  final bool cargando;
  final String? error;
  final List<Sensor> sensores;
  final int? idEditando;
  final String estadoEditando;
  final TextEditingController ctrlEtiqueta;
  final TextEditingController ctrlTipo;
  final TextEditingController ctrlIdentificador;
  final TextEditingController ctrlDesc;
  final void Function(Sensor) onIniciarEdicion;
  final Future<void> Function(Sensor) onGuardarEdicion;
  final VoidCallback onCancelarEdicion;
  final ValueChanged<String?> onEstadoCambiado;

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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ElevatedButton.icon(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => AgregarSensorAdminScreen(
                controlador: controlador,
                nombreSucursal: nombreSucursal,
                zonaId: zonaId,
                nombreZona: nombreZona,
              ),
            ),
          ),
          icon: const Icon(Icons.add, size: 16),
          label: const Text(
            'Agregar sensor',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: kBotonColor,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ),
        const SizedBox(height: 16),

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
                'Sensores de la zona',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF111827),
                ),
              ),
              const SizedBox(height: 16),
              const Row(
                children: [
                  Expanded(flex: 3, child: Text('Sensor', style: _enc)),
                  Expanded(flex: 2, child: Text('Tipo', style: _enc)),
                  Expanded(flex: 2, child: Text('Identificador', style: _enc)),
                  Expanded(flex: 2, child: Text('Estado', style: _enc)),
                  Expanded(flex: 2, child: Text('Acciones', style: _enc)),
                ],
              ),
              const Divider(height: 16),

              if (cargando)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (error != null)
                Text(
                  error!,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFFDC2626),
                  ),
                )
              else if (sensores.isEmpty)
                const Text(
                  'Esta zona todavÃƒÆ’Ã‚Â­a no tiene sensores.',
                  style: TextStyle(fontSize: 13, color: kTextoSecundario),
                )
              else
                for (int i = 0; i < sensores.length; i++) ...[
                  if (i > 0) const Divider(height: 12),
                  if (idEditando == sensores[i].id)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: TextFormField(
                                  controller: ctrlEtiqueta,
                                  style: const TextStyle(fontSize: 13),
                                  decoration: _deco('Etiqueta'),
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: TextFormField(
                                  controller: ctrlTipo,
                                  style: const TextStyle(fontSize: 13),
                                  decoration: _deco('Tipo'),
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: TextFormField(
                                  controller: ctrlIdentificador,
                                  style: const TextStyle(fontSize: 13),
                                  decoration: _deco('Identificador'),
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: DropdownButtonFormField<String>(
                                  initialValue: estadoEditando,
                                  decoration: _deco('Estado'),
                                  style: const TextStyle(fontSize: 13),
                                  items: ['Activo', 'Inactivo', 'Mantenimiento']
                                      .map(
                                        (op) => DropdownMenuItem(
                                          value: op,
                                          child: Text(op),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: onEstadoCambiado,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Wrap(
                                spacing: 6,
                                children: [
                                  ElevatedButton(
                                    onPressed: () =>
                                        onGuardarEdicion(sensores[i]),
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
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: ctrlDesc,
                          style: const TextStyle(fontSize: 13),
                          maxLines: 2,
                          decoration: _deco('DescripciÃƒÆ’Ã‚Â³n'),
                        ),
                      ],
                    )
                  else
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Text(
                            sensores[i].etiqueta,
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
                            sensores[i].tipo ?? 'ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â',
                            style: const TextStyle(
                              fontSize: 13,
                              color: kTextoSecundario,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            sensores[i].identificadorSenal ??
                                'ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â',
                            style: const TextStyle(
                              fontSize: 13,
                              color: kTextoSecundario,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: switch (sensores[i].estado) {
                              'activo' => const BadgeVerde(texto: 'Activo'),
                              'mantenimiento' => const BadgeAmarillo(
                                texto: 'Mantenimiento',
                              ),
                              _ => const BadgeRojo(texto: 'Inactivo'),
                            },
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: OutlinedButton(
                            onPressed: () => onIniciarEdicion(sensores[i]),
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
                        ),
                      ],
                    ),
                ],
            ],
          ),
        ),
      ],
    );
  }

  static const TextStyle _enc = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    color: kTextoSecundario,
  );
}

class _ContenidoCamaras extends StatelessWidget {
  const _ContenidoCamaras({
    required this.controlador,
    required this.nombreSucursal,
    required this.numeroZona,
    required this.nombreZona,
    required this.estadoZona,
  });

  final ControladorSesion controlador;
  final String nombreSucursal;
  final String numeroZona;
  final String nombreZona;
  final String estadoZona;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ElevatedButton.icon(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => AgregarCamaraAdminScreen(
                controlador: controlador,
                nombreSucursal: nombreSucursal,
                nombreZona: nombreZona,
                estadoZona: estadoZona,
              ),
            ),
          ),
          icon: const Icon(Icons.add, size: 16),
          label: const Text(
            'Agregar cÃƒÆ’Ã‚Â¡mara',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: kBotonColor,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ),
        const SizedBox(height: 16),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.camera_alt_outlined,
                size: 56,
                color: Color(0xFFD1D5DB),
              ),
              const SizedBox(height: 16),
              const Text(
                'Esta zona todavÃƒÆ’Ã‚Â­a no tiene cÃƒÆ’Ã‚Â¡maras.',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF374151),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Agrega una cÃƒÆ’Ã‚Â¡mara para asociar su transmisiÃƒÆ’Ã‚Â³n '
                'a la zona $numeroZona Ãƒâ€šÃ‚Â· $nombreZona.',
                style: const TextStyle(
                  fontSize: 13,
                  color: kTextoSecundario,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
