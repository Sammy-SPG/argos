import 'package:frontend/screens/gerente/ficha_usuario_screen.dart';
import 'package:frontend/screens/gerente/gerente_base_structure.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

class OperadoresScreen extends StatefulWidget {
  const OperadoresScreen({super.key, required this.controlador});

  final ControladorSesion controlador;

  @override
  State<OperadoresScreen> createState() => _OperadoresScreenState();
}

class _OperadoresScreenState extends State<OperadoresScreen> {
  // Controlador para el campo de búsqueda por nombre/identificador.
  final TextEditingController _busqueda = TextEditingController();

  // Estado seleccionado en el dropdown de filtro.
  String _estadoSeleccionado = 'Todos';

  static const List<String> _opcionesEstado = [
    'Todos',
    'Activo',
    'Inactivo',
    'Bloqueado',
  ];

  @override
  void dispose() {
    _busqueda.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GerenteBaseStructure(
      controlador: widget.controlador,
      itemActivo:  1,
      child: _AreaContenido(
        controlador:         widget.controlador,
        busqueda:            _busqueda,
        estadoSeleccionado:  _estadoSeleccionado,
        opcionesEstado:      _opcionesEstado,
        onEstadoCambiado:    (valor) {
          if (valor != null) setState(() => _estadoSeleccionado = valor);
        },
      ),
    );
  }
}

//Contenido
class _AreaContenido extends StatelessWidget {
  const _AreaContenido({
    required this.controlador,
    required this.busqueda,
    required this.estadoSeleccionado,
    required this.opcionesEstado,
    required this.onEstadoCambiado,
  });

  final ControladorSesion         controlador;
  final TextEditingController     busqueda;
  final String                    estadoSeleccionado;
  final List<String>              opcionesEstado;
  final ValueChanged<String?>     onEstadoCambiado;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 32, 32, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Encabezado: título + botón 
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Operadores',
                style: TextStyle(
                  fontSize:   28,
                  fontWeight: FontWeight.bold,
                  color:      Color(0xFF111827),
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => FichaUsuarioScreen(
                      controlador: controlador,
                      modoRegistro: true,
                    ),
                  ),
                ),
                icon:  const Icon(Icons.add, size: 16),
                label: const Text(
                  'Registrar operador',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kBotonColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 12,
                  ),
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // Subtítulo 
          const Text(
            'Operadores de mi sucursal · Solo operadores de Sucursal Centro',
            style: TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
          const SizedBox(height: 20),

          // Tarjeta de búsqueda 
          _TarjetaBusqueda(
            busqueda:           busqueda,
            estadoSeleccionado: estadoSeleccionado,
            opcionesEstado:     opcionesEstado,
            onEstadoCambiado:   onEstadoCambiado,
          ),
          const SizedBox(height: 16),

          // Tabla de operadores 
          _TablaOperadores(controlador: controlador),
        ],
      ),
    );
  }
}

//Busqueda y filtro
class _TarjetaBusqueda extends StatelessWidget {
  const _TarjetaBusqueda({
    required this.busqueda,
    required this.estadoSeleccionado,
    required this.opcionesEstado,
    required this.onEstadoCambiado,
  });

