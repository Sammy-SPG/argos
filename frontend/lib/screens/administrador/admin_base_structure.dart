import 'package:frontend/screens/administrador/avisos_escalamiento_admin_screen.dart';
import 'package:frontend/screens/administrador/datos_horarios_admin_screen.dart';
import 'package:frontend/screens/administrador/eventos_por_atender_admin_screen.dart';
import 'package:frontend/screens/administrador/historial_eventos_admin_screen.dart';
import 'package:frontend/screens/administrador/inicio_admin_screen.dart';
import 'package:frontend/screens/administrador/particiones_admin_screen.dart';
import 'package:frontend/screens/administrador/sucursales_admin_screen.dart';
import 'package:frontend/screens/administrador/usuarios_admin_screen.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

// Tipos de sidebar que usa el administrador según la pantalla activa.
enum AdminSidebarTipo { global, sucursal }

// Scaffold base de todas las pantallas del administrador.
class AdminBaseStructure extends StatefulWidget {
  const AdminBaseStructure({
    super.key,
    required this.controlador,
    required this.child,
    this.tipo = AdminSidebarTipo.global,
    this.itemActivoGlobal = 0,
    this.itemActivoSucursal,
    this.nombreSucursal = 'Sucursal Centro',
    this.sucursalId = 0,
    this.volverAlSeleccionarSeccionActiva = false,
  });

  final ControladorSesion controlador;
  final Widget child;
  final AdminSidebarTipo tipo;
  final int itemActivoGlobal;
  final int? itemActivoSucursal;
  final String nombreSucursal;
  // ID numérico de la sucursal que se está administrando.
  // Requerido para las pantallas de monitoreo (particiones, zonas, sensores).
  final int sucursalId;
  final bool volverAlSeleccionarSeccionActiva;

  @override
  State<AdminBaseStructure> createState() => _AdminBaseStructureState();
}

class _AdminBaseStructureState extends State<AdminBaseStructure> {
  Future<void> _cerrarSesion(BuildContext context) async {
    await widget.controlador.cerrarSesion();
    if (!context.mounted) return;
    Navigator.of(context).popUntil((ruta) => ruta.isFirst);
  }

  void _navegarGlobal(BuildContext context, int indice) {
    if (indice == widget.itemActivoGlobal) {
      if (widget.volverAlSeleccionarSeccionActiva) {
        volverAPantallaAnterior(context);
      }
      return;
    }
    switch (indice) {
      case 0:
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) => InicioAdminScreen(controlador: widget.controlador),
          ),
          (r) => r.isFirst,
        );
      case 1:
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) =>
                UsuariosAdminScreen(controlador: widget.controlador),
          ),
        );
      case 2:
        Navigator.of(context)
            .push(SucursalesAdminScreen.crearRuta(widget.controlador));
      case 3:
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) =>
                AvisosEscalamientoAdminScreen(controlador: widget.controlador),
          ),
        );
      case 4:
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) =>
                HistorialEventosAdminScreen(controlador: widget.controlador),
          ),
        );
    }
  }

  void _navegarSucursal(BuildContext context, int indice) {
    if (indice == (widget.itemActivoSucursal ?? 0)) return;
    switch (indice) {
      case 0:
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) => InicioAdminScreen(controlador: widget.controlador),
          ),
          (r) => r.isFirst,
        );
      case 1:
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => EventosPorAtenderAdminScreen(
              controlador: widget.controlador,
              nombreSucursal: widget.nombreSucursal,
              sucursalId: widget.sucursalId,
            ),
          ),
        );
      case 4:
        if (widget.sucursalId <= 0) {
          SucursalesAdminScreen.volverAlListado(context, widget.controlador);
          return;
        }
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => DatosHorariosAdminScreen(
              controlador: widget.controlador,
              nombreSucursal: widget.nombreSucursal,
              sucursalId: widget.sucursalId,
            ),
          ),
        );
      case 5:
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ParticionesAdminScreen(
              controlador: widget.controlador,
              nombreSucursal: widget.nombreSucursal,
              sucursalId: widget.sucursalId,
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textoSubNavbar = widget.tipo == AdminSidebarTipo.global
        ? 'Administrador · Todas las sucursales'
        : 'Administrador · ${widget.nombreSucursal}';

    final sidebar = widget.tipo == AdminSidebarTipo.global
        ? _SidebarGlobal(
            itemActivo: widget.itemActivoGlobal,
            onNavegar: (i) => _navegarGlobal(context, i),
          )
        : _SidebarSucursal(
            nombreSucursal: widget.nombreSucursal,
            itemActivo: widget.itemActivoSucursal ?? 0,
            onNavegar: (i) => _navegarSucursal(context, i),
          );

    return ArgosScaffoldResponsivo(
      nombreUsuario: 'Administrador',
      textoSubNavbar: textoSubNavbar,
      onCerrarSesion: () => _cerrarSesion(context),
      sidebar: sidebar,
      contenido: widget.child,
    );
  }
}

