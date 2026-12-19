import 'package:frontend/screens/administrador/admin_base_structure.dart';
import 'package:frontend/screens/operador/consulta_eventos.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/eventos/listado_eventos_gestion.dart';
import 'package:material_ui/material_ui.dart';

class EventosPorAtenderAdminScreen extends StatelessWidget {
  const EventosPorAtenderAdminScreen({
    super.key,
    required this.controlador,
    this.nombreSucursal = 'Todas las sucursales',
    this.sucursalId = 0,
  });

  final ControladorSesion controlador;
  final String nombreSucursal;
  final int sucursalId;

  @override
  Widget build(BuildContext context) => ConsultaEventos(
    sesion: controlador,
    builder: (context, consulta) {
      final esGlobal = sucursalId <= 0;
      final eventos = (consulta.listado?.eventos ?? [])
          .where((evento) => esGlobal || evento.sucursalId == sucursalId)
          .toList();
      final nombreAlcance = esGlobal ? 'Todas las sucursales' : nombreSucursal;
      return AdminBaseStructure(
        controlador: controlador,
        tipo: esGlobal ? AdminSidebarTipo.global : AdminSidebarTipo.sucursal,
        itemActivoGlobal: 0,
        volverAlSeleccionarSeccionActiva: esGlobal,
        itemActivoSucursal: esGlobal ? null : 1,
        nombreSucursal: nombreAlcance,
        sucursalId: sucursalId,
        child: ListadoEventosGestion(
          controlador: controlador,
          consulta: consulta,
          nombreAlcance: nombreAlcance,
          eventos: eventos,
          mostrarSucursal: esGlobal,
        ),
      );
    },
  );
}
