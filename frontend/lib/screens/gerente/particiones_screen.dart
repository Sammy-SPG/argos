
import 'package:frontend/screens/gerente/gerente_base_structure.dart';
import 'package:frontend/screens/gerente/zonas_particion_screen.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';


class _DatosParticion {
  _DatosParticion({
    required this.nombre,
    required this.numeroCuenta,
    required this.zonas,
  });

  String nombre;
  String numeroCuenta;
  String zonas;
}

class ParticionesScreen extends StatefulWidget {
  const ParticionesScreen({super.key, required this.controlador});

  final ControladorSesion controlador;

  @override
  State<ParticionesScreen> createState() => _ParticionesScreenState();
}

class _ParticionesScreenState extends State<ParticionesScreen> {
  //  Estado para agregar nueva partición 
  bool _agregandoParticion = false;
  final _formKeyParticion  = GlobalKey<FormState>();
  final _ctrlNombre        = TextEditingController();
  final _ctrlCuenta        = TextEditingController();
  String _estadoNuevaParticion = 'Activa';
  final _ctrlZonas         = TextEditingController();

  //  Estado para edición inline 
  int?  _indiceEditando;
  final _ctrlEditNombre  = TextEditingController();
  final _ctrlEditCuenta  = TextEditingController();

  //  Datos estáticos
  final List<_DatosParticion> _particiones = [
    _DatosParticion(nombre: 'Partición 01', numeroCuenta: '0001', zonas: '2'),
    _DatosParticion(nombre: 'Partición 02', numeroCuenta: '0002', zonas: '1'),
  ];

  @override
  void dispose() {
    _ctrlNombre.dispose();
    _ctrlCuenta.dispose();
    _ctrlZonas.dispose();
    _ctrlEditNombre.dispose();
    _ctrlEditCuenta.dispose();
    super.dispose();
  }

  void _iniciarEdicion(int indice) {
    setState(() {
      _indiceEditando = indice;
      _ctrlEditNombre.text = _particiones[indice].nombre;
      _ctrlEditCuenta.text = _particiones[indice].numeroCuenta;
    });
  }

  Future<void> _guardarEdicion(int indice) async {
    setState(() {
      _particiones[indice].nombre       = _ctrlEditNombre.text.trim();
      _particiones[indice].numeroCuenta = _ctrlEditCuenta.text.trim();
      _indiceEditando = null;
    });
    await ArgosDialogo.mostrar(
      context,
      titulo:  'Partición actualizada',
      mensaje: 'Los cambios fueron guardados correctamente.',
      tipo:    TipoDialogoArgos.exito,
    );
  }

  void _cancelarEdicion() => setState(() => _indiceEditando = null);

