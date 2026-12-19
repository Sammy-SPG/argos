import 'package:frontend/screens/administrador/inicio_admin_screen.dart';
import 'package:frontend/screens/gerente/inicio_gerente_screen.dart';
import 'package:frontend/screens/home_screen.dart';
import 'package:frontend/screens/login_screen.dart';
import 'package:frontend/screens/operador/aviso_evento_screen.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const ArgosApp());
}

// Raíz de la aplicación.
class ArgosApp extends StatefulWidget {
  const ArgosApp({super.key});

  @override
  State<ArgosApp> createState() => _ArgosAppState();
}

class _ArgosAppState extends State<ArgosApp> {
  final _controlador = ControladorSesion();

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return InheritedControladorSesion(
      controlador: _controlador,
      child: const MaterialApp(
        title: 'Argos APEX',
        themeMode: ThemeMode.light,
        debugShowCheckedModeBanner: false,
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

  static ControladorSesion de(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<InheritedControladorSesion>()!
      .notifier!;
}

// Elige la pantalla según el estado y el rol de la sesión.
class _RaizNavegacion extends StatelessWidget {
  const _RaizNavegacion();

  @override
  Widget build(BuildContext context) {
    final controlador = InheritedControladorSesion.de(context);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      transitionBuilder: (child, animation) =>
          FadeTransition(opacity: animation, child: child),
      child: switch (controlador.estado) {
        EstadoSesion.verificando => const _PantallaCarga(
          key: ValueKey('carga'),
        ),
        EstadoSesion.sinSesion => LoginScreen(
          key: const ValueKey('login'),
          controlador: controlador,
        ),
        EstadoSesion.conSesion => _pantallaSegunRol(controlador),
      },
    );
  }

  // Devuelve la pantalla raíz según el rol de la sesión activa.
  Widget _pantallaSegunRol(ControladorSesion controlador) {
    switch (controlador.sesion?.rol) {
      case 'operador':
        return AvisoEventoScreen(
          key: const ValueKey('operador'),
          controlador: controlador,
        );
      case 'gerente':
        return InicioGerenteScreen(
          key: const ValueKey('gerente'),
          controlador: controlador,
        );
      case 'administrador':
        return InicioAdminScreen(
          key: const ValueKey('admin'),
          controlador: controlador,
        );
      // TODO: HomeScreen queda como fallback
      default:
        return HomeScreen(
          key: const ValueKey('home'),
          controlador: controlador,
        );
    }
  }
}

// Pantalla de carga mientras se verifica la sesión guardada.
class _PantallaCarga extends StatelessWidget {
  const _PantallaCarga({super.key});

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}
