import 'package:frontend/screens/gerente/agregar_camara_screen.dart';
import 'package:frontend/screens/gerente/agregar_sensor_screen.dart';
import 'package:frontend/screens/gerente/gerente_base_structure.dart';
import 'package:frontend/services/gerente/monitoreo_service.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

// Equipos de una zona: sensores conectados al API y cámaras pendientes.
class EquiposZonaScreen extends StatefulWidget {
  const EquiposZonaScreen({
    super.key,
    required this.controlador,
    required this.zonaId,
    required this.numeroZona,
    required this.nombreZona,
    required this.estadoZona,
  });

  final ControladorSesion controlador;
  final int zonaId;
  final String numeroZona;
  final String nombreZona;
  final String estadoZona;

  @override
  State<EquiposZonaScreen> createState() => _EquiposZonaScreenState();
}

class _EquiposZonaScreenState extends State<EquiposZonaScreen> {
  late final MonitoreoService _service;

  int _tabActivo = 0;
  bool _cargando = true;
  String? _error;
  List<Sensor> _sensores = [];

  // Edición inline de sensor.
  int? _idEditandoSensor;
  String _estadoEditandoSensor = 'Activo';
  final _ctrlEtiqueta = TextEditingController();
  final _ctrlTipo = TextEditingController();
  final _ctrlIdentificador = TextEditingController();
  final _ctrlDescripcion = TextEditingController();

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
    _ctrlEtiqueta.dispose();
    _ctrlTipo.dispose();
    _ctrlIdentificador.dispose();
    _ctrlDescripcion.dispose();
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
      _sensores = [];
    } catch (_) {
      _error = 'Ocurrió un error inesperado.';
      _sensores = [];
    }
    if (mounted) setState(() => _cargando = false);
  }

  void _iniciarEdicionSensor(Sensor sensor) {
    setState(() {
      _idEditandoSensor = sensor.id;
      _ctrlEtiqueta.text = sensor.etiqueta;
      _ctrlTipo.text = sensor.tipo ?? '';
      _ctrlIdentificador.text = sensor.identificadorSenal ?? '';
      _ctrlDescripcion.text = sensor.descripcion;
      _estadoEditandoSensor = sensor.estadoEtiqueta;
    });
  }

  Future<void> _guardarEdicionSensor(Sensor sensor) async {
    try {
      await _service.actualizarSensor(
        widget.zonaId,
        sensor.id,
        etiqueta: _ctrlEtiqueta.text,
        tipo: _ctrlTipo.text,
        identificadorSenal: _ctrlIdentificador.text,
        descripcion: _ctrlDescripcion.text,
        estado: _estadoEditandoSensor,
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
    setState(() => _idEditandoSensor = null);
    await ArgosDialogo.mostrar(
      context,
      titulo: 'Sensor actualizado',
      mensaje: 'Los cambios del sensor fueron guardados correctamente.',
      tipo: TipoDialogoArgos.exito,
    );
    await _cargar();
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
              'Zona ${widget.nombreZona} · ${widget.estadoZona}',
              style: const TextStyle(fontSize: 13, color: kTextoSecundario),
            ),
            const SizedBox(height: 20),

            _TabsSensoresCamaras(
              sensores: _sensores.length,
              tabActivo: _tabActivo,
              onTabCambiado: (i) => setState(() => _tabActivo = i),
            ),
            const SizedBox(height: 20),

            if (_tabActivo == 0)
              _ContenidoSensores(
                controlador: widget.controlador,
                zonaId: widget.zonaId,
                nombreZona: widget.nombreZona,
                cargando: _cargando,
                error: _error,
                sensores: _sensores,
                idEditandoSensor: _idEditandoSensor,
                estadoEditandoSensor: _estadoEditandoSensor,
                ctrlEtiqueta: _ctrlEtiqueta,
                ctrlTipo: _ctrlTipo,
                ctrlIdentificador: _ctrlIdentificador,
                ctrlDescripcion: _ctrlDescripcion,
                onIniciarEdicion: _iniciarEdicionSensor,
                onGuardarEdicion: _guardarEdicionSensor,
                onCancelarEdicion: () =>
                    setState(() => _idEditandoSensor = null),
                onEstadoSensorCambiado: (v) {
                  if (v != null) {
                    setState(() => _estadoEditandoSensor = v);
                  }
                },
              )
            else
              _ContenidoCamaras(
                controlador: widget.controlador,
                numeroZona: widget.numeroZona,
                nombreZona: widget.nombreZona,
                estadoZona: widget.estadoZona,
              ),
            const SizedBox(height: 16),

            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                '← Volver a zonas',
                style: TextStyle(fontSize: 13, color: kBotonColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Tabs de sensores y cámaras con su conteo real.
class _TabsSensoresCamaras extends StatelessWidget {
  const _TabsSensoresCamaras({
    required this.sensores,
    required this.tabActivo,
    required this.onTabCambiado,
  });

  final int sensores;
  final int tabActivo;
  final ValueChanged<int> onTabCambiado;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _BotonTab(
          label: 'Sensores ($sensores)',
          activo: tabActivo == 0,
          onTap: () => onTabCambiado(0),
        ),
        const SizedBox(width: 8),
        _BotonTab(
          label: 'Cámaras',
          activo: tabActivo == 1,
          onTap: () => onTabCambiado(1),
        ),
      ],
    );
  }
}

