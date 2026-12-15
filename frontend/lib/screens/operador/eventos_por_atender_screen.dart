import 'package:frontend/screens/operador/atencion_evento_confirmado_screen.dart';
import 'package:frontend/screens/operador/atencion_evento_screen.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';


// Pantalla de lista de eventos para el operador.
class EventosPorAtenderScreen extends StatelessWidget {
  const EventosPorAtenderScreen({super.key, required this.controlador});

  final ControladorSesion controlador;

  @override
  Widget build(BuildContext context) {
    // Datos de sesiÃ³n para mostrar en el navbar y el Ã¡rea de contenido.
    final nombre         = controlador.sesion?.nombre         ?? 'Operador';
    final apellido       = controlador.sesion?.apellido       ?? '';
    final numeroControl  = controlador.sesion?.numeroControl  ?? '';
    final etiquetaNavbar = '$nombre $apellido Â· $numeroControl';

    return Scaffold(
      backgroundColor: kFondoColor,
      body: SafeArea(child: Column(
        children: [
          ArgosNavbar(
            nombreUsuario: etiquetaNavbar,
            onCerrarSesion: () async {
              await controlador.cerrarSesion();
              if (!context.mounted) return;
              Navigator.of(context).popUntil((ruta) => ruta.isFirst);
            },
          ),

          // TODO: reemplazar "Sucursal Centro" por el nombre real de la sucursal
          const ArgosSubNavbar(texto: 'Operador Â· Sucursal Centro'),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _Sidebar(),

                Expanded(
                  child: _AreaContenido(
                    controlador:    controlador,
                    nombreCompleto: '$nombre $apellido',
                    numeroControl:  numeroControl,
                  ),
                ),
              ],
            ),
          ),

          // 4. Footer
          const ArgosFooter(),
        ],
      ),
    ),
    );
  }
}

// Panel de navegaciÃ³n izquierdo oscuro.
class _Sidebar extends StatelessWidget {
  const _Sidebar();

  @override
  Widget build(BuildContext context) {
    return Container(
      width:   160,
      color:   kSidebarColor,
      // El sidebar ocupa toda la altura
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

          // Eventos por atender 
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              // Fondo ligeramente mÃ¡s claro para indicar elemento activo
              color:        Colors.white.withAlpha(20),
              border: const Border(
                left: BorderSide(color: kBotonColor, width: 3),
              ),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.track_changes,
                  color: Colors.white,
                  size:  16,
                ),
                SizedBox(width: 10),
                Flexible(
                  child: Text(
                    'Eventos por atender',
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

          //  Estado de monitoreo 
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.wifi, color: Colors.white38, size: 14),
                    SizedBox(width: 6),
                  ],
                ),
                SizedBox(height: 4),
                Text(
                  'Monitoreo conectado',
                  style: TextStyle(color: Colors.white54, fontSize: 11),
                ),
                SizedBox(height: 2),
                // Mostrar fecha/hora actual en tiempo real
                Text(
                  '31 oct 2026 Â· 18:42 h',
                  style: TextStyle(color: Colors.white38, fontSize: 11),
                ),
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
  const _AreaContenido({
    required this.controlador,
    required this.nombreCompleto,
    required this.numeroControl,
  });

  final ControladorSesion controlador;
  final String nombreCompleto;
  final String numeroControl;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 32, 32, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // TÃ­tulo de la secciÃ³n 
          const Text(
            'Eventos por atender',
            style: TextStyle(
              fontSize:   28,
              fontWeight: FontWeight.bold,
              color:      Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 4),

          // SubtÃ­tulo con datos del operador
          // Reemplazar "Sucursal Centro" por nombre real
          Text(
            'Sucursal Centro Â· $nombreCompleto Â· $numeroControl',
            style: const TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
          const SizedBox(height: 20),

          // Banner de estado de atenciÃ³n 
          // Mostrar solo cuando no hay evento en atenciÃ³n activa
          const _BannerInfo(
            texto: 'Sin atenciÃ³n activa. Puedes tomar un evento disponible.',
          ),
          const SizedBox(height: 20),

          // Evento pendiente 
          //Generar dinÃ¡micamente desde la lista del API
          _TarjetaEvento(
            controlador: controlador,
            id:        1042,
            anomalia:  'IntrusiÃ³n',
            estado:    'Pendiente Â· Sin encargado',
            ubicacion: 'Acceso principal Â· Zona 03',
            fechaHora: '31 de octubre de 2026 Â· 18:42 h',
          ),
          const SizedBox(height: 16),

          // Tarjeta de evento confirmado sin encargado 
          // Generar dinÃ¡micamente desde la lista del API
          _TarjetaConfirmado(
            controlador: controlador,
            titulo:      'Confirmado sin encargado',
            descripcion: 'Variante del evento 1042',
            detalle:
                'Conserva su confirmaciÃ³n al liberarse. Otra persona puede '
                'tomar la atenciÃ³n sin volver a confirmar el incidente.',
          ),
        ],
      ),
    );
  }
}

