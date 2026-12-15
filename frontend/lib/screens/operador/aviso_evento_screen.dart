import 'package:frontend/screens/operador/eventos_por_atender_screen.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

class AvisoEventoScreen extends StatelessWidget {
  const AvisoEventoScreen({super.key, required this.controlador});

  final ControladorSesion controlador;

  @override
  Widget build(BuildContext context) {
    final nombre        = controlador.sesion?.nombre        ?? '';
    final apellido      = controlador.sesion?.apellido      ?? '';
    final numeroControl = controlador.sesion?.numeroControl ?? '';

    return Scaffold(
      backgroundColor: kFondoColor,
      body: SafeArea(child: Column(
        children: [
          ArgosNavbar(
            nombreUsuario:  '$nombre $apellido Â· $numeroControl',
            onCerrarSesion: () async {
              await controlador.cerrarSesion();
              if (!context.mounted) return;
              Navigator.of(context).popUntil((ruta) => ruta.isFirst);
            },
          ),
          const ArgosSubNavbar(texto: 'Acceso y avisos compartidos'),
          Expanded(
            child: _Contenido(controlador: controlador),
          ),
          const ArgosFooter(),
        ],
      ),
    ),
    );
  }
}

//Contenido
class _Contenido extends StatelessWidget {
  const _Contenido({required this.controlador});

  final ControladorSesion controlador;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Aviso de evento',
            style: TextStyle(
              fontSize:   36,
              fontWeight: FontWeight.bold,
              color:      Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Vista de notificaciÃ³n Â· Android y Windows',
            style: TextStyle(fontSize: 14, color: kTextoSecundario),
          ),
          const SizedBox(height: 48),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: _TarjetaEvento(controlador: controlador),
            ),
          ),
        ],
      ),
    );
  }
}

//Evento
class _TarjetaEvento extends StatelessWidget {
  const _TarjetaEvento({required this.controlador});

  final ControladorSesion controlador;

  @override
  Widget build(BuildContext context) {
    return Card(
      color:       Colors.white,
      elevation:   2,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Encabezado
            const Row(
              children: [
                Icon(Icons.notifications_outlined,
                    color: kTextoSecundario, size: 18),
                SizedBox(width: 8),
                Text(
                  'ARGOS Â· Nueva Alerta',
                  style: TextStyle(
                    fontSize:   13,
                    color:      Color(0xFF374151),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Badge anomalÃ­a
            // Tipo dinÃ¡mico del evento recibido
            const BadgeRojo(texto: 'IntrusiÃ³n'),
            const SizedBox(height: 14),

            // Sucursal
            // Nombre real del evento
            const Text(
              'Sucursal Centro',
              style: TextStyle(
                fontSize:   22,
                fontWeight: FontWeight.bold,
                color:      Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 6),

            // Zona
            const Text(
              'Zona 03 Â· Acceso principal',
              style: TextStyle(fontSize: 13, color: kTextoSecundario),
            ),
            const SizedBox(height: 4),

            // Fecha
            const Text(
              '31 de octubre de 2026 Â· 10:15 h',
              style: TextStyle(fontSize: 13, color: kTextoSecundario),
            ),
            const SizedBox(height: 14),

            // Estado
            const BadgeRojo(
              texto: 'Pendiente de atenciÃ³n',
              icono: Icons.info_outline,
            ),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => EventosPorAtenderScreen(
                      controlador: controlador,
                    ),
                  ),
                ),
                icon:  const Icon(Icons.open_in_new, size: 16),
                label: const Text(
                  'Abrir evento',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kBotonColor,
                  foregroundColor: Colors.white,
                  padding:         const EdgeInsets.symmetric(vertical: 14),
                  elevation:       1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
