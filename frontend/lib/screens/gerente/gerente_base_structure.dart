import 'package:frontend/screens/gerente/datos_horario_screen.dart';
import 'package:frontend/screens/gerente/historial_eventos_screen.dart';
import 'package:frontend/screens/gerente/inicio_gerente_screen.dart';
import 'package:frontend/screens/gerente/operadores_screen.dart';
import 'package:frontend/screens/gerente/particiones_screen.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

// Cada pantalla del gerente usa este scaffold como raíz.
class GerenteBaseStructure extends StatelessWidget {
  const GerenteBaseStructure({
    super.key,
    required this.controlador,
    required this.itemActivo,
    required this.child,
    this.onNavegar,
  });

  // Sesión activa; se usa para cerrar sesión desde el navbar.
  final ControladorSesion controlador;
  final int itemActivo;

  /// Callback opcional para manejar la navegación entre secciones del sidebar.
  final void Function(int indice)? onNavegar;
  final Widget child;

  /// Cierra sesión y limpia la pila de navegación hasta la raíz (_RaizNavegacion).
  Future<void> _cerrarSesion(BuildContext context) async {
    await controlador.cerrarSesion();
    if (!context.mounted) return;
    Navigator.of(context).popUntil((ruta) => ruta.isFirst);
  }

  /// Navega a la sección del sidebar
  void _navegarA(BuildContext context, int indice) {
    if (indice == itemActivo) return;

    switch (indice) {
      case 0:
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) => InicioGerenteScreen(controlador: controlador),
          ),
          (ruta) => ruta.isFirst,
        );
      case 1:
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => OperadoresScreen(controlador: controlador),
          ),
        );
      case 2:
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => DatosHorarioScreen(controlador: controlador),
          ),
        );
      case 3:
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ParticionesScreen(controlador: controlador),
          ),
        );
      case 4:
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => HistorialEventosScreen(controlador: controlador),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kFondoColor,
      body: Column(
        children: [
          // El gerente se muestra sólo como "Gerente"
          ArgosNavbar(
            nombreUsuario:  'Gerente',
            onCerrarSesion: () => _cerrarSesion(context),
          ),

          // Sub-navbar con contexto de sección
          const ArgosSubNavbar(texto: 'Gerente · Sucursal Centro'),

          // Layout principal 
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SidebarGerente(
                  itemActivo: itemActivo,
                  onNavegar:  (indice) => _navegarA(context, indice),
                ),
                Expanded(child: child),
              ],
            ),
          ),

          const ArgosFooter(),
        ],
      ),
    );
  }
}

// Sidebar del gerente
class _SidebarGerente extends StatelessWidget {
  const _SidebarGerente({
    required this.itemActivo,
    this.onNavegar,
  });

  final int                        itemActivo;
  final void Function(int indice)? onNavegar;

  // Definición de los 5 ítems  
  static const List<_ItemSidebar> _itemsPermanentes = [
    _ItemSidebar(indice: 0, label: 'Inicio',              icono: Icons.home_outlined),
    _ItemSidebar(indice: 1, label: 'Usuarios',            icono: Icons.people_outline),
    _ItemSidebar(indice: 2, label: 'Datos y horario',     icono: Icons.access_time_outlined),
    _ItemSidebar(indice: 3, label: 'Zona y equipos',      icono: Icons.location_on_outlined),
    _ItemSidebar(indice: 4, label: 'Historial y eventos', icono: Icons.history_outlined),
  ];

  //  Ítems temporales del flujo de evento 
  static const _ItemSidebar _itemEventos = _ItemSidebar(
    indice: 5,
    label:  'Eventos por atender',
    icono:  Icons.track_changes,
  );
  static const _ItemSidebar _itemDecision = _ItemSidebar(
    indice: 6,
    label:  'Decisión y cierre',
    icono:  Icons.task_alt_outlined,
  );

  @override
  Widget build(BuildContext context) {
    // Determina si hay que mostrar un ítem temporal del flujo de evento.
    final bool mostrarTemporalEvento   = itemActivo == 5;
    final bool mostrarTemporalDecision = itemActivo == 6;

    return Container(
      width:       160,
      color:       kSidebarColor,
      constraints: const BoxConstraints(minHeight: double.infinity),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //  Etiqueta de sucursal 
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 20, 16, 12),
            child: Text(
              'SUCURSAL CENTRO',
              style: TextStyle(
                color:         Colors.white38,
                fontSize:      10,
                fontWeight:    FontWeight.w600,
                letterSpacing: 1.2,
              ),
            ),
          ),

          //  Ítems permanentes 
          for (final item in _itemsPermanentes)
            _FilaItem(
              item:      item,
              activo:    itemActivo == item.indice,
              onNavegar: onNavegar,
            ),

          // ─ Ítem temporal de flujo de evento
          if (mostrarTemporalEvento || mostrarTemporalDecision) ...[
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 6),
              child: Text(
                'OPERACIÓN ARGOS',
                style: TextStyle(
                  color:         Colors.white38,
                  fontSize:      10,
                  fontWeight:    FontWeight.w600,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            if (mostrarTemporalEvento)
              _FilaItem(
                item:   _itemEventos,
                activo: true,
              ),
            if (mostrarTemporalDecision)
              _FilaItem(
                item:   _itemDecision,
                activo: true,
              ),
          ],

          const Spacer(),

          //  Estado de monitoreo 
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.wifi, color: Colors.white38, size: 14),
                  ],
                ),
                SizedBox(height: 4),
                Text(
                  'Monitoreo conectado',
                  style: TextStyle(color: Colors.white54, fontSize: 11),
                ),
                SizedBox(height: 2),
                // Mostrar fecha/hora actual en tiempo real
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

  final int      indice;
  final String   label;
  final IconData icono;
}

class _FilaItem extends StatelessWidget {
  const _FilaItem({
    required this.item,
    required this.activo,
    this.onNavegar,
  });

  final _ItemSidebar               item;
  final bool                       activo;
  final void Function(int indice)? onNavegar;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onNavegar != null ? () => onNavegar!(item.indice) : null,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          // El ítem activo tiene fondo tenue y borde izquierdo azul.
          color: activo ? Colors.white.withAlpha(20) : Colors.transparent,
          border: activo
              ? const Border(
                  left: BorderSide(color: kBotonColor, width: 3),
                )
              : null,
        ),
        child: Row(
          children: [
            Icon(
              item.icono,
              color: activo ? Colors.white : Colors.white54,
              size:  16,
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                item.label,
                style: TextStyle(
                  color:      activo ? Colors.white : Colors.white54,
                  fontSize:   13,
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
