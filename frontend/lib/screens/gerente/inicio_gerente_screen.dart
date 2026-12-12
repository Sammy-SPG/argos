import 'package:frontend/screens/gerente/datos_horario_screen.dart';
import 'package:frontend/screens/gerente/eventos_por_atender_gerente_screen.dart';
import 'package:frontend/screens/gerente/gerente_base_structure.dart';
import 'package:frontend/screens/gerente/operadores_screen.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

//Metricas de sucursal y eventos sin encargado.
class InicioGerenteScreen extends StatelessWidget {
  const InicioGerenteScreen({super.key, required this.controlador});

  final ControladorSesion controlador;

  @override
  Widget build(BuildContext context) {
    return GerenteBaseStructure(
      controlador: controlador,
      itemActivo:  0,
      child: _AreaContenido(controlador: controlador),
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
      padding: const EdgeInsets.fromLTRB(32, 32, 32, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Título y subtítulo 
          const Text(
            'Operación de mi sucursal',
            style: TextStyle(
              fontSize:   28,
              fontWeight: FontWeight.bold,
              color:      Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Sucursal Centro · 31 de octubre de 2026',
            style: TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
          const SizedBox(height: 20),

          // Banner de alerta
          const _BannerAlertaRojo(
            titulo:  'Eventos sin encargado en tu sucursal',
            mensaje: 'Prioriza los eventos pendientes y revisa los '
                'confirmados que quedaron sin atención.',
          ),
          const SizedBox(height: 20),

          // Tarjetas de métricas 
          Row(
            children: const [
              Expanded(
                child: _TarjetaMetrica(
                  titulo:   'Pendientes sin encargado',
                  numero:   '02',
                  subtexto: 'Sucursal Centro',
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: _TarjetaMetrica(
                  titulo:   'Confirmados sin encargado',
                  numero:   '01',
                  subtexto: 'Requiere nueva atención',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Tarjetas de acción y evento destacado 
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _TarjetaAccionEvento(controlador: controlador),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _TarjetaEventoDestacado(controlador: controlador),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Tabla de eventos recientes 
          _TarjetaEventosRecientes(controlador: controlador),
          const SizedBox(height: 20),

          // Botones de acceso rápido 
          Row(
            children: [
              OutlinedButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => DatosHorarioScreen(controlador: controlador),
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF374151),
                  side:    const BorderSide(color: Color(0xFFD1D5DB)),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: const Text(
                  'Configurar sucursal',
                  style: TextStyle(fontSize: 13),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => OperadoresScreen(controlador: controlador),
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF374151),
                  side:    const BorderSide(color: Color(0xFFD1D5DB)),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: const Text(
                  'Administrar operadores',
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

//Alerta 
class _BannerAlertaRojo extends StatelessWidget {
  const _BannerAlertaRojo({required this.titulo, required this.mensaje});

  final String titulo;
  final String mensaje;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color:        const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(8),
        border:       Border.all(color: const Color(0xFFFCA5A5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(
              Icons.warning_amber_outlined,
              color: Color(0xFFDC2626),
              size:  18,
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
                    fontSize:   13,
                    fontWeight: FontWeight.w700,
                    color:      Color(0xFF991B1B),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  mensaje,
                  style: const TextStyle(
                    fontSize: 13,
                    color:    Color(0xFF991B1B),
                    height:   1.4,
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

//Metrica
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
        color:        Colors.white,
        borderRadius: BorderRadius.circular(10),
        border:       Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(
              fontSize:   13,
              fontWeight: FontWeight.w600,
              color:      Color(0xFF374151),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            numero,
            style: const TextStyle(
              fontSize:   40,
              fontWeight: FontWeight.bold,
              color:      Color(0xFF111827),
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

//Eventos sin encargado
class _TarjetaAccionEvento extends StatelessWidget {
  const _TarjetaAccionEvento({required this.controlador});

  final ControladorSesion controlador;

  @override
  Widget build(BuildContext context) {
    return Container(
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
            'Evento sin encargado',
            style: TextStyle(
              fontSize:   16,
              fontWeight: FontWeight.bold,
              color:      Color(0xFF111827),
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
                builder: (_) => EventosPorAtenderGerenteScreen(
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

//Evento descartado
class _TarjetaEventoDestacado extends StatelessWidget {
  const _TarjetaEventoDestacado({required this.controlador});

  final ControladorSesion controlador;

  @override
  Widget build(BuildContext context) {
    return Container(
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
            'Eventos por revisar',
            style: TextStyle(
              fontSize:   16,
              fontWeight: FontWeight.bold,
              color:      Color(0xFF111827),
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
                builder: (_) => EventosPorAtenderGerenteScreen(
                  controlador: controlador,
                ),
              ),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF374151),
              side:    const BorderSide(color: Color(0xFFD1D5DB)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            child: const Text(
              'Abrir evento',
              style: TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

//Eventos recientes
class _TarjetaEventosRecientes extends StatelessWidget {
  const _TarjetaEventosRecientes({required this.controlador});

  final ControladorSesion controlador;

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
          const Text(
            'Eventos recientes',
            style: TextStyle(
              fontSize:   16,
              fontWeight: FontWeight.bold,
              color:      Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 16),

          // Encabezados de la tabla 
          const Row(
            children: [
              Expanded(
                flex: 3,
                child: Text(
                  'Evento',
                  style: TextStyle(
                    fontSize:   12,
                    fontWeight: FontWeight.w700,
                    color:      kTextoSecundario,
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  'Sucursal / Zona',
                  style: TextStyle(
                    fontSize:   12,
                    fontWeight: FontWeight.w700,
                    color:      kTextoSecundario,
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  'Estado',
                  style: TextStyle(
                    fontSize:   12,
                    fontWeight: FontWeight.w700,
                    color:      kTextoSecundario,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'Acciones',
                  style: TextStyle(
                    fontSize:   12,
                    fontWeight: FontWeight.w700,
                    color:      kTextoSecundario,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 16),

          // Evento pendiente 
          _FilaEvento(
            evento:  '1042 · Intrusión',
            zona:    'Centro / Acceso',
            estadoWidget: const BadgeRojo(texto: 'Pendiente'),
            etiquetaBoton: 'Abrir evento',
            onAccion: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => EventosPorAtenderGerenteScreen(
                  controlador: controlador,
                ),
              ),
            ),
          ),
          const Divider(height: 16),

          // evento confirmado sin encargado 
          _FilaEvento(
            evento:  '1041 · Falla del sistema',
            zona:    'Centro / Almacén',
            estadoWidget: const BadgeAzul(texto: 'Confirmado · Sin encargado'),
            etiquetaBoton: 'Ver detalle',
            onAccion: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => EventosPorAtenderGerenteScreen(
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

// Fila de la tabla de eventos recientes.
class _FilaEvento extends StatelessWidget {
  const _FilaEvento({
    required this.evento,
    required this.zona,
    required this.estadoWidget,
    required this.etiquetaBoton,
    required this.onAccion,
  });

  final String       evento;
  final String       zona;
  final Widget       estadoWidget;
  final String       etiquetaBoton;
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
              fontSize:   13,
              fontWeight: FontWeight.w500,
              color:      Color(0xFF111827),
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
              side:    const BorderSide(color: Color(0xFFBFDBFE)),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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
