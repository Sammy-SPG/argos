import 'package:frontend/screens/administrador/admin_base_structure.dart';
import 'package:frontend/screens/administrador/eventos_por_atender_admin_screen.dart';
import 'package:frontend/screens/operador/consulta_eventos.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/eventos/panel_eventos_gestion.dart';
import 'package:material_ui/material_ui.dart';

// Monitoreo general de todas las sucursales.
class InicioAdminScreen extends StatelessWidget {
  const InicioAdminScreen({super.key, required this.controlador});

  final ControladorSesion controlador;

  @override
  Widget build(BuildContext context) => ConsultaEventos(
    sesion: controlador,
    builder: (context, consulta) => AdminBaseStructure(
      controlador: controlador,
      tipo: AdminSidebarTipo.global,
      itemActivoGlobal: 0,
      child: PanelEventosGestion(
        controlador: controlador,
        consulta: consulta,
        general: true,
        onVerEventos: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) =>
                EventosPorAtenderAdminScreen(controlador: controlador),
          ),
        ),
        accesos: {
          'Administrar sucursales': () {},
          'Administrar usuarios': () {},
        },
      ),
    ),
  );
}