  final TextEditingController busqueda;
  final String                estadoSeleccionado;
  final List<String>          opcionesEstado;
  final ValueChanged<String?> onEstadoCambiado;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color:        Colors.white,
        borderRadius: BorderRadius.circular(10),
        border:       Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Buscar operadores',
            style: TextStyle(
              fontSize:   15,
              fontWeight: FontWeight.bold,
              color:      Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              // Campo de búsqueda
              Expanded(
                flex: 3,
                child: TextField(
                  controller: busqueda,
                  style: const TextStyle(fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'Nombre o identificador',
                    hintStyle: const TextStyle(
                      color: Color(0xFFADB5BD), fontSize: 14,
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: kTextoSecundario,
                      size: 18,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 12,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide:   const BorderSide(color: Color(0xFFCED4DA)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide:   const BorderSide(
                        color: kBotonColor, width: 1.5,
                      ),
                    ),
                    filled:    true,
                    fillColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Dropdown de estado
              Expanded(
                flex: 2,
                child: DropdownButtonFormField<String>(
                  initialValue: estadoSeleccionado,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 12,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide:   const BorderSide(color: Color(0xFFCED4DA)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide:   const BorderSide(
                        color: kBotonColor, width: 1.5,
                      ),
                    ),
                    filled:    true,
                    fillColor: Colors.white,
                  ),
                  items: opcionesEstado
                      .map(
                        (op) => DropdownMenuItem(
                          value: op,
                          child: Text(op, style: const TextStyle(fontSize: 14)),
                        ),
                      )
                      .toList(),
                  onChanged: onEstadoCambiado,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

//Operadores
class _TablaOperadores extends StatelessWidget {
  const _TablaOperadores({required this.controlador});

  final ControladorSesion controlador;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color:        Colors.white,
        borderRadius: BorderRadius.circular(10),
        border:       Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Encabezados 
          const Row(
            children: [
              Expanded(
                flex: 3,
                child: Text(
                  'Nombre / Identificador',
                  style: TextStyle(
                    fontSize:   12,
                    fontWeight: FontWeight.w700,
                    color:      kTextoSecundario,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'Rol',
                  style: TextStyle(
                    fontSize:   12,
                    fontWeight: FontWeight.w700,
                    color:      kTextoSecundario,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'Sucursal',
                  style: TextStyle(
                    fontSize:   12,
                    fontWeight: FontWeight.w700,
                    color:      kTextoSecundario,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'Estado',
                  style: TextStyle(
                    fontSize:   12,
                    fontWeight: FontWeight.w700,
                    color:      kTextoSecundario,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'Acciones',
                  style: TextStyle(
                    fontSize:   12,
                    fontWeight: FontWeight.w700,
                    color:      kTextoSecundario,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 16),

          // Ana Pérez 
          _FilaOperador(
            nombre:      'Ana Pérez · OP-001',
            rol:         'Operador',
            sucursal:    'Centro',
            estadoWidget: const BadgeVerde(texto: 'Activo'),
            onVerFicha:  () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => FichaUsuarioScreen(controlador: controlador),
              ),
            ),
          ),
          const Divider(height: 16),

          _FilaOperador(
            nombre:      'Luis Ramírez · OP-002',
            rol:         'Operador',
            sucursal:    'Centro',
            estadoWidget: const BadgeVerde(texto: 'Activo'),
            onVerFicha:  () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => FichaUsuarioScreen(controlador: controlador),
              ),
            ),
          ),
          const Divider(height: 16),

          const Text(
            '2 operadores · Estado actual de la sucursal. '
            'Los bloqueos temporales se consultan en la ficha de cada usuario.',
            style: TextStyle(fontSize: 12, color: kTextoSecundario),
          ),
        ],
      ),
    );
  }
}

class _FilaOperador extends StatelessWidget {
  const _FilaOperador({
    required this.nombre,
    required this.rol,
    required this.sucursal,
    required this.estadoWidget,
    required this.onVerFicha,
  });

  final String       nombre;
  final String       rol;
  final String       sucursal;
  final Widget       estadoWidget;
  final VoidCallback onVerFicha;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: Text(
            nombre,
            style: const TextStyle(
              fontSize:   13,
              fontWeight: FontWeight.w500,
              color:      Color(0xFF111827),
            ),
          ),
        ),
        Expanded(
          flex: 2,
          child: Text(
            rol,
            style: const TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
        ),
        Expanded(
          flex: 2,
          child: Text(
            sucursal,
            style: const TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
        ),
        Expanded(
          flex: 2,
          child: Align(alignment: Alignment.centerLeft, child: estadoWidget),
        ),
        SizedBox(
          width: 90,
          child: OutlinedButton(
            onPressed: onVerFicha,
            style: OutlinedButton.styleFrom(
              foregroundColor: kBotonColor,
              side:    const BorderSide(color: Color(0xFFBFDBFE)),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            child: const Text(
              'Ver ficha',
              style: TextStyle(fontSize: 12),
            ),
          ),
        ),
      ],
    );
  }
}
