import 'package:frontend/screens/gerente/agregar_camara_screen.dart';
import 'package:frontend/screens/gerente/agregar_sensor_screen.dart';
import 'package:frontend/screens/gerente/gerente_base_structure.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';


class EquiposZonaScreen extends StatefulWidget {
  const EquiposZonaScreen({
    super.key,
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
  State<EquiposZonaScreen> createState() => _EquiposZonaScreenState();
}

class _EquiposZonaScreenState extends State<EquiposZonaScreen> {
  /// 0 = Sensores, 1 = Cámaras
  int _tabActivo = 0;

  //Sensor que está siendo editado, null = ninguno
  int? _indiceEditandoSensor;
  String _estadoEditandoSensor = 'Activo';
  final _ctrlEtiqueta     = TextEditingController();
  final _ctrlTipo         = TextEditingController();
  final _ctrlIdentificador = TextEditingController();

  @override
  void dispose() {
    _ctrlEtiqueta.dispose();
    _ctrlTipo.dispose();
    _ctrlIdentificador.dispose();
    super.dispose();
  }

  void _iniciarEdicionSensor({
    required int indice,
    required String etiqueta,
    required String tipo,
    required String identificador,
    String estado = 'Activo',
  }) {
    setState(() {
      _indiceEditandoSensor   = indice;
      _ctrlEtiqueta.text      = etiqueta;
      _ctrlTipo.text          = tipo;
      _ctrlIdentificador.text = identificador;
      _estadoEditandoSensor   = estado;
    });
  }

  Future<void> _guardarEdicionSensor() async {
    setState(() => _indiceEditandoSensor = null);
    await ArgosDialogo.mostrar(
      context,
      titulo:  'Sensor actualizado',
      mensaje: 'Los cambios del sensor fueron guardados correctamente.',
      tipo:    TipoDialogoArgos.exito,
    );
  }

  void _cancelarEdicionSensor() => setState(() => _indiceEditandoSensor = null);

  @override
  Widget build(BuildContext context) {
    return GerenteBaseStructure(
      controlador: widget.controlador,
      itemActivo: 3,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(32, 32, 32, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Título y subtítulo 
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
              style:
                  const TextStyle(fontSize: 13, color: kTextoSecundario),
            ),
            const SizedBox(height: 20),

            // Tabs 
            _TabsSensoresCamaras(
              tabActivo: _tabActivo,
              onTabCambiado: (i) => setState(() => _tabActivo = i),
            ),
            const SizedBox(height: 20),

            // Contenido según tab 
            if (_tabActivo == 0)
              _ContenidoSensores(
                controlador: widget.controlador,
                nombreZona: widget.nombreZona,
                estadoZona: widget.estadoZona,
                indiceEditandoSensor: _indiceEditandoSensor,
                estadoEditandoSensor: _estadoEditandoSensor,
                ctrlEtiqueta:        _ctrlEtiqueta,
                ctrlTipo:            _ctrlTipo,
                ctrlIdentificador:   _ctrlIdentificador,
                onIniciarEdicion:    _iniciarEdicionSensor,
                onGuardarEdicion:    _guardarEdicionSensor,
                onCancelarEdicion:   _cancelarEdicionSensor,
                onEstadoSensorCambiado: (v) {
                  if (v != null) setState(() => _estadoEditandoSensor = v);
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

            // Botón volver 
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

//Tabs de sensores y camaras
class _TabsSensoresCamaras extends StatelessWidget {
  const _TabsSensoresCamaras({
    required this.tabActivo,
    required this.onTabCambiado,
  });

  final int tabActivo;
  final ValueChanged<int> onTabCambiado;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _BotoTab(
          label: 'Sensores (1)',
          activo: tabActivo == 0,
          onTap: () => onTabCambiado(0),
        ),
        const SizedBox(width: 8),
        _BotoTab(
          label: 'Cámaras (0)',
          activo: tabActivo == 1,
          onTap: () => onTabCambiado(1),
        ),
      ],
    );
  }
}

// Botón individual que actúa como tab.
class _BotoTab extends StatelessWidget {
  const _BotoTab({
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

//Tab sensor
class _ContenidoSensores extends StatelessWidget {
  const _ContenidoSensores({
    required this.controlador,
    required this.nombreZona,
    required this.estadoZona,
    required this.indiceEditandoSensor,
    required this.estadoEditandoSensor,
    required this.ctrlEtiqueta,
    required this.ctrlTipo,
    required this.ctrlIdentificador,
    required this.onIniciarEdicion,
    required this.onGuardarEdicion,
    required this.onCancelarEdicion,
    required this.onEstadoSensorCambiado,
  });

  final ControladorSesion  controlador;
  final String             nombreZona;
  final String             estadoZona;
  final int?               indiceEditandoSensor;
  final String             estadoEditandoSensor;
  final TextEditingController ctrlEtiqueta;
  final TextEditingController ctrlTipo;
  final TextEditingController ctrlIdentificador;
  final void Function({
    required int    indice,
    required String etiqueta,
    required String tipo,
    required String identificador,
    String          estado,
  }) onIniciarEdicion;
  final Future<void> Function() onGuardarEdicion;
  final VoidCallback             onCancelarEdicion;
  final ValueChanged<String?>    onEstadoSensorCambiado;

  static InputDecoration _inputDeco(String hint) => InputDecoration(
        hintText: hint,
        hintStyle:
            const TextStyle(color: Color(0xFFADB5BD), fontSize: 13),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Botón agregar sensor
        ElevatedButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => AgregarSensorScreen(
                controlador: controlador,
                nombreZona: nombreZona,
                estadoZona: estadoZona,
              ),
            ),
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
          child: const Text(
            '+ Agregar sensor',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 16),

        // Tabla de sensores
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

              // Encabezados
              const Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Text(
                      'Sensor',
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
                      'Tipo',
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
                      'Identificador',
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
                      'Estado',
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
                      'Acciones',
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

              // Sensor de movimiento
              if (indiceEditandoSensor == 0)
                // edición 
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
                          style: const TextStyle(fontSize: 13, color: Color(0xFF111827)),
                          items: ['Activo', 'Inactivo', 'Mantenimiento', 'Eliminado']
                              .map((op) => DropdownMenuItem(value: op, child: Text(op)))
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
                            onPressed: onGuardarEdicion,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: kBotonColor,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6,
                              ),
                              elevation: 1,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            child: const Text('Guardar',
                                style: TextStyle(fontSize: 12)),
                          ),
                          OutlinedButton(
                            onPressed: onCancelarEdicion,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF374151),
                              side: const BorderSide(
                                  color: Color(0xFFD1D5DB)),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            child: const Text('Cancelar',
                                style: TextStyle(fontSize: 12)),
                          ),
                        ],
                      ),
                    ),
                  ],
                )
              else
                // lectura 
                Row(
                  children: [
                    const Expanded(
                      flex: 3,
                      child: Text(
                        'Sensor de movimiento',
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
                        'Movimiento',
                        style: TextStyle(fontSize: 13, color: kTextoSecundario),
                      ),
                    ),
                    const Expanded(
                      flex: 2,
                      child: Text(
                        '5-04',
                        style: TextStyle(fontSize: 13, color: kTextoSecundario),
                      ),
                    ),
                    const Expanded(
                      flex: 2,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: BadgeVerde(texto: 'Activo'),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: OutlinedButton(
                        onPressed: () => onIniciarEdicion(
                          indice:       0,
                          etiqueta:     'Sensor de movimiento',
                          tipo:         'Movimiento',
                          identificador: '5-04',
                          estado:       'Activo',
                        ),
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
          ),
        ),
      ],
    );
  }
}

//Tabs de camaras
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
        // Agregar cámara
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
            '+ Agregar cámara',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 16),

        // Estado vacío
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
                'Esta zona todavía no tiene cámaras.',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF374151),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Agrega una cámara para asociar su transmisión '
                'a la zona $numeroZona · $nombreZona.',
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
