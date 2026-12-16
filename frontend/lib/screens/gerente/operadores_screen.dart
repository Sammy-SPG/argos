import 'package:frontend/screens/gerente/ficha_usuario_screen.dart';
import 'package:frontend/screens/gerente/gerente_base_structure.dart';
import 'package:frontend/services/gerente/operador_service.dart';
import 'package:frontend/services/gerente/sucursal_service.dart' as svc;
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/state/gerente/controlador_operadores.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

// Listado de operadores de la sucursal asignada al gerente.
class OperadoresScreen extends StatefulWidget {
  const OperadoresScreen({super.key, required this.controlador});

  final ControladorSesion controlador;

  @override
  State<OperadoresScreen> createState() => _OperadoresScreenState();
}

class _OperadoresScreenState extends State<OperadoresScreen> {
  final TextEditingController _busqueda = TextEditingController();
  String _estadoSeleccionado = 'Todos';

  static const List<String> _opcionesEstado = [
    'Todos',
    'Activo',
    'Inactivo',
    'Bloqueado',
  ];

  late final ControladorOperadores _controladorOperadores;

  // Nombre real de la sucursal asignada al gerente.
  String _nombreSucursal = '—';

  @override
  void initState() {
    super.initState();
    final sesion = widget.controlador.sesion;
    _controladorOperadores = ControladorOperadores(
      token: widget.controlador.token ?? '',
      sucursalId: sesion?.sucursalId ?? 0,
    );
    _controladorOperadores.cargar();
    _cargarNombreSucursal();
  }

  Future<void> _cargarNombreSucursal() async {
    final sesion = widget.controlador.sesion;
    final idSucursal = sesion?.sucursalId;
    if (idSucursal == null) return;
    try {
      final servicio = svc.SucursalService(
        token: widget.controlador.token ?? '',
      );
      final sucursal = await servicio.obtener(idSucursal);
      if (!mounted) return;
      setState(() => _nombreSucursal = sucursal.nombre);
    } catch (_) {
      // Sin nombre disponible se mantiene el guion.
    }
  }

  @override
  void dispose() {
    _busqueda.dispose();
    _controladorOperadores.dispose();
    super.dispose();
  }

  void _recargar() {
    _controladorOperadores.cargar(
      busqueda: _busqueda.text,
      estado: _estadoSeleccionado,
    );
  }