  Future<void> _guardarNuevaParticion() async {
    if (!_formKeyParticion.currentState!.validate()) return;
    final nombre  = _ctrlNombre.text.trim();
    final cuenta  = _ctrlCuenta.text.trim();
    final zonas   = int.tryParse(_ctrlZonas.text.trim()) ?? 0;
    _ctrlNombre.clear();
    _ctrlCuenta.clear();
    _ctrlZonas.clear();
    setState(() {
      _agregandoParticion = false;
      _estadoNuevaParticion = 'Activa';
    });
    await ArgosDialogo.mostrar(
      context,
      titulo:  'Partición creada',
      mensaje: 'La partición "$nombre" fue agregada correctamente.',
      tipo:    TipoDialogoArgos.exito,
    );
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ZonasParticionScreen(
          controlador:    widget.controlador,
          nombreParticion: nombre,
          numeroCuenta:   cuenta,
          numeroZonasInicial: zonas > 0 ? zonas : null,
        ),
      ),
    );
  }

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
            const Text(
              'Particiones',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Sucursal Centro',
              style: TextStyle(fontSize: 13, color: kTextoSecundario),
            ),
            const SizedBox(height: 20),

            // Tarjeta de métricas 
            const _TarjetaMetricasParticion(),
            const SizedBox(height: 16),

            // Botón agregar partición 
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

            // Tabla de particiones 
            _TarjetaListaParticiones(
              controlador:          widget.controlador,
              particiones:          _particiones,
              agregandoParticion:   _agregandoParticion,
              formKeyParticion:     _formKeyParticion,
              ctrlNombre:           _ctrlNombre,
              ctrlCuenta:           _ctrlCuenta,
              estadoNuevaParticion: _estadoNuevaParticion,
              ctrlZonas:            _ctrlZonas,
              indiceEditando:       _indiceEditando,
              ctrlEditNombre:       _ctrlEditNombre,
              ctrlEditCuenta:       _ctrlEditCuenta,
              onGuardarNueva:       _guardarNuevaParticion,
              onCancelarNueva:      () => setState(() {
                _agregandoParticion = false;
                _estadoNuevaParticion = 'Activa';
                _ctrlNombre.clear();
                _ctrlCuenta.clear();
                _ctrlZonas.clear();
              }),
              onEstadoCambiado:     (v) {
                if (v != null) setState(() => _estadoNuevaParticion = v);
              },
              onIniciarEdicion:     _iniciarEdicion,
              onGuardarEdicion:     _guardarEdicion,
              onCancelarEdicion:    _cancelarEdicion,
            ),
          ],
        ),
      ),
    );
  }
}

