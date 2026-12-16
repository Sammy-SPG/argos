import 'package:frontend/screens/administrador/admin_base_structure.dart';
import 'package:frontend/screens/administrador/ficha_usuario_admin_screen.dart';
import 'package:frontend/screens/administrador/registrar_usuario_admin_screen.dart';
import 'package:frontend/services/gerente/operador_service.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/state/gerente/controlador_operadores.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

// Lista de usuarios — alcance global del administrador.
class UsuariosAdminScreen extends StatefulWidget {
  const UsuariosAdminScreen({super.key, required this.controlador});

  final ControladorSesion controlador;

  @override
  State<UsuariosAdminScreen> createState() => _UsuariosAdminScreenState();
}

class _UsuariosAdminScreenState extends State<UsuariosAdminScreen> {
  final TextEditingController _busqueda = TextEditingController();
  String _estadoSeleccionado = 'Todos';

  static const List<String> _opcionesEstado = [
    'Todos',
    'Activo',
    'Inactivo',
    'Bloqueado',
  ];

  late final ControladorOperadores _controladorOp;

  @override
  void initState() {
    super.initState();
    _controladorOp = ControladorOperadores(
      token: widget.controlador.token ?? '',
      sucursalId: 0, // alcance global: 0 para no filtrar por sucursal
    );
    _controladorOp.cargar();
  }

  @override
  void dispose() {
    _busqueda.dispose();
    _controladorOp.dispose();
    super.dispose();
  }

  void _recargar() {
    _controladorOp.cargar(
      busqueda: _busqueda.text,
      estado: _estadoSeleccionado,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AdminBaseStructure(
      controlador: widget.controlador,
      tipo: AdminSidebarTipo.global,
      itemActivoGlobal: 1,
      child: ListenableBuilder(
        listenable: _controladorOp,
        builder: (context, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(32, 32, 32, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Usuarios',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Gerentes y operadores · Alcance global',
                  style: TextStyle(fontSize: 13, color: kTextoSecundario),
                ),
                const SizedBox(height: 20),

                // Búsqueda.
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
                        'Consultar usuarios',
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
                              controller: _busqueda,
                              onSubmitted: (_) => _recargar(),
                              style: const TextStyle(fontSize: 14),
                              decoration: InputDecoration(
                                hintText: 'Nombre o identificador',
                                hintStyle: const TextStyle(
                                  color: Color(0xFFADB5BD),
                                  fontSize: 14,
                                ),
                                suffixIcon: IconButton(
                                  icon: const Icon(
                                    Icons.arrow_forward,
                                    size: 18,
                                    color: kBotonColor,
                                  ),
                                  onPressed: _recargar,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 12,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(6),
                                  borderSide: const BorderSide(
                                    color: Color(0xFFCED4DA),
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(6),
                                  borderSide: const BorderSide(
                                    color: kBotonColor,
                                    width: 1.5,
                                  ),
                                ),
                                filled: true,
                                fillColor: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            flex: 2,
                            child: DropdownButtonFormField<String>(
                              initialValue: _estadoSeleccionado,
                              decoration: InputDecoration(
                                labelText: 'Estado',
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 12,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(6),
                                  borderSide: const BorderSide(
                                    color: Color(0xFFCED4DA),
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(6),
                                  borderSide: const BorderSide(
                                    color: kBotonColor,
                                    width: 1.5,
                                  ),
                                ),
                                filled: true,
                                fillColor: Colors.white,
                              ),
                              items: _opcionesEstado
                                  .map(
                                    (op) => DropdownMenuItem(
                                      value: op,
                                      child: Text(
                                        op,
                                        style: const TextStyle(fontSize: 14),
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) {
                                  setState(() => _estadoSeleccionado = v);
                                  _recargar();
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Tabla.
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

                      if (_controladorOp.cargando)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (_controladorOp.error != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _controladorOp.error!,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFFDC2626),
                                ),
                              ),
                              const SizedBox(height: 10),
                              OutlinedButton.icon(
                                onPressed: _recargar,
                                icon: const Icon(Icons.refresh, size: 16),
                                label: const Text(
                                  'Reintentar',
                                  style: TextStyle(fontSize: 13),
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: kBotonColor,
                                  side: const BorderSide(
                                    color: Color(0xFFBFDBFE),
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      else if (_controladorOp.operadores.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: Text(
                            'No se encontraron usuarios.',
                            style: TextStyle(
                              fontSize: 13,
                              color: kTextoSecundario,
                            ),
                          ),
                        )
                      else
                        for (
                          int i = 0;
                          i < _controladorOp.operadores.length;
                          i++
                        ) ...[
                          if (i > 0) const Divider(height: 16),
                          _FilaUsuario(
                            operador: _controladorOp.operadores[i],
                            onVerFicha: () async {
                              final id = _controladorOp.operadores[i].id;
                              await Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => FichaUsuarioAdminScreen(
                                    controlador: widget.controlador,
                                    operadorId: id,
                                  ),
                                ),
                              );
                              if (mounted &&
                                  widget.controlador.sesion?.rol ==
                                      'administrador') {
                                _recargar();
                              }
                            },
                          ),
                        ],
                      const Divider(height: 16),
                      const SizedBox(height: 4),

                      // Acciones globales.
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          OutlinedButton(
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => RegistrarGerenteAdminScreen(
                                  controlador: widget.controlador,
                                ),
                              ),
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
                            child: const Text(
                              'Registrar gerente',
                              style: TextStyle(fontSize: 13),
                            ),
                          ),
                          OutlinedButton(
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => RegistrarOperadorAdminScreen(
                                  controlador: widget.controlador,
                                ),
                              ),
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
                            child: const Text(
                              'Registrar operador',
                              style: TextStyle(fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '${_controladorOp.operadores.length} usuarios · '
                        'Las fichas permiten revisar el estado de cuenta '
                        'y gestionar bloqueos.',
                        style: const TextStyle(
                          fontSize: 12,
                          color: kTextoSecundario,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _FilaUsuario extends StatelessWidget {
  const _FilaUsuario({required this.operador, required this.onVerFicha});

  final OperadorResumen operador;
  final VoidCallback onVerFicha;

  Widget _badge(String estadoEtiqueta) {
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
            operador.sucursalId == null ? '—' : 'Sucursal',
            style: const TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
        ),
        Expanded(
          flex: 2,
          child: Align(
            alignment: Alignment.centerLeft,
            child: _badge(operador.estadoEtiqueta),
          ),
        ),
        SizedBox(
          width: 90,
          child: OutlinedButton.icon(
            onPressed: onVerFicha,
            icon: const Icon(Icons.open_in_new, size: 13),
            label: const Text('Ver ficha', style: TextStyle(fontSize: 12)),
            style: OutlinedButton.styleFrom(
              foregroundColor: kBotonColor,
              side: const BorderSide(color: Color(0xFFBFDBFE)),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