  @override
  Widget build(BuildContext context) {
    return GerenteBaseStructure(
      controlador: widget.controlador,
      itemActivo: 1,
      child: ListenableBuilder(
        listenable: _controladorOperadores,
        builder: (context, _) {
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
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF111827),
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => FichaUsuarioScreen(
                            controlador: widget.controlador,
                            modoRegistro: true,
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text(
                        'Registrar operador',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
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
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Operadores de mi sucursal · Alta, consulta y edición de cuentas',
                  style: TextStyle(fontSize: 13, color: kTextoSecundario),
                ),
                const SizedBox(height: 20),

                // Tarjeta de búsqueda y filtros
                _TarjetaBusqueda(
                  busqueda: _busqueda,
                  estadoSeleccionado: _estadoSeleccionado,
                  opcionesEstado: _opcionesEstado,
                  onBuscar: _recargar,
                  onEstadoCambiado: (valor) {
                    if (valor != null) {
                      setState(() => _estadoSeleccionado = valor);
                      _recargar();
                    }
                  },
                ),
                const SizedBox(height: 16),

                // Tabla de operadores
                _TablaOperadores(
                  controladorOperadores: _controladorOperadores,
                  controlador: widget.controlador,
                  nombreSucursal: _nombreSucursal,
                  onVolverDeFicha: _recargar,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// Búsqueda por nombre o número de control y filtro por estado.
class _TarjetaBusqueda extends StatelessWidget {
  const _TarjetaBusqueda({
    required this.busqueda,
    required this.estadoSeleccionado,
    required this.opcionesEstado,
    required this.onBuscar,
    required this.onEstadoCambiado,
  });

  final TextEditingController busqueda;
  final String estadoSeleccionado;
  final List<String> opcionesEstado;
  final VoidCallback onBuscar;
  final ValueChanged<String?> onEstadoCambiado;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder borde(Color color, [double ancho = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(color: color, width: ancho),
        );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Buscar operadores',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: TextField(
                  controller: busqueda,
                  style: const TextStyle(fontSize: 14),
                  onSubmitted: (_) => onBuscar(),
                  decoration: InputDecoration(
                    hintText: 'Nombre o número de control',
                    hintStyle: const TextStyle(
                      color: Color(0xFFADB5BD),
                      fontSize: 14,
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: kTextoSecundario,
                      size: 18,
                    ),
                    suffixIcon: IconButton(
                      icon: const Icon(
                        Icons.arrow_forward,
                        size: 18,
                        color: kBotonColor,
                      ),
                      onPressed: onBuscar,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    enabledBorder: borde(const Color(0xFFCED4DA)),
                    focusedBorder: borde(kBotonColor, 1.5),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: DropdownButtonFormField<String>(
                  initialValue: estadoSeleccionado,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    enabledBorder: borde(const Color(0xFFCED4DA)),
                    focusedBorder: borde(kBotonColor, 1.5),
                    filled: true,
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

// Tabla de operadores alimentada por GET /usuarios.
class _TablaOperadores extends StatelessWidget {
  const _TablaOperadores({
    required this.controladorOperadores,
    required this.controlador,
    required this.nombreSucursal,
    required this.onVolverDeFicha,
  });

  final ControladorOperadores controladorOperadores;
  final ControladorSesion controlador;
  final String nombreSucursal;
  final VoidCallback onVolverDeFicha;

  Widget _badgeEstado(String estadoEtiqueta) {
    if (estadoEtiqueta == 'Bloqueado') {
      return BadgeAmarillo(texto: estadoEtiqueta);
    }
    if (estadoEtiqueta == 'Activo') {
      return BadgeVerde(texto: estadoEtiqueta);
    }
    return BadgeRojo(texto: estadoEtiqueta);
  }

  @override
  Widget build(BuildContext context) {
    final estado = controladorOperadores;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Expanded(
                flex: 3,
                child: Text(
                  'Nombre / Identificador',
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
                  'Rol',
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
                  'Sucursal',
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

          if (estado.cargando)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (estado.error != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                estado.error!,
                style: const TextStyle(fontSize: 13, color: Color(0xFFDC2626)),
              ),
            )
          else if (estado.operadores.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Text(
                'No se encontraron operadores con esos filtros.',
                style: TextStyle(fontSize: 13, color: kTextoSecundario),
              ),
            )
          else ...[
            for (int i = 0; i < estado.operadores.length; i++) ...[
              if (i > 0) const Divider(height: 16),
              _FilaOperador(
                operador: estado.operadores[i],
                nombreSucursal: nombreSucursal,
                estadoWidget: _badgeEstado(estado.operadores[i].estadoEtiqueta),
                onVerFicha: () async {
                  final id = estado.operadores[i].id;
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => FichaUsuarioScreen(
                        controlador: controlador,
                        operadorId: id,
                      ),
                    ),
                  );
                  if (context.mounted) onVolverDeFicha();
                },
              ),
            ],
            const Divider(height: 16),
            Text(
              '${estado.operadores.length} operadores · Estado actual de la '
              'sucursal. Los bloqueos temporales se consultan en la ficha de '
              'cada usuario.',
              style: const TextStyle(fontSize: 12, color: kTextoSecundario),
            ),
          ],
        ],
      ),
    );
  }
}

class _FilaOperador extends StatelessWidget {
  const _FilaOperador({
    required this.operador,
    required this.nombreSucursal,
    required this.estadoWidget,
    required this.onVerFicha,
  });

  final OperadorResumen operador;
  final String nombreSucursal;
  final Widget estadoWidget;
  final VoidCallback onVerFicha;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: Text(
            '${operador.nombreCompleto} · ${operador.numeroControl}',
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
            operador.rolEtiqueta,
            style: const TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
        ),
        Expanded(
          flex: 2,
          child: Text(
            operador.sucursalId == null ? '—' : nombreSucursal,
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
              side: const BorderSide(color: Color(0xFFBFDBFE)),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            child: const Text('Ver ficha', style: TextStyle(fontSize: 12)),
          ),
        ),
      ],
    );
  }
}
