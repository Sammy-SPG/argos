import 'package:frontend/screens/operador/atencion_evento_screen.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

class AtencionEventoConfirmadoScreen extends StatelessWidget {
  const AtencionEventoConfirmadoScreen({
    super.key,
    required this.controlador,
  });

  final ControladorSesion controlador;

  Future<void> _cerrarSesion(BuildContext context) async {
    await controlador.cerrarSesion();
    if (!context.mounted) return;
    Navigator.of(context).popUntil((ruta) => ruta.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final nombre        = controlador.sesion?.nombre        ?? 'Operador';
    final apellido      = controlador.sesion?.apellido      ?? '';
    final numeroControl = controlador.sesion?.numeroControl ?? '';
    final etiquetaNavbar = '$nombre $apellido Â· $numeroControl';

    return Scaffold(
      backgroundColor: kFondoColor,
      body: SafeArea(child: Column(
        children: [
          ArgosNavbar(
            nombreUsuario:  etiquetaNavbar,
            onCerrarSesion: () => _cerrarSesion(context),
          ),
          const ArgosSubNavbar(texto: 'Operador Â· Sucursal Centro'),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _Sidebar(),
                Expanded(
                  child: _AreaContenido(controlador: controlador),
                ),
              ],
            ),
          ),
          const ArgosFooter(),
        ],
      ),
    ),
    );
  }
}


class _Sidebar extends StatelessWidget {
  const _Sidebar();

  @override
  Widget build(BuildContext context) {
    return Container(
      width:       160,
      color:       kSidebarColor,
      constraints: const BoxConstraints(minHeight: double.infinity),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 20, 16, 12),
            child: Text(
              'SUCURSAL CENTRO',
              style: TextStyle(
                color:         Colors.white38,
                fontSize:      10,
                fontWeight:    FontWeight.w600,
                letterSpacing: 1.2,
              ),
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color:  Colors.white.withAlpha(20),
              border: const Border(
                left: BorderSide(color: kBotonColor, width: 3),
              ),
            ),
            child: const Row(
              children: [
                Icon(Icons.person_outline, color: Colors.white, size: 16),
                SizedBox(width: 10),
                Flexible(
                  child: Text(
                    'AtenciÃ³n del evento',
                    style: TextStyle(
                      color:      Colors.white,
                      fontSize:   13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [Icon(Icons.wifi, color: Colors.white38, size: 14)]),
                SizedBox(height: 4),
                Text('Monitoreo conectado',
                    style: TextStyle(color: Colors.white54, fontSize: 11)),
                SizedBox(height: 2),
                Text('31 oct 2026 Â· 18:44 h',
                    style: TextStyle(color: Colors.white38, fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

//Contenido
class _AreaContenido extends StatelessWidget {
  const _AreaContenido({required this.controlador});

  final ControladorSesion controlador;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Badge superior
          const BadgeAzul(texto: 'Variante Â· Confirmado Â· Sin encargado'),
          const SizedBox(height: 16),

          // TÃ­tulo
          const Text(
            'AtenciÃ³n del evento',
            style: TextStyle(
              fontSize:   28,
              fontWeight: FontWeight.bold,
              color:      Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 4),

          // SubtÃ­tulo
          const Text(
            'Sucursal Centro Â· Ana PÃ©rez Â· OP-001 Â· Estado complementario',
            style: TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
          const SizedBox(height: 20),

          // Banner azul informativo
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color:        const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(8),
              border:       Border.all(color: const Color(0xFFBFDBFE)),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: 1),
                  child: Icon(Icons.info_outline,
                      color: Color(0xFF2563EB), size: 16),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'AtenciÃ³n liberada. La confirmaciÃ³n se conserva.\n'
                    'El incidente 1042 continÃºa confirmado y estÃ¡ disponible '
                    'para que otra persona tome la atenciÃ³n.',
                    style: TextStyle(
                      fontSize: 13,
                      color:    Color(0xFF1D4ED8),
                      height:   1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Badge de estado
          const BadgeAzul(texto: 'Confirmado Â· Sin encargado'),
          const SizedBox(height: 16),

          // Tarjeta blanca del evento
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color:        Colors.white,
              borderRadius: BorderRadius.circular(10),
              border:       Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Evento 1042 Â· IntrusiÃ³n',
                  style: TextStyle(
                    fontSize:   20,
                    fontWeight: FontWeight.bold,
                    color:      Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Centro Â· Zona 03 / Acceso principal',
                  style: TextStyle(fontSize: 13, color: kTextoSecundario),
                ),
                const SizedBox(height: 4),
                const Text(
                  '18:44 h Â· Incidente confirmado por Ana PÃ©rez',
                  style: TextStyle(fontSize: 13, color: kTextoSecundario),
                ),
                const SizedBox(height: 4),
                const Text(
                  '18:46 h Â· AtenciÃ³n liberada. Sin encargado.',
                  style: TextStyle(fontSize: 13, color: kTextoSecundario),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    ElevatedButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              AtencionEventoScreen(controlador: controlador),
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kBotonColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 10),
                        elevation: 1,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: const Text(
                        'Tomar atenciÃ³n',
                        style: TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF374151),
                        side: const BorderSide(color: Color(0xFFD1D5DB)),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: const Text(
                        'Volver a eventos',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
