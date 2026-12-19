import 'package:frontend/screens/operador/eventos_por_atender_screen.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

enum SeccionOperador { aviso, eventos, atencion, decision }

EdgeInsets margenContenidoOperador(BuildContext context) =>
    esPantallaMovil(context)
    ? const EdgeInsets.fromLTRB(16, 20, 16, 24)
    : const EdgeInsets.fromLTRB(32, 28, 32, 24);

class OperadorBaseStructure extends StatelessWidget {
  const OperadorBaseStructure({
    super.key,
    required this.controlador,
    required this.seccion,
    required this.child,
    this.nombreSucursal,
  });

  final ControladorSesion controlador;
  final SeccionOperador seccion;
  final Widget child;
  final String? nombreSucursal;

  @override
  Widget build(BuildContext context) {
    final sesion = controlador.sesion;
    final cuenta = sesion == null
        ? 'Operador'
        : '${sesion.nombreCompleto} · ${sesion.numeroControl}';

    return ArgosScaffoldResponsivo(
      nombreUsuario: cuenta,
      textoSubNavbar: sesion?.sucursalId == null
          ? 'Operador'
          : 'Operador · ${nombreSucursal ?? 'Sucursal #${sesion!.sucursalId}'}',
      onCerrarSesion: () async {
        await controlador.cerrarSesion();
        if (context.mounted) {
          Navigator.of(context).popUntil((ruta) => ruta.isFirst);
        }
      },
      sidebar: _MenuOperador(controlador: controlador, seccion: seccion),
      contenido: child,
    );
  }
}

class _MenuOperador extends StatelessWidget {
  const _MenuOperador({required this.controlador, required this.seccion});

  final ControladorSesion controlador;
  final SeccionOperador seccion;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      height: double.infinity,
      color: kSidebarColor,
      child: SingleChildScrollView(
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
            if (seccion == SeccionOperador.aviso)
              const _EntradaMenu(
                texto: 'Avisos',
                icono: Icons.notifications_outlined,
                activa: true,
              ),
            _EntradaMenu(
              texto: 'Eventos por atender',
              icono: Icons.track_changes,
              activa: seccion == SeccionOperador.eventos,
              onTap: () {
                Scaffold.maybeOf(context)?.closeDrawer();
                if (seccion != SeccionOperador.eventos) {
                  EventosPorAtenderScreen.volverAlListado(context, controlador);
                }
              },
            ),
            if (seccion == SeccionOperador.atencion)
              const _EntradaMenu(
                texto: 'Atención del evento',
                icono: Icons.person_outline,
                activa: true,
              ),
            if (seccion == SeccionOperador.decision)
              const _EntradaMenu(
                texto: 'Decisión y cierre',
                icono: Icons.task_alt_outlined,
                activa: true,
              ),
          ],
        ),
      ),
    );
  }
}

class _EntradaMenu extends StatelessWidget {
  const _EntradaMenu({
    required this.texto,
    required this.icono,
    required this.activa,
    this.onTap,
  });

  final String texto;
  final IconData icono;
  final bool activa;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: activa ? Colors.white.withAlpha(20) : Colors.transparent,
          border: activa
              ? const Border(left: BorderSide(color: kBotonColor, width: 3))
              : null,
        ),
        child: Row(
          children: [
            Icon(
              icono,
              color: activa ? Colors.white : Colors.white54,
              size: 16,
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                texto,
                style: TextStyle(
                  color: activa ? Colors.white : Colors.white54,
                  fontSize: 13,
                  fontWeight: activa ? FontWeight.w500 : FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
