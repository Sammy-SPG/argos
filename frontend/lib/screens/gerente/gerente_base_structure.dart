import 'package:frontend/screens/gerente/contactos_screen.dart';
import 'package:frontend/screens/gerente/datos_horario_screen.dart';
import 'package:frontend/screens/gerente/historial_eventos_screen.dart';
import 'package:frontend/screens/gerente/inicio_gerente_screen.dart';
import 'package:frontend/screens/gerente/operadores_screen.dart';
import 'package:frontend/screens/gerente/particiones_screen.dart';
import 'package:frontend/services/gerente/sucursal_service.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

// Cada pantalla del gerente usa este scaffold como raíz.
class GerenteBaseStructure extends StatefulWidget {
  const GerenteBaseStructure({
    super.key,
    required this.controlador,
    required this.itemActivo,
    required this.child,
    this.onNavegar,
    this.volverAlSeleccionarSeccionActiva = false,
  });

  final ControladorSesion controlador;
  final int itemActivo;
  final void Function(int indice)? onNavegar;
  final bool volverAlSeleccionarSeccionActiva;
  final Widget child;

  @override
  State<GerenteBaseStructure> createState() => _GerenteBaseStructureState();
}

class _GerenteBaseStructureState extends State<GerenteBaseStructure> {
  // Nombre de la sucursal asignada, cargado con GET /sucursales/:id.
  String _nombreSucursal = 'Sucursal asignada';
  String? _errorSucursal;

  @override
  void initState() {
    super.initState();
    _cargarNombreSucursal();
  }

  Future<void> _cargarNombreSucursal() async {
    final sesion = widget.controlador.sesion;
    final token = widget.controlador.token;
    if (sesion?.sucursalId == null || token == null) return;

    try {
      final servicio = SucursalService(token: token);
      final sucursal = await servicio.obtener(sesion!.sucursalId!);
      if (!mounted) return;
      setState(() => _nombreSucursal = sucursal.nombre);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _errorSucursal = e.mensaje);
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorSucursal = 'No se pudo cargar la sucursal.');
    }
  }

  Future<void> _cerrarSesion(BuildContext context) async {
    await widget.controlador.cerrarSesion();
    if (!context.mounted) return;
    Navigator.of(context).popUntil((ruta) => ruta.isFirst);
  }

  void _navegarA(BuildContext context, int indice) {
    if (indice == widget.itemActivo) {
      if (widget.volverAlSeleccionarSeccionActiva) {
        volverAPantallaAnterior(context);
      }
      return;
    }

    switch (indice) {
      case 0:
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) =>
                InicioGerenteScreen(controlador: widget.controlador),
          ),
          (ruta) => ruta.isFirst,
        );
      case 1:
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => OperadoresScreen(controlador: widget.controlador),
          ),
        );
      case 2:
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => DatosHorarioScreen(controlador: widget.controlador),
          ),
        );
      case 3:
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ContactosScreen(controlador: widget.controlador),
          ),
        );
      case 4:
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ParticionesScreen(controlador: widget.controlador),
          ),
        );
      case 5:
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) =>
                HistorialEventosScreen(controlador: widget.controlador),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ArgosScaffoldResponsivo(
      nombreUsuario: 'Gerente',
      textoSubNavbar: _errorSucursal == null
          ? 'Gerente · $_nombreSucursal'
          : 'Gerente',
      onCerrarSesion: () => _cerrarSesion(context),
      sidebar: _SidebarGerente(
        nombreSucursal: _nombreSucursal.toUpperCase(),
        itemActivo: widget.itemActivo,
        onNavegar: (indice) => _navegarA(context, indice),
      ),
      contenido: widget.child,
    );
  }
}

// Sidebar del gerente.
class _SidebarGerente extends StatelessWidget {
  const _SidebarGerente({
    required this.nombreSucursal,
    required this.itemActivo,
    this.onNavegar,
  });

  final String nombreSucursal;
  final int itemActivo;
  final void Function(int indice)? onNavegar;

  // Ítems permanentes del menú del gerente.
  static const List<_ItemSidebar> _itemsPermanentes = [
    _ItemSidebar(indice: 0, label: 'Inicio', icono: Icons.home_outlined),
    _ItemSidebar(indice: 1, label: 'Usuarios', icono: Icons.people_outline),
    _ItemSidebar(
      indice: 2,
      label: 'Datos y horario',
      icono: Icons.access_time_outlined,
    ),
    _ItemSidebar(
      indice: 3,
      label: 'Contactos',
      icono: Icons.contact_phone_outlined,
    ),
    _ItemSidebar(
      indice: 4,
      label: 'Zonas y equipos',
      icono: Icons.location_on_outlined,
    ),
    _ItemSidebar(
      indice: 5,
      label: 'Historial y eventos',
      icono: Icons.history_outlined,
    ),
  ];

  // Ítems temporales del flujo de evento.
  static const _ItemSidebar _itemEventos = _ItemSidebar(
    indice: 6,
    label: 'Eventos por atender',
    icono: Icons.track_changes,
  );
  static const _ItemSidebar _itemDecision = _ItemSidebar(
    indice: 7,
    label: 'Decisión y cierre',
    icono: Icons.task_alt_outlined,
  );

  @override
  Widget build(BuildContext context) {
    final bool mostrarTemporalEvento = itemActivo == 6;
    final bool mostrarTemporalDecision = itemActivo == 7;

    return Container(
      width: 160,
      color: kSidebarColor,
      constraints: const BoxConstraints(minHeight: double.infinity),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
            child: Text(
              nombreSucursal,
              style: const TextStyle(
                color: Colors.white38,
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.2,
              ),
            ),
          ),

          for (final item in _itemsPermanentes)
            _FilaItem(
              item: item,
              activo: itemActivo == item.indice,
              onNavegar: onNavegar,
            ),

          if (mostrarTemporalEvento || mostrarTemporalDecision) ...[
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 6),
              child: Text(
                'OPERACIÓN ARGOS',
                style: TextStyle(
                  color: Colors.white38,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            if (mostrarTemporalEvento)
              const _FilaItem(item: _itemEventos, activo: true),
            if (mostrarTemporalDecision)
              const _FilaItem(item: _itemDecision, activo: true),
          ],

          const Spacer(),

          const Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [Icon(Icons.wifi, color: Colors.white38, size: 14)],
                ),
                SizedBox(height: 4),
                Text(
                  'Monitoreo conectado',
                  style: TextStyle(color: Colors.white54, fontSize: 11),
                ),
                SizedBox(height: 2),
                Text(
                  '31 oct 2026 · 18:42 h',
                  style: TextStyle(color: Colors.white38, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Datos de un ítem del sidebar.
class _ItemSidebar {
  const _ItemSidebar({
    required this.indice,
    required this.label,
    required this.icono,
  });

  final int indice;
  final String label;
  final IconData icono;
}

class _FilaItem extends StatelessWidget {
  const _FilaItem({required this.item, required this.activo, this.onNavegar});

  final _ItemSidebar item;
  final bool activo;
  final void Function(int indice)? onNavegar;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onNavegar != null ? () => onNavegar!(item.indice) : null,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: activo ? Colors.white.withAlpha(20) : Colors.transparent,
          border: activo
              ? const Border(left: BorderSide(color: kBotonColor, width: 3))
              : null,
        ),
        child: Row(
          children: [
            Icon(
              item.icono,
              color: activo ? Colors.white : Colors.white54,
              size: 16,
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                item.label,
                style: TextStyle(
                  color: activo ? Colors.white : Colors.white54,
                  fontSize: 13,
                  fontWeight: activo ? FontWeight.w500 : FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
