import 'package:frontend/screens/operador/atencion_evento_screen.dart';
import 'package:frontend/services/operador/evento_service.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/state/operador/controlador_evento.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:frontend/widgets/eventos/listado_eventos_gestion.dart';
import 'package:material_ui/material_ui.dart';

class PanelEventosGestion extends StatelessWidget {
  const PanelEventosGestion({
    super.key,
    required this.controlador,
    required this.consulta,
    required this.general,
    required this.onVerEventos,
    required this.accesos,
  });

  final ControladorSesion controlador;
  final ControladorEvento consulta;
  final bool general;
  final VoidCallback onVerEventos;
  final Map<String, VoidCallback> accesos;

  @override
  Widget build(BuildContext context) {
    final eventos = consulta.listado?.eventos ?? [];
    final sucursal =
        consulta.listado?.sucursal ??
        'Sucursal #${controlador.sesion?.sucursalId ?? '-'}';
    final pendientes = eventos
        .where(
          (evento) =>
              evento.estado == 'pendiente' && evento.encargadoId == null,
        )
        .length;
    final confirmados = eventos
        .where(
          (evento) =>
              evento.estado == 'confirmado' && evento.encargadoId == null,
        )
        .length;
    final destacado = eventos.isEmpty
        ? null
        : eventos.firstWhere(
            (evento) =>
                evento.estado == 'pendiente' && evento.encargadoId == null,
            orElse: () => eventos.firstWhere(
              (evento) => evento.encargadoId == null,
              orElse: () => eventos.first,
            ),
          );
    final datosDisponibles = consulta.listado != null;
    final mensajeSinDatos = consulta.cargando
        ? 'Consultando eventos.'
        : 'Datos de eventos no disponibles.';
    final numeroPendientes = datosDisponibles
        ? pendientes.toString().padLeft(2, '0')
        : '—';
    final numeroConfirmados = datosDisponibles
        ? confirmados.toString().padLeft(2, '0')
        : '—';

    return SingleChildScrollView(
      padding: esPantallaMovil(context)
          ? const EdgeInsets.fromLTRB(16, 20, 16, 24)
          : const EdgeInsets.fromLTRB(32, 32, 32, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            general ? 'Monitoreo general' : 'Operación de mi sucursal',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${general ? 'Todas las sucursales' : sucursal} · En curso',
            style: const TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
          const SizedBox(height: 20),
          AvisoConsultaEventos(consulta: consulta),
          if (datosDisponibles) ...[
            if (pendientes + confirmados > 0)
              _BannerAlerta(
                titulo: general
                    ? pendientes > 0
                          ? '$numeroPendientes eventos pendientes · Requieren atención'
                          : '$numeroConfirmados eventos confirmados sin encargado'
                    : 'Eventos sin encargado en tu sucursal',
                mensaje: general
                    ? 'Hay eventos sin encargado. Revisa la cola para coordinar la respuesta.'
                    : 'Prioriza los eventos pendientes y revisa los confirmados que quedaron sin atención.',
              )
            else
              const BannerInfoEventos(texto: 'Sin eventos sin encargado.'),
            const SizedBox(height: 20),
          ],
          _ParTarjetas(
            izquierda: _TarjetaMetrica(
              titulo: general
                  ? 'Eventos sin encargado'
                  : 'Pendientes sin encargado',
              numero: numeroPendientes,
              subtexto: general ? 'Pendientes de atención' : sucursal,
            ),
            derecha: _TarjetaMetrica(
              titulo: 'Confirmados sin encargado',
              numero: numeroConfirmados,
              subtexto: general
                  ? 'Conservan su confirmación'
                  : 'Requiere nueva atención',
            ),
          ),
          const SizedBox(height: 16),
          _ParTarjetas(
            izquierda: _TarjetaAccion(
              descripcion: datosDisponibles
                  ? '$numeroPendientes pendientes · $numeroConfirmados confirmados sin encargado'
                  : mensajeSinDatos,
              onVerEventos: onVerEventos,
            ),
            derecha: _TarjetaDestacada(
              controlador: controlador,
              evento: destacado,
              mensajeVacio: datosDisponibles
                  ? 'Sin eventos disponibles.'
                  : mensajeSinDatos,
            ),
          ),
          const SizedBox(height: 16),
          _TablaEventos(
            controlador: controlador,
            consulta: consulta,
            eventos: eventos,
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              for (final acceso in accesos.entries)
                OutlinedButton(
                  onPressed: acceso.value,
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
                  child: Text(acceso.key, style: const TextStyle(fontSize: 13)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ParTarjetas extends StatelessWidget {
  const _ParTarjetas({required this.izquierda, required this.derecha});

  final Widget izquierda;
  final Widget derecha;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxWidth < 440) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [izquierda, const SizedBox(height: 16), derecha],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: izquierda),
          const SizedBox(width: 16),
          Expanded(child: derecha),
        ],
      );
    },
  );
}

class _BannerAlerta extends StatelessWidget {
  const _BannerAlerta({required this.titulo, required this.mensaje});

  final String titulo;
  final String mensaje;

