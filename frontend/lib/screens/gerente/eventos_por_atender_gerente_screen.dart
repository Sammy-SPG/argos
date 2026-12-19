import 'package:frontend/screens/gerente/gerente_base_structure.dart';
import 'package:frontend/screens/operador/consulta_eventos.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/eventos/listado_eventos_gestion.dart';
import 'package:material_ui/material_ui.dart';

class EventosPorAtenderGerenteScreen extends StatelessWidget {
  const EventosPorAtenderGerenteScreen({super.key, required this.controlador});

  final ControladorSesion controlador;

  @override
  Widget build(BuildContext context) => ConsultaEventos(
    sesion: controlador,
    builder: (context, consulta) => GerenteBaseStructure(
      controlador: controlador,
      itemActivo: 6,
      child: ListadoEventosGestion(
        controlador: controlador,
        consulta: consulta,
        nombreAlcance:
            consulta.listado?.sucursal ??
            'Sucursal #${controlador.sesion?.sucursalId ?? '-'}',
        eventos: consulta.listado?.eventos ?? [],
      ),
    ),
  );
}
