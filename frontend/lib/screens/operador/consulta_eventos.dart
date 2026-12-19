import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/state/operador/controlador_evento.dart';
import 'package:material_ui/material_ui.dart';

class ConsultaEventos extends StatelessWidget {
  const ConsultaEventos({
    super.key,
    required this.sesion,
    required this.builder,
  });
  final ControladorSesion sesion;
  final Widget Function(BuildContext, ControladorEvento) builder;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: sesion,
    builder: (context, _) {
      final consulta = sesion.eventos;
      if (consulta == null) return const SizedBox.shrink();
      return ListenableBuilder(
        listenable: consulta,
        builder: (context, _) => builder(context, consulta),
      );
    },
  );
}