  @override
  Widget build(BuildContext context) => Container(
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

class _Tarjeta extends StatelessWidget {
  const _Tarjeta({required this.hijos});

  final List<Widget> hijos;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: const Color(0xFFE5E7EB)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: hijos,
    ),
  );
}

const _tituloTarjeta = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.bold,
  color: Color(0xFF111827),
);
const _textoSecundario = TextStyle(fontSize: 13, color: kTextoSecundario);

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
  Widget build(BuildContext context) => _Tarjeta(
    hijos: [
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
  );
}

class _TarjetaAccion extends StatelessWidget {
  const _TarjetaAccion({required this.descripcion, required this.onVerEventos});

  final String descripcion;
  final VoidCallback onVerEventos;

  @override
  Widget build(BuildContext context) => _Tarjeta(
    hijos: [
      const Text('Evento sin encargado', style: _tituloTarjeta),
      const SizedBox(height: 8),
      Text(descripcion, style: _textoSecundario),
      const SizedBox(height: 16),
      ElevatedButton(
        onPressed: onVerEventos,
        style: ElevatedButton.styleFrom(
          backgroundColor: kBotonColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          elevation: 1,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
        child: const Text(
          'Evento por revisar',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),
    ],
  );
}

class _TarjetaDestacada extends StatelessWidget {
  const _TarjetaDestacada({
    required this.controlador,
    required this.evento,
    required this.mensajeVacio,
  });

  final ControladorSesion controlador;
  final EventoResumen? evento;
  final String mensajeVacio;

  @override
  Widget build(BuildContext context) {
    final actual = evento;
    return _Tarjeta(
      hijos: [
        const Text('Eventos por revisar', style: _tituloTarjeta),
        const SizedBox(height: 8),
        if (actual != null) ...[
          BadgeRojo(texto: '${actual.id} · ${actual.anomaliaEtiqueta}'),
          const SizedBox(height: 8),
          Text('${actual.sucursal} / ${actual.zona}', style: _textoSecundario),
        ] else
          Text(mensajeVacio, style: _textoSecundario),
        const SizedBox(height: 16),
        OutlinedButton(
          onPressed: actual == null
              ? null
              : () => AtencionEventoScreen.abrir(context, controlador, actual),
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
    );
  }
}

class _TablaEventos extends StatelessWidget {
  const _TablaEventos({
    required this.controlador,
    required this.consulta,
    required this.eventos,
  });

  final ControladorSesion controlador;
  final ControladorEvento consulta;
  final List<EventoResumen> eventos;

  @override
  Widget build(BuildContext context) => _Tarjeta(
    hijos: [
      const Text('Eventos recientes', style: _tituloTarjeta),
      const SizedBox(height: 16),
      LayoutBuilder(
        builder: (context, constraints) {
          final tabla = Column(
            children: [
              const Row(
                children: [
                  Expanded(flex: 3, child: _Encabezado('Evento')),
                  Expanded(flex: 3, child: _Encabezado('Sucursal / Zona')),
                  Expanded(flex: 3, child: _Encabezado('Estado')),
                  SizedBox(width: 100, child: _Encabezado('Acciones')),
                ],
              ),
              const Divider(height: 16),
              for (var i = 0; i < eventos.length; i++) ...[
                _FilaEvento(controlador: controlador, evento: eventos[i]),
                if (i != eventos.length - 1) const Divider(height: 16),
              ],
            ],
          );
          if (constraints.maxWidth >= 480) return tabla;
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(width: 480, child: tabla),
          );
        },
      ),
      if (consulta.cargando)
        const Center(child: CircularProgressIndicator())
      else if (eventos.isEmpty && consulta.listado != null)
        const Text('Sin eventos en curso.', style: _textoSecundario),
    ],
  );
}

class _Encabezado extends StatelessWidget {
  const _Encabezado(this.texto);
  final String texto;

  @override
  Widget build(BuildContext context) => Text(
    texto,
    style: const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w700,
      color: kTextoSecundario,
    ),
  );
}

class _FilaEvento extends StatelessWidget {
  const _FilaEvento({required this.controlador, required this.evento});

  final ControladorSesion controlador;
  final EventoResumen evento;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        flex: 3,
        child: Text(
          '${evento.id} · ${evento.anomaliaEtiqueta}',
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
          '${evento.sucursal} / ${evento.zona}',
          style: _textoSecundario,
        ),
      ),
      Expanded(
        flex: 3,
        child: Align(
          alignment: Alignment.centerLeft,
          child: evento.estado == 'pendiente'
              ? BadgeRojo(texto: evento.estadoEncargado)
              : BadgeAzul(texto: evento.estadoEncargado),
        ),
      ),
      SizedBox(
        width: 100,
        child: OutlinedButton(
          onPressed: () =>
              AtencionEventoScreen.abrir(context, controlador, evento),
          style: OutlinedButton.styleFrom(
            foregroundColor: kBotonColor,
            side: const BorderSide(color: Color(0xFFBFDBFE)),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          child: Text(
            evento.estado == 'pendiente' ? 'Abrir evento' : 'Ver detalle',
            style: const TextStyle(fontSize: 12),
          ),
        ),
      ),
    ],
  );
}
