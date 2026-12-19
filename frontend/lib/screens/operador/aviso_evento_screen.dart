import 'package:frontend/screens/operador/eventos_por_atender_screen.dart';
import 'package:frontend/screens/operador/consulta_eventos.dart';
import 'package:frontend/services/operador/evento_service.dart';
import 'package:frontend/state/operador/controlador_evento.dart';
import 'package:frontend/screens/operador/operador_base_structure.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

class AvisoEventoScreen extends StatelessWidget {
  const AvisoEventoScreen({super.key, required this.controlador});

  final ControladorSesion controlador;

  @override
  Widget build(BuildContext context) => ConsultaEventos(
    sesion: controlador,
    builder: (context, consulta) => OperadorBaseStructure(
      controlador: controlador,
      seccion: SeccionOperador.aviso,
      nombreSucursal: consulta.listado?.sucursal,
      child: _Contenido(controlador: controlador, consulta: consulta),
    ),
  );
}

class _Contenido extends StatelessWidget {
  const _Contenido({required this.controlador, required this.consulta});

  final ControladorSesion controlador;
  final ControladorEvento consulta;

  @override
  Widget build(BuildContext context) {
    final eventos = consulta.listado?.eventos ?? [];
    final aviso = eventos.isEmpty
        ? null
        : eventos.firstWhere(
            (evento) => evento.estado == 'pendiente',
            orElse: () => eventos.first,
          );
    return SingleChildScrollView(
      padding: margenContenidoOperador(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Aviso de evento',
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Vista de monitoreo · Android y Windows',
            style: TextStyle(fontSize: 14, color: kTextoSecundario),
          ),
          const SizedBox(height: 24),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (consulta.error != null)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Text(consulta.error!),
                            TextButton(
                              onPressed: consulta.actualizar,
                              child: const Text('Reintentar'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (consulta.cargando)
                    const Center(child: CircularProgressIndicator())
                  else if (aviso != null)
                    _TarjetaEvento(controlador: controlador, evento: aviso)
                  else if (consulta.error == null)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Sin eventos en curso',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Esperando nuevas señales.',
                              style: TextStyle(color: kTextoSecundario),
                            ),
                            TextButton(
                              onPressed: () => Navigator.of(context).push(
                                EventosPorAtenderScreen.crearRuta(controlador),
                              ),
                              child: const Text('Ver eventos'),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

//Evento
class _TarjetaEvento extends StatelessWidget {
  const _TarjetaEvento({required this.controlador, required this.evento});

  final ControladorSesion controlador;
  final EventoResumen evento;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 2,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Encabezado
            Row(
              children: [
                const Icon(
                  Icons.notifications_outlined,
                  color: kTextoSecundario,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    evento.estado == 'pendiente'
                        ? 'ARGOS · Nueva Alerta'
                        : 'ARGOS · Evento en curso',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF374151),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Badge anomalía
            // Tipo dinámico del evento recibido
            BadgeRojo(texto: evento.anomaliaEtiqueta),
            const SizedBox(height: 14),

            // Sucursal
            // Nombre real del evento
            Text(
              evento.sucursal,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 6),

            // Zona
            Text(
              'Zona ${evento.numeroZona} · ${evento.zona}',
              style: TextStyle(fontSize: 13, color: kTextoSecundario),
            ),
            const SizedBox(height: 4),

            // Fecha
            Text(
              evento.fechaHora,
              style: TextStyle(fontSize: 13, color: kTextoSecundario),
            ),
            const SizedBox(height: 14),

            // Estado
            if (evento.estado == 'pendiente')
              BadgeRojo(
                texto: evento.estadoEncargado,
                icono: Icons.info_outline,
              )
            else
              BadgeAzul(texto: evento.estadoEncargado),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () =>
                    Navigator.of(context)
                        .push(EventosPorAtenderScreen.crearRuta(controlador)),
                icon: const Icon(Icons.open_in_new, size: 16),
                label: const Text(
                  'Abrir evento',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kBotonColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  elevation: 1,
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
