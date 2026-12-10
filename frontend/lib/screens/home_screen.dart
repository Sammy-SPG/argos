import 'package:frontend/state/controlador_sesion.dart';
import 'package:material_ui/material_ui.dart';

// Muestra los datos de la sesión activa; aquí irán los módulos del sistema
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.controlador});

  final ControladorSesion controlador;

  @override
  Widget build(BuildContext context) {
    final sesion = controlador.sesion;
    final esquema = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Argos APEX'),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: controlador.cerrarSesion,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card.filled(
            color: esquema.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: esquema.secondary,
                    foregroundColor: esquema.onSecondary,
                    child: Text(
                      _iniciales(sesion?.nombreCompleto ?? ''),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    sesion?.nombreCompleto ?? 'Sesión activa',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Text(
                    sesion?.numeroControl ?? '',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card.outlined(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Datos de la sesión',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  _fila('Rol', sesion?.rol ?? '-'),
                  _fila('Sucursal', '${sesion?.sucursalId ?? '-'}'),
                  _fila(
                    'Vence',
                    sesion?.vencimiento.toLocal().toString() ?? '-',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              'Bienvenido. Los módulos del sistema se agregarán aquí.',
            ),
          ),
        ],
      ),
    );
  }

  Widget _fila(String etiqueta, String valor) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(etiqueta),
            Text(valor, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      );

  String _iniciales(String nombreCompleto) {
    final partes = nombreCompleto.trim().split(RegExp(r'\s+'));
    if (partes.isEmpty) return '';
    return partes
        .take(2)
        .map((p) => p.isEmpty ? '' : p[0])
        .join()
        .toUpperCase();
  }
}