// Botón individual que actúa como tab.
class _BotonTab extends StatelessWidget {
  const _BotonTab({
    required this.label,
    required this.activo,
    required this.onTap,
  });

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

// Tab de sensores con alta, edición y estado.
class _ContenidoSensores extends StatelessWidget {
  const _ContenidoSensores({
    required this.controlador,
    required this.zonaId,
    required this.nombreZona,
    required this.cargando,
    required this.error,
    required this.sensores,
    required this.idEditandoSensor,
    required this.estadoEditandoSensor,
    required this.ctrlEtiqueta,
    required this.ctrlTipo,
    required this.ctrlIdentificador,
    required this.ctrlDescripcion,
    required this.onIniciarEdicion,
    required this.onGuardarEdicion,
    required this.onCancelarEdicion,
    required this.onEstadoSensorCambiado,
  });

  final ControladorSesion controlador;
  final int zonaId;
  final String nombreZona;
  final bool cargando;
  final String? error;
  final List<Sensor> sensores;
  final int? idEditandoSensor;
  final String estadoEditandoSensor;
  final TextEditingController ctrlEtiqueta;
  final TextEditingController ctrlTipo;
  final TextEditingController ctrlIdentificador;
  final TextEditingController ctrlDescripcion;
  final void Function(Sensor) onIniciarEdicion;
  final Future<void> Function(Sensor) onGuardarEdicion;
  final VoidCallback onCancelarEdicion;
  final ValueChanged<String?> onEstadoSensorCambiado;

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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ElevatedButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => AgregarSensorScreen(
                controlador: controlador,
                zonaId: zonaId,
                nombreZona: nombreZona,
              ),
            ),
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
          child: const Text(
            '+ Agregar sensor',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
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
                  Expanded(flex: 3, child: Text('Sensor', style: _encabezado)),
                  Expanded(flex: 2, child: Text('Tipo', style: _encabezado)),
                  Expanded(
                    flex: 2,
                    child: Text('Identificador', style: _encabezado),
                  ),
                  Expanded(flex: 2, child: Text('Estado', style: _encabezado)),
                  Expanded(
                    flex: 2,
                    child: Text('Acciones', style: _encabezado),
                  ),
                ],
              ),
              const Divider(height: 16),

              if (cargando)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (error != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    error!,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFFDC2626),
                    ),
                  ),
                )
              else if (sensores.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    'Esta zona todavía no tiene sensores registrados.',
                    style: TextStyle(fontSize: 13, color: kTextoSecundario),
                  ),
                )
              else
                for (int i = 0; i < sensores.length; i++) ...[
                  if (i > 0) const Divider(height: 12),
                  if (idEditandoSensor == sensores[i].id)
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
                                  decoration: _inputDeco('Etiqueta'),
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
                                  decoration: _inputDeco('Tipo'),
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
                                  decoration: _inputDeco('Identificador'),
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: DropdownButtonFormField<String>(
                                  initialValue: estadoEditandoSensor,
                                  decoration: _inputDeco('Estado'),
                                  style: const TextStyle(fontSize: 13),
                                  items: ['Activo', 'Inactivo', 'Mantenimiento']
                                      .map(
                                        (op) => DropdownMenuItem(
                                          value: op,
                                          child: Text(op),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: onEstadoSensorCambiado,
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
                          controller: ctrlDescripcion,
                          style: const TextStyle(fontSize: 13),
                          maxLines: 2,
                          decoration: _inputDeco('Descripción'),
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
                            sensores[i].tipo ?? '—',
                            style: const TextStyle(
                              fontSize: 13,
                              color: kTextoSecundario,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            sensores[i].identificadorSenal ?? '—',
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

  static const TextStyle _encabezado = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    color: kTextoSecundario,
  );
}

// Tab de cámaras: la integración queda pendiente en el API.
class _ContenidoCamaras extends StatelessWidget {
  const _ContenidoCamaras({
    required this.controlador,
    required this.numeroZona,
    required this.nombreZona,
    required this.estadoZona,
  });

  final ControladorSesion controlador;
  final String numeroZona;
  final String nombreZona;
  final String estadoZona;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ElevatedButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => AgregarCamaraScreen(
                controlador: controlador,
                nombreZona: nombreZona,
                estadoZona: estadoZona,
              ),
            ),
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
          child: const Text(
            '+ Agregar cámara',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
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
                'Integración de cámaras próximamente.',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF374151),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'El API todavía no expone las rutas de cámaras de la zona '
                '$numeroZona · $nombreZona. Cuando existan, aquí se listarán, '
                'crearán y editarán.',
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
