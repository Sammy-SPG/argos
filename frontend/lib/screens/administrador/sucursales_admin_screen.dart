import 'package:frontend/screens/administrador/admin_base_structure.dart';
import 'package:frontend/screens/administrador/avisos_escalamiento_admin_screen.dart';
import 'package:frontend/screens/administrador/datos_horarios_admin_screen.dart';
import 'package:frontend/screens/administrador/registrar_sucursal_screen.dart';
import 'package:frontend/services/gerente/sucursal_service.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

// Listado y administración de sucursales — administrador global.
class SucursalesAdminScreen extends StatefulWidget {
  const SucursalesAdminScreen({super.key, required this.controlador});

  static const _ruta = '/administrador/sucursales';

  static Route<void> crearRuta(ControladorSesion controlador) =>
      MaterialPageRoute(
        settings: const RouteSettings(name: _ruta),
        builder: (_) => SucursalesAdminScreen(controlador: controlador),
      );

  static void volverAlListado(
    BuildContext context,
    ControladorSesion controlador,
  ) {
    final navegador = Navigator.of(context);
    var encontrado = false;
    navegador.popUntil((ruta) {
      encontrado = ruta.settings.name == _ruta;
      return encontrado || ruta.isFirst;
    });
    if (!encontrado) navegador.push(crearRuta(controlador));
  }

  final ControladorSesion controlador;

  @override
  State<SucursalesAdminScreen> createState() => _SucursalesAdminScreenState();
}

class _SucursalesAdminScreenState extends State<SucursalesAdminScreen> {
  final TextEditingController _busqueda = TextEditingController();
  String _estadoFiltro = 'Todas';
  late Future<List<DatosSucursal>> _sucursales;

  static const List<String> _opcionesEstado = ['Todas', 'Activa', 'Inactiva'];

  @override
  void initState() {
    super.initState();
    _sucursales = _listarSucursales();
  }

  Future<List<DatosSucursal>> _listarSucursales() {
    return SucursalService(token: widget.controlador.token ?? '').listar(
      nombre: _busqueda.text,
      estado: _estadoFiltro == 'Todas' ? null : _estadoFiltro.toLowerCase(),
    );
  }

  void _recargar() {
    final consulta = _listarSucursales();
    setState(() {
      _sucursales = consulta;
    });
  }

  Future<void> _abrirPantalla(Widget pantalla) async {
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => pantalla));
    if (mounted) _recargar();
  }

  @override
  void dispose() {
    _busqueda.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AdminBaseStructure(
      controlador: widget.controlador,
      tipo: AdminSidebarTipo.global,
      itemActivoGlobal: 2,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(32, 32, 32, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Encabezado.
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Sucursales',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF111827),
                  ),
                ),
                Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => AvisosEscalamientoAdminScreen(
                            controlador: widget.controlador,
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text(
                        'Escalamiento y avisos',
                        style: TextStyle(fontSize: 13),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: kBotonColor,
                        side: const BorderSide(color: Color(0xFFBFDBFE)),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton.icon(
                      onPressed: () => _abrirPantalla(
                        RegistrarSucursalScreen(
                          controlador: widget.controlador,
                        ),
                      ),
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text(
                        'Registrar sucursal',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kBotonColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        elevation: 1,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Administración global',
              style: TextStyle(fontSize: 13, color: kTextoSecundario),
            ),
            const SizedBox(height: 20),

            // Tarjeta de búsqueda.
            Container(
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
                    'Buscar sucursal',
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
                        child: _CampoTexto(
                          controller: _busqueda,
                          hint: 'Buscar por nombre',
                          label: 'Buscar por nombre',
                          onBuscar: _recargar,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 2,
                        child: _CampoDropdown(
                          label: 'Estado',
                          opciones: _opcionesEstado,
                          valorActual: _estadoFiltro,
                          onCambiado: (v) {
                            if (v == null) return;
                            _estadoFiltro = v;
                            _recargar();
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            FutureBuilder<List<DatosSucursal>>(
              future: _sucursales,
              builder: (context, resultado) {
                if (resultado.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (resultado.hasError) {
                  final error = resultado.error;
                  return Column(
                    children: [
                      Text(
                        error is ApiException
                            ? error.mensaje
                            : 'No se pudieron cargar las sucursales.',
                      ),
                      TextButton(
                        onPressed: _recargar,
                        child: const Text('Reintentar'),
                      ),
                    ],
                  );
                }
                final lista = resultado.data ?? [];
                if (lista.isEmpty) {
                  return const Text(
                    'No hay sucursales que coincidan con la búsqueda.',
                  );
                }
                return _tablaSucursales(lista);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _tablaSucursales(List<DatosSucursal> lista) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        children: [
          // Encabezados.
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    'Sucursal / ID',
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
                    'Ubicación',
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
                    'Dirección',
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
          ),
          const Divider(height: 1),

          // Filas.
          for (final (i, sucursal) in lista.indexed) ...[
            if (i > 0) const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          sucursal.nombre,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF111827),
                          ),
                        ),
                        Text(
                          '#${sucursal.id}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: kTextoSecundario,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      sucursal.ubicacion,
                      style: const TextStyle(
                        fontSize: 13,
                        color: kTextoSecundario,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Text(
                      sucursal.direccion,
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
                      child: sucursal.estado == 'activa'
                          ? const BadgeVerde(texto: 'Activa')
                          : const BadgeRojo(texto: 'Inactiva'),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: OutlinedButton.icon(
                      onPressed: () => _abrirPantalla(
                        DatosHorariosAdminScreen(
                          controlador: widget.controlador,
                          nombreSucursal: sucursal.nombre,
                          sucursalId: sucursal.id,
                        ),
                      ),
                      icon: const Icon(Icons.open_in_new, size: 13),
                      label: const Text(
                        'Editar',
                        style: TextStyle(fontSize: 12),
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
                    ),
                  ),
                ],
              ),
            ),
          ],

          const Padding(
            padding: EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Text(
              'Los datos, horarios y equipos se administran desde la '
              'ficha de cada sucursal.',
              style: TextStyle(fontSize: 12, color: kTextoSecundario),
            ),
          ),
        ],
      ),
    );
  }
}

class _CampoTexto extends StatelessWidget {
  const _CampoTexto({
    required this.controller,
    required this.hint,
    required this.label,
    required this.onBuscar,
  });

  final TextEditingController controller;
  final String hint;
  final String label;
  final VoidCallback onBuscar;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          onSubmitted: (_) => onBuscar(),
          style: const TextStyle(fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            suffixIcon: IconButton(
              onPressed: onBuscar,
              tooltip: 'Buscar sucursales',
              icon: const Icon(Icons.search),
            ),
            hintStyle: const TextStyle(color: Color(0xFFADB5BD), fontSize: 14),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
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
          ),
        ),
      ],
    );
  }
}

class _CampoDropdown extends StatelessWidget {
  const _CampoDropdown({
    required this.label,
    required this.opciones,
    required this.valorActual,
    required this.onCambiado,
  });

  final String label;
  final List<String> opciones;
  final String valorActual;
  final ValueChanged<String?> onCambiado;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: valorActual,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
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
          ),
          items: opciones
              .map(
                (op) => DropdownMenuItem(
                  value: op,
                  child: Text(op, style: const TextStyle(fontSize: 14)),
                ),
              )
              .toList(),
          onChanged: onCambiado,
        ),
      ],
    );
  }
}