//Metricas
class _TarjetaMetricasParticion extends StatelessWidget {
  const _TarjetaMetricasParticion();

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
              children: const [
                Text(
                  '2',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF111827),
                  ),
                ),
                SizedBox(height: 4),
                Text(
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
                children: const [
                  Text(
                    '3',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF111827),
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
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

//Lista de particiones
class _TarjetaListaParticiones extends StatelessWidget {
  const _TarjetaListaParticiones({
    required this.controlador,
    required this.particiones,
    required this.agregandoParticion,
    required this.formKeyParticion,
    required this.ctrlNombre,
    required this.ctrlCuenta,
    required this.estadoNuevaParticion,
    required this.ctrlZonas,
    required this.indiceEditando,
    required this.ctrlEditNombre,
    required this.ctrlEditCuenta,
    required this.onGuardarNueva,
    required this.onCancelarNueva,
    required this.onEstadoCambiado,
    required this.onIniciarEdicion,
    required this.onGuardarEdicion,
    required this.onCancelarEdicion,
  });

  final ControladorSesion         controlador;
  final List<_DatosParticion>     particiones;
  final bool                      agregandoParticion;
  final GlobalKey<FormState>      formKeyParticion;
  final TextEditingController     ctrlNombre;
  final TextEditingController     ctrlCuenta;
  final String                    estadoNuevaParticion;
  final TextEditingController     ctrlZonas;
  final int?                      indiceEditando;
  final TextEditingController     ctrlEditNombre;
  final TextEditingController     ctrlEditCuenta;
  final VoidCallback              onGuardarNueva;
  final VoidCallback              onCancelarNueva;
  final ValueChanged<String?>     onEstadoCambiado;
  final void Function(int)        onIniciarEdicion;
  final Future<void> Function(int) onGuardarEdicion;
  final VoidCallback              onCancelarEdicion;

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
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Colors.red, width: 1.5),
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

          // Encabezados
          const Row(
            children: [
              Expanded(
                flex: 3,
                child: Text(
                  'Partición',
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
                  'Número de cuenta',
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
                flex: 1,
                child: Text(
                  'Zonas',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: kTextoSecundario,
                  ),
                ),
              ),
              Expanded(
                flex: 3,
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

          // Particiones editables
          for (int i = 0; i < particiones.length; i++) ...[
            if (i > 0) const Divider(height: 12),
            if (indiceEditando == i)
              //Editable
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: TextFormField(
                        controller: ctrlEditNombre,
                        style: const TextStyle(fontSize: 13),
                        decoration: _inputDeco('Nombre'),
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
                        decoration: _inputDeco('Número de cuenta'),
                      ),
                    ),
                  ),
                  const Expanded(flex: 2, child: SizedBox()),
                  const Expanded(flex: 1, child: SizedBox()),
                  Expanded(
                    flex: 3,
                    child: Wrap(
                      spacing: 8,
                      children: [
                        ElevatedButton(
                          onPressed: () => onGuardarEdicion(i),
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
                            side: const BorderSide(color: Color(0xFFD1D5DB)),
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
              // Sin editar
              _FilaParticion(
                nombre:        particiones[i].nombre,
                numeroCuenta:  particiones[i].numeroCuenta,
                estadoWidget:  const BadgeVerde(texto: 'Activa'),
                zonas:         particiones[i].zonas,
                onVerZona: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ZonasParticionScreen(
                      controlador:    controlador,
                      nombreParticion: particiones[i].nombre,
                      numeroCuenta:   particiones[i].numeroCuenta,
                    ),
                  ),
                ),
                onEditar:      () => onIniciarEdicion(i),
                mostrarEditar: true,
              ),
          ],

          // Zonas sin partición
          const Divider(height: 12),
          _FilaParticion(
            nombre:       'Zonas sin partición',
            numeroCuenta: '—',
            estadoWidget: const SizedBox.shrink(),
            zonas:        '—',
            onVerZona: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ZonasParticionScreen(
                  controlador:    controlador,
                  nombreParticion: 'Sin partición',
                  numeroCuenta:   '—',
                ),
              ),
            ),
            etiquetaVerZona: 'Ver zonas',
            mostrarEditar: false,
          ),

          //Agregar nueva partición 
          if (agregandoParticion) ...[
            const Divider(height: 12),
            Form(
              key: formKeyParticion,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: TextFormField(
                        controller: ctrlNombre,
                        style: const TextStyle(fontSize: 13),
                        decoration: _inputDeco('Nombre de la partición *'),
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
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: DropdownButtonFormField<String>(
                        initialValue: estadoNuevaParticion,
                        decoration: _inputDeco('Estado *'),
                        style: const TextStyle(fontSize: 13, color: Color(0xFF111827)),
                        items: ['Activa', 'Inactiva'].map((op) =>
                          DropdownMenuItem(value: op, child: Text(op)),
                        ).toList(),
                        onChanged: onEstadoCambiado,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: TextFormField(
                        controller: ctrlZonas,
                        style: const TextStyle(fontSize: 13),
                        keyboardType: TextInputType.number,
                        decoration: _inputDeco('Zonas *'),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'Obligatorio';
                          final n = int.tryParse(v.trim());
                          if (n == null || n <= 0) return 'Entero > 0';
                          return null;
                        },
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Wrap(
                      spacing: 8,
                      children: [
                        ElevatedButton(
                          onPressed: onGuardarNueva,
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
                          child: const Text('Guardar partición',
                              style: TextStyle(fontSize: 12)),
                        ),
                        OutlinedButton(
                          onPressed: onCancelarNueva,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF374151),
                            side: const BorderSide(color: Color(0xFFD1D5DB)),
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
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// Tabla de particiones.
class _FilaParticion extends StatelessWidget {
  const _FilaParticion({
    required this.nombre,
    required this.numeroCuenta,
    required this.estadoWidget,
    required this.zonas,
    required this.onVerZona,
    this.onEditar,
    this.etiquetaVerZona = 'Ver zona',
    this.mostrarEditar = true,
  });

  final String nombre;
  final String numeroCuenta;
  final Widget estadoWidget;
  final String zonas;
  final VoidCallback onVerZona;
  final VoidCallback? onEditar;
  final String etiquetaVerZona;
  final bool mostrarEditar;

  @override
  Widget build(BuildContext context) {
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
        Expanded(flex: 2, child: Align(alignment: Alignment.centerLeft, child: estadoWidget)),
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
              if (mostrarEditar)
                OutlinedButton(
                  onPressed: onEditar ?? () {},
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
    );
  }
}
