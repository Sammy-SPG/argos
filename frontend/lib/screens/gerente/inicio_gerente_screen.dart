import 'package:frontend/screens/gerente/datos_horario_screen.dart';
import 'package:frontend/screens/gerente/eventos_por_atender_gerente_screen.dart';
import 'package:frontend/screens/gerente/gerente_base_structure.dart';
import 'package:frontend/screens/gerente/operadores_screen.dart';
import 'package:frontend/screens/operador/consulta_eventos.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/eventos/panel_eventos_gestion.dart';
import 'package:material_ui/material_ui.dart';

// Métricas y eventos de la sucursal asignada.
class InicioGerenteScreen extends StatelessWidget {
  const InicioGerenteScreen({super.key, required this.controlador});

  final ControladorSesion controlador;

  @override
  Widget build(BuildContext context) => ConsultaEventos(
    sesion: controlador,
    builder: (context, consulta) => GerenteBaseStructure(
      controlador: controlador,
      itemActivo: 0,
      child: PanelEventosGestion(
        controlador: controlador,
        consulta: consulta,
        general: false,
        onVerEventos: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) =>
                EventosPorAtenderGerenteScreen(controlador: controlador),
          ),
        ),
        accesos: {
          'Configurar sucursal': () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => DatosHorarioScreen(controlador: controlador),
            ),
          ),
          'Administrar operadores': () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => OperadoresScreen(controlador: controlador),
            ),
          ),
        },
      ),
    ),
  );
}