// Banner azul de informaciÃ³n sobre el estado de atenciÃ³n del operador.
class _BannerInfo extends StatelessWidget {
  const _BannerInfo({required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color:        const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(8),
        border:       Border.all(color: const Color(0xFFBFDBFE)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: Color(0xFF2563EB), size: 16),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              texto,
              style: const TextStyle(
                fontSize:   13,
                color:      Color(0xFF1D4ED8),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Evento pendiente
class _TarjetaEvento extends StatelessWidget {
  const _TarjetaEvento({
    required this.controlador,
    required this.id,
    required this.anomalia,
    required this.estado,
    required this.ubicacion,
    required this.fechaHora,
  });

  final ControladorSesion controlador;
  final int    id;
  final String anomalia;
  final String estado;
  final String ubicacion;
  final String fechaHora;

  @override
  Widget build(BuildContext context) {
    return Container(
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
          // AnomalÃ­a y estado 
          Row(
            children: [
              BadgeRojo(texto: anomalia),
              const SizedBox(width: 8),
              BadgeRojo(
                texto: estado,
                icono: Icons.info_outline,
              ),
            ],
          ),
          const SizedBox(height: 12),

          // TÃ­tulo del evento 
          Text(
            '$id Â· $anomalia',
            style: const TextStyle(
              fontSize:   20,
              fontWeight: FontWeight.bold,
              color:      Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 6),

          // UbicaciÃ³n 
          Text(
            ubicacion,
            style: const TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
          const SizedBox(height: 4),

          // Fecha y hora 
          Text(
            fechaHora,
            style: const TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
          const SizedBox(height: 16),

          //  BotÃ³n de acciÃ³n 
          ElevatedButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => AtencionEventoScreen(
                  controlador: controlador,
                ),
              ),
            ),
            icon:  const Icon(Icons.open_in_new, size: 15),
            label: const Text(
              'Abrir evento',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: kBotonColor,
              foregroundColor: Colors.white,
              padding:         const EdgeInsets.symmetric(
                horizontal: 20,
                vertical:   10,
              ),
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Evento confirmado sin encargado
// Recibir datos reales del API.
class _TarjetaConfirmado extends StatelessWidget {
  const _TarjetaConfirmado({
    required this.controlador,
    required this.titulo,
    required this.descripcion,
    required this.detalle,
  });

  final ControladorSesion controlador;
  final String titulo;
  final String descripcion;
  final String detalle;

  @override
  Widget build(BuildContext context) {
    return Container(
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
          //  TÃ­tulo 
          Text(
            titulo,
            style: const TextStyle(
              fontSize:   18,
              fontWeight: FontWeight.bold,
              color:      Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 10),

          // Badge de estado 
          const BadgeAzul(texto: 'Confirmado Â· Sin encargado'),
          const SizedBox(height: 10),

          // DescripciÃ³n 
          Text(
            descripcion,
            style: const TextStyle(
              fontSize:   14,
              color:      Color(0xFF374151),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),

          // Detalle explicativo 
          Text(
            detalle,
            style: const TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
          const SizedBox(height: 16),

          OutlinedButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => AtencionEventoConfirmadoScreen(
                  controlador: controlador,
                ),
              ),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF374151),
              side:            const BorderSide(color: Color(0xFFD1D5DB)),
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical:   8,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            child: const Text(
              'Ver caso',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
