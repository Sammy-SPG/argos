import 'package:frontend/screens/home_screen.dart';
import 'package:frontend/screens/login_screen.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const ArgosApp());
}

// Crea una sola instancia de [ControladorSesion] (el contexto de la sesión) y la hereda a toda la app 
// con [InheritedNotifier]; así el token queda en memoria mientras se navega y no se relee el almacenamiento seguro en cada petición.
class ArgosApp extends StatelessWidget {
  const ArgosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return InheritedControladorSesion(
      controlador: ControladorSesion(),
      child: const MaterialApp(
        title: 'Argos APEX',
        themeMode: ThemeMode.light,
        home: _RaizNavegacion(),
      ),
    );
  }
}

class InheritedControladorSesion extends InheritedNotifier<ControladorSesion> {
  const InheritedControladorSesion({
    super.key,
    required ControladorSesion controlador,
    required super.child,
  }) : super(notifier: controlador);

  static ControladorSesion de(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<InheritedControladorSesion>()!
          .notifier!;
}

// Elige la pantalla según el estado de la sesión.
class _RaizNavegacion extends StatelessWidget {
  const _RaizNavegacion();

  @override
  Widget build(BuildContext context) {
    final controlador = InheritedControladorSesion.de(context);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: switch (controlador.estado) {
        EstadoSesion.verificando => const _PantallaCarga(key: ValueKey('carga')),
        EstadoSesion.sinSesion => LoginScreen(
            key: const ValueKey('login'),
            controlador: controlador,
          ),
        EstadoSesion.conSesion => HomeScreen(
            key: const ValueKey('home'),
            controlador: controlador,
          ),
      },
    );
  }
}

class _PantallaCarga extends StatelessWidget {
  const _PantallaCarga({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
}