// Sidebar global: Inicio, Usuarios, Sucursales, Avisos y escalamiento,
// Historial de eventos.
class _SidebarGlobal extends StatelessWidget {
  const _SidebarGlobal({required this.itemActivo, this.onNavegar});

  final int itemActivo;
  final void Function(int)? onNavegar;

  static const _items = [
    (indice: 0, label: 'Inicio', icono: Icons.home_outlined),
    (indice: 1, label: 'Usuarios', icono: Icons.people_outline),
    (indice: 2, label: 'Sucursales', icono: Icons.business_outlined),
    (
      indice: 3,
      label: 'Avisos y escalamiento',
      icono: Icons.notifications_outlined,
    ),
    (indice: 4, label: 'Historial de eventos', icono: Icons.history_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      color: kSidebarColor,
      constraints: const BoxConstraints(minHeight: double.infinity),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 20, 16, 12),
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
          for (final item in _items)
            _FilaItem(
              label: item.label,
              icono: item.icono,
              activo: itemActivo == item.indice,
              onTap: onNavegar != null ? () => onNavegar!(item.indice) : null,
            ),
          const Spacer(),
          const _EstadoMonitoreo(),
        ],
      ),
    );
  }
}

// Sidebar de sucursal con navegación a Datos y horarios y Zonas y equipos.
class _SidebarSucursal extends StatelessWidget {
  const _SidebarSucursal({
    required this.nombreSucursal,
    required this.itemActivo,
    this.onNavegar,
  });

  final String nombreSucursal;
  final int itemActivo;
  final void Function(int)? onNavegar;

  static const _itemsFijos = [
    (indice: 0, label: 'Inicio', icono: Icons.home_outlined),
    (indice: 1, label: 'Eventos por atender', icono: Icons.track_changes),
    (indice: 4, label: 'Datos y horarios', icono: Icons.access_time_outlined),
    (indice: 5, label: 'Zonas y equipos', icono: Icons.location_on_outlined),
  ];

  @override
  Widget build(BuildContext context) {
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
              nombreSucursal.toUpperCase(),
              style: const TextStyle(
                color: Colors.white38,
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.2,
              ),
            ),
          ),
          for (final item in _itemsFijos)
            _FilaItem(
              label: item.label,
              icono: item.icono,
              activo: itemActivo == item.indice,
              onTap: onNavegar != null ? () => onNavegar!(item.indice) : null,
            ),
          // Ítems temporales del flujo de evento.
          if (itemActivo == 2 || itemActivo == 3) ...[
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
            if (itemActivo == 2)
              const _FilaItem(
                label: 'Atención del evento',
                icono: Icons.person_outline,
                activo: true,
              ),
            if (itemActivo == 3)
              const _FilaItem(
                label: 'Decisión y cierre',
                icono: Icons.task_alt_outlined,
                activo: true,
              ),
          ],
          const Spacer(),
          const _EstadoMonitoreo(),
        ],
      ),
    );
  }
}

class _FilaItem extends StatelessWidget {
  const _FilaItem({
    required this.label,
    required this.icono,
    required this.activo,
    this.onTap,
  });

  final String label;
  final IconData icono;
  final bool activo;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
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
              icono,
              color: activo ? Colors.white : Colors.white54,
              size: 16,
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                label,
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

class _EstadoMonitoreo extends StatelessWidget {
  const _EstadoMonitoreo();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [Icon(Icons.wifi, color: Colors.white38, size: 14)]),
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
    );
  }
}
