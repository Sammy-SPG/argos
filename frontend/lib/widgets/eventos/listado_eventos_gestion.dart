import 'package:frontend/screens/operador/atencion_evento_screen.dart';
import 'package:frontend/services/operador/evento_service.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/state/operador/controlador_evento.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

class BannerInfoEventos extends StatelessWidget {
  const BannerInfoEventos({super.key, required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(
      color: const Color(0xFFEFF6FF),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: const Color(0xFFBFDBFE)),
    ),
    child: Row(
      children: [
        const Icon(Icons.info_outline, color: Color(0xFF2563EB), size: 16),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            texto,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF1D4ED8),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    ),
  );
}

class AvisoConsultaEventos extends StatelessWidget {
  const AvisoConsultaEventos({super.key, required this.consulta});

  final ControladorEvento consulta;

  @override
  Widget build(BuildContext context) {
    final error = consulta.error;
    if (error == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BannerInfoEventos(texto: error),
        TextButton(
          onPressed: consulta.actualizar,
          child: const Text('Reintentar'),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

class ListadoEventosGestion extends StatelessWidget {
  const ListadoEventosGestion({
    super.key,
    required this.controlador,
    required this.consulta,
    required this.nombreAlcance,
    required this.eventos,
    this.mostrarSucursal = false,
  });

  final ControladorSesion controlador;
  final ControladorEvento consulta;
  final String nombreAlcance;
  final List<EventoResumen> eventos;
  final bool mostrarSucursal;

  @override
  Widget build(BuildContext context) {
    final sesion = controlador.sesion;
    final tieneAtencion = (consulta.listado?.eventos ?? []).any(
      (evento) =>
          evento.encargadoId != null && evento.encargadoId == sesion?.usuarioId,
    );
    return SingleChildScrollView(
      padding: esPantallaMovil(context)
          ? const EdgeInsets.fromLTRB(16, 20, 16, 24)
          : const EdgeInsets.fromLTRB(32, 32, 32, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Eventos por atender',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$nombreAlcance · ${sesion?.nombreCompleto ?? ''} · ${sesion?.numeroControl ?? ''}',
            style: const TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
          const SizedBox(height: 20),
          if (consulta.listado != null) ...[
            BannerInfoEventos(
              texto: tieneAtencion ? 'Tienes una atención activa.' : 'Sin atención activa. Puedes consultar los eventos disponibles.',
            ),
            const SizedBox(height: 20),
          ],
          AvisoConsultaEventos(consulta: consulta),
          if (consulta.cargando)
            const Center(child: CircularProgressIndicator())
          else if (eventos.isEmpty && consulta.error == null)
            const BannerInfoEventos(texto: 'Sin eventos en curso.')
          else
            for (final evento in eventos) ...[
              _TarjetaEvento(
                evento: evento,
                mostrarSucursal: mostrarSucursal,
                onAbrir: () =>
                    AtencionEventoScreen.abrir(context, controlador, evento),
              ),
              const SizedBox(height: 16),
            ],
        ],
      ),
    );
  }
}

class _TarjetaEvento extends StatelessWidget {
  const _TarjetaEvento({
    required this.evento,
    required this.mostrarSucursal,
    required this.onAbrir,
  });

  final EventoResumen evento;
  final bool mostrarSucursal;
  final VoidCallback onAbrir;

  @override
  Widget build(BuildContext context) {
    final confirmadoSinEncargado =
        evento.estado == 'confirmado' && evento.encargadoId == null;
    final ubicacion =
        '${mostrarSucursal ? '${evento.sucursal} · ' : ''}${evento.zona} · Zona ${evento.numeroZona}';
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
          if (confirmadoSinEncargado) ...[
            const Text(
              'Confirmado sin encargado',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 10),
            BadgeAzul(texto: evento.estadoEncargado),
            const SizedBox(height: 10),
          ] else ...[
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                BadgeRojo(texto: evento.anomaliaEtiqueta),
                if (evento.estado == 'pendiente')
                  BadgeRojo(
                    texto: evento.estadoEncargado,
                    icono: Icons.info_outline,
                  )
                else
                  BadgeAzul(texto: evento.estadoEncargado),
              ],
            ),
            const SizedBox(height: 12),
          ],
          Text(
            '${evento.id} · ${evento.anomaliaEtiqueta}',
            style: TextStyle(
              fontSize: confirmadoSinEncargado ? 14 : 20,
              fontWeight: confirmadoSinEncargado
                  ? FontWeight.w500
                  : FontWeight.bold,
              color: const Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            ubicacion,
            style: const TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
          const SizedBox(height: 4),
          Text(
            evento.fechaHora,
            style: const TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
          const SizedBox(height: 16),
          if (confirmadoSinEncargado)
            OutlinedButton(
              onPressed: onAbrir,
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF374151),
                side: const BorderSide(color: Color(0xFFD1D5DB)),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              child: const Text(
                'Ver caso',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              ),
            )
          else
            ElevatedButton.icon(
              onPressed: onAbrir,
              icon: const Icon(Icons.open_in_new, size: 15),
              label: const Text(
                'Abrir evento',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: kBotonColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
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
