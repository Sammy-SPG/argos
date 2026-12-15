import 'package:frontend/screens/administrador/admin_base_structure.dart';
import 'package:frontend/screens/administrador/eventos_por_atender_admin_screen.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

// Pantalla de inicio del administrador: monitoreo general de todas las sucursales.
class InicioAdminScreen extends StatelessWidget {
  const InicioAdminScreen({super.key, required this.controlador});

  final ControladorSesion controlador;

  @override
  Widget build(BuildContext context) {
    return AdminBaseStructure(
      controlador: controlador,
      tipo: AdminSidebarTipo.global,
      itemActivoGlobal: 0,
      child: _AreaContenido(controlador: controlador),
    );
  }
}

class _AreaContenido extends StatelessWidget {
  const _AreaContenido({required this.controlador});

  final ControladorSesion controlador;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 32, 32, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Título y subtítulo.
          const Text(
            'Monitoreo general',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Todas las sucursales · 31 de octubre de 2026',
            style: TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
          const SizedBox(height: 20),

          // Banner de alerta.
          const _BannerAlerta(
            titulo: '02 eventos pendientes · Requieren atención',
            mensaje:
                'Hay eventos sin encargado. Revisa la cola para coordinar '
                'la respuesta.',
          ),
          const SizedBox(height: 20),

          // Métricas.
          Row(
            children: const [
              Expanded(
                child: _TarjetaMetrica(
                  titulo: 'Eventos sin encargado',
                  numero: '02',
                  subtexto: 'Pendientes de atención',
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: _TarjetaMetrica(
                  titulo: 'Confirmados sin encargado',
                  numero: '01',
                  subtexto: 'Conservan su confirmación',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Tarjetas de acción y evento destacado.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _TarjetaEventoSinEncargado(controlador: controlador),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _TarjetaEventosPorRevisar(controlador: controlador),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Tabla de eventos recientes.
          _TarjetaEventosRecientes(controlador: controlador),
          const SizedBox(height: 20),

          // Accesos rápidos.
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF374151),
                  side: const BorderSide(color: Color(0xFFD1D5DB)),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: const Text(
                  'Administrar sucursales',
                  style: TextStyle(fontSize: 13),
                ),
              ),
              OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF374151),
                  side: const BorderSide(color: Color(0xFFD1D5DB)),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: const Text(
                  'Administrar usuarios',
                  style: TextStyle(fontSize: 13),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Banner de alerta rojo.
class _BannerAlerta extends StatelessWidget {
  const _BannerAlerta({required this.titulo, required this.mensaje});

  final String titulo;
  final String mensaje;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFCA5A5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(
              Icons.warning_amber_outlined,
              color: Color(0xFFDC2626),
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF991B1B),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  mensaje,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF991B1B),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Tarjeta de métrica numérica.
class _TarjetaMetrica extends StatelessWidget {
  const _TarjetaMetrica({
    required this.titulo,
    required this.numero,
    required this.subtexto,
  });

  final String titulo;
  final String numero;
  final String subtexto;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF374151),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            numero,
            style: const TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtexto,
            style: const TextStyle(fontSize: 12, color: kTextoSecundario),
          ),
        ],
      ),
    );
  }
}

// Tarjeta "Evento sin encargado" con botón de revisión.
class _TarjetaEventoSinEncargado extends StatelessWidget {
  const _TarjetaEventoSinEncargado({required this.controlador});

  final ControladorSesion controlador;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Evento sin encargado',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '02 pendientes · 01 confirmado sin encargado',
            style: TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => EventosPorAtenderAdminScreen(
                  controlador: controlador,
                ),
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: kBotonColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            child: const Text(
              'Evento por revisar',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

// Tarjeta "Eventos por revisar" con el evento destacado.
class _TarjetaEventosPorRevisar extends StatelessWidget {
  const _TarjetaEventosPorRevisar({required this.controlador});

  final ControladorSesion controlador;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Eventos por revisar',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 8),
          const BadgeRojo(texto: '1042 · Intrusión'),
          const SizedBox(height: 8),
          const Text(
            'Centro / Acceso principal',
            style: TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => EventosPorAtenderAdminScreen(
                  controlador: controlador,
                ),
              ),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF374151),
              side: const BorderSide(color: Color(0xFFD1D5DB)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            child: const Text('Abrir evento', style: TextStyle(fontSize: 13)),
          ),
        ],
      ),
    );
  }
}

// Tabla de eventos recientes.
class _TarjetaEventosRecientes extends StatelessWidget {
  const _TarjetaEventosRecientes({required this.controlador});

  final ControladorSesion controlador;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Eventos recientes',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 16),

          const Row(
            children: [
              Expanded(
                flex: 3,
                child: Text(
                  'Evento',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: kTextoSecundario,
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  'Sucursal / Zona',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: kTextoSecundario,
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  'Estado',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: kTextoSecundario,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'Acciones',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: kTextoSecundario,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 16),

          _FilaEvento(
            evento: '1042 · Intrusión',
            zona: 'Centro / Acceso',
            estadoWidget: const BadgeRojo(texto: 'Pendiente'),
            etiquetaBoton: 'Abrir evento',
            onAccion: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => EventosPorAtenderAdminScreen(
                  controlador: controlador,
                ),
              ),
            ),
          ),
          const Divider(height: 16),
          _FilaEvento(
            evento: '1041 · Falla del sistema',
            zona: 'Norte / Almacén',
            estadoWidget: const BadgeAzul(texto: 'Confirmado · Sin encargado'),
            etiquetaBoton: 'Ver detalle',
            onAccion: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => EventosPorAtenderAdminScreen(
                  controlador: controlador,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilaEvento extends StatelessWidget {
  const _FilaEvento({
    required this.evento,
    required this.zona,
    required this.estadoWidget,
    required this.etiquetaBoton,
    required this.onAccion,
  });

  final String evento;
  final String zona;
  final Widget estadoWidget;
  final String etiquetaBoton;
  final VoidCallback onAccion;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: Text(
            evento,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Color(0xFF111827),
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(
            zona,
            style: const TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
        ),
        Expanded(
          flex: 3,
          child: Align(alignment: Alignment.centerLeft, child: estadoWidget),
        ),
        SizedBox(
          width: 100,
          child: OutlinedButton(
            onPressed: onAccion,
            style: OutlinedButton.styleFrom(
              foregroundColor: kBotonColor,
              side: const BorderSide(color: Color(0xFFBFDBFE)),
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            child: Text(
              etiquetaBoton,
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ),
      ],
    );
  }
}
