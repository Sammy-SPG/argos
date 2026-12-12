import 'package:frontend/screens/gerente/gerente_base_structure.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

class HistorialEventosScreen extends StatefulWidget {
  const HistorialEventosScreen({super.key, required this.controlador});

  final ControladorSesion controlador;

  @override
  State<HistorialEventosScreen> createState() => _HistorialEventosScreenState();
}

class _HistorialEventosScreenState extends State<HistorialEventosScreen> {
  //  Filtros 
  String _sucursalSeleccionada   = 'Todas';
  String _estadoSeleccionado     = 'Todos';
  String _tipoSeleccionado       = 'Todos';
  final TextEditingController _desde  = TextEditingController();
  final TextEditingController _hasta  = TextEditingController();
  final TextEditingController _buscar = TextEditingController();

  //  Tabs 
  int _tabActivo = 0;

  //  Scroll 
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _keyActividad = GlobalKey();

  static const List<String> _opcionesSucursal = ['Todas', 'Sucursal Centro'];
  static const List<String> _opcionesEstado   = [
    'Todos', 'Pendiente', 'En atención', 'Confirmado', 'Resuelto', 'Descartado',
  ];
  static const List<String> _opcionesTipo     = [
    'Todos', 'Alerta', 'Incidente', 'Emergencia',
  ];

  @override
  void dispose() {
    _desde.dispose();
    _hasta.dispose();
    _buscar.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GerenteBaseStructure(
      controlador: widget.controlador,
      itemActivo:  4,
      child: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(32, 32, 32, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Título, subtítulo y botón PDF 
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Historial de eventos',
                        style: TextStyle(
                          fontSize:   28,
                          fontWeight: FontWeight.bold,
                          color:      Color(0xFF111827),
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Consulta de eventos y actividad · Todas las sucursales',
                        style: TextStyle(fontSize: 13, color: kTextoSecundario),
                      ),
                    ],
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () async {
                    await ArgosDialogo.mostrar(
                      context,
                      titulo:  'Descarga de historial',
                      mensaje: 'La descarga de PDF estará disponible cuando el '
                          'módulo de historial esté conectado al API.\n\n'
                          'El PDF incluirá: datos de sucursal, operadores, '
                          'eventos, estados y actividad de auditoría.',
                      tipo:    TipoDialogoArgos.info,
                    );
                  },
                  icon: const Icon(Icons.picture_as_pdf, size: 16),
                  label: const Text(
                    'Descargar historial (PDF)',
                    style: TextStyle(fontSize: 13),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF374151),
                    side:    const BorderSide(color: Color(0xFFD1D5DB)),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Tarjeta de filtros 
            _TarjetaFiltros(
              sucursalSeleccionada: _sucursalSeleccionada,
              estadoSeleccionado:   _estadoSeleccionado,
              tipoSeleccionado:     _tipoSeleccionado,
              desde:                _desde,
              hasta:                _hasta,
              buscar:               _buscar,
              opcionesSucursal:     _opcionesSucursal,
              opcionesEstado:       _opcionesEstado,
              opcionesTipo:         _opcionesTipo,
              onSucursalCambiada:   (v) {
                if (v != null) setState(() => _sucursalSeleccionada = v);
              },
              onEstadoCambiado:     (v) {
                if (v != null) setState(() => _estadoSeleccionado = v);
              },
              onTipoCambiado:       (v) {
                if (v != null) setState(() => _tipoSeleccionado = v);
              },
            ),
            const SizedBox(height: 20),

            // Barra de tabs 
            _BarraTabs(
              tabActivo: _tabActivo,
              onTabCambiado: (indice) {
                setState(() => _tabActivo = indice);
                if (indice == 1) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    final ctx = _keyActividad.currentContext;
                    if (ctx != null) {
                      Scrollable.ensureVisible(
                        ctx,
                        duration: const Duration(milliseconds: 400),
                      );
                    }
                  });
                }
              },
            ),
            const SizedBox(height: 20),

            // Tarjeta de Eventos
            const _TarjetaEventos(),
            const SizedBox(height: 20),

            //  Tarjeta de Actividad
            _TarjetaActividad(key: _keyActividad),
          ],
        ),
      ),
    );
  }
}

//Filtros
class _TarjetaFiltros extends StatelessWidget {
  const _TarjetaFiltros({
    required this.sucursalSeleccionada,
    required this.estadoSeleccionado,
    required this.tipoSeleccionado,
    required this.desde,
    required this.hasta,
    required this.buscar,
    required this.opcionesSucursal,
    required this.opcionesEstado,
    required this.opcionesTipo,
    required this.onSucursalCambiada,
    required this.onEstadoCambiado,
    required this.onTipoCambiado,
  });

  final String                sucursalSeleccionada;
  final String                estadoSeleccionado;
  final String                tipoSeleccionado;
  final TextEditingController desde;
  final TextEditingController hasta;
  final TextEditingController buscar;
  final List<String>          opcionesSucursal;
  final List<String>          opcionesEstado;
  final List<String>          opcionesTipo;
  final ValueChanged<String?> onSucursalCambiada;
  final ValueChanged<String?> onEstadoCambiado;
  final ValueChanged<String?> onTipoCambiado;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color:        Colors.white,
        borderRadius: BorderRadius.circular(10),
        border:       Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Filtros de consulta',
            style: TextStyle(
              fontSize:   16,
              fontWeight: FontWeight.bold,
              color:      Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 20),

          //Sucursal/ Estado
          Row(
            children: [
              Expanded(
                child: _CampoDropdown(
                  label:       'Sucursal',
                  requerido:   true,
                  opciones:    opcionesSucursal,
                  valorActual: sucursalSeleccionada,
                  onCambiado:  onSucursalCambiada,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _CampoDropdown(
                  label:       'Estado',
                  requerido:   true,
                  opciones:    opcionesEstado,
                  valorActual: estadoSeleccionado,
                  onCambiado:  onEstadoCambiado,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Desde | Hasta
          Row(
            children: [
              Expanded(
                child: _CampoTexto(
                  label:      'Desde',
                  requerido:  true,
                  controller: desde,
                  hint:       '01/10/2026',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _CampoTexto(
                  label:      'Hasta',
                  requerido:  true,
                  controller: hasta,
                  hint:       '31/10/2026',
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          //Tipo de evento | Buscar evento
          Row(
            children: [
              Expanded(
                child: _CampoDropdown(
                  label:       'Tipo de evento',
                  requerido:   true,
                  opciones:    opcionesTipo,
                  valorActual: tipoSeleccionado,
                  onCambiado:  onTipoCambiado,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _CampoTexto(
                  label:      'Buscar evento',
                  requerido:  true,
                  controller: buscar,
                  hint:       'Identificador o anomalía',
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Botones
          Wrap(
            spacing:    10,
            runSpacing: 10,
            children: [
              ElevatedButton(
                onPressed: () {
                  final desdeVacio = desde.text.trim().isEmpty;
                  final hastaVacio = hasta.text.trim().isEmpty;

                  if (desdeVacio || hastaVacio) {
                    ArgosDialogo.mostrar(
                      context,
                      titulo:  'Campos requeridos',
                      mensaje: 'Los campos "Desde" y "Hasta" son obligatorios para filtrar.\n\nCompleta las fechas antes de aplicar el filtro.',
                      tipo:    TipoDialogoArgos.error,
                    );
                    return;
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: kBotonColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 12,
                  ),
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: const Text(
                  'Filtrar',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
              OutlinedButton(
                onPressed: () {
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF374151),
                  side:    const BorderSide(color: Color(0xFFD1D5DB)),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: const Text(
                  'Limpiar filtros',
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

//Barra de tabs
class _BarraTabs extends StatelessWidget {
  const _BarraTabs({
    required this.tabActivo,
    required this.onTabCambiado,
  });

  final int                  tabActivo;
  final ValueChanged<int>    onTabCambiado;

  static const List<String> _etiquetas = ['Eventos', 'Actividad'];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (int i = 0; i < _etiquetas.length; i++)
          GestureDetector(
            onTap: () => onTabCambiado(i),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: tabActivo == i ? Colors.white : Colors.transparent,
                border: tabActivo == i
                    ? const Border(
                        bottom: BorderSide(color: kBotonColor, width: 2),
                      )
                    : null,
                borderRadius: tabActivo == i
                    ? const BorderRadius.vertical(top: Radius.circular(6))
                    : null,
              ),
              child: Text(
                _etiquetas[i],
                style: TextStyle(
                  fontSize:   14,
                  fontWeight: FontWeight.w600,
                  color: tabActivo == i
                      ? kBotonColor
                      : kTextoSecundario,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

//Eventos
class _TarjetaEventos extends StatelessWidget {
  const _TarjetaEventos();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color:        Colors.white,
        borderRadius: BorderRadius.circular(10),
        border:       Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Eventos',
            style: TextStyle(
              fontSize:   16,
              fontWeight: FontWeight.bold,
              color:      Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 16),

          // Encabezados de la tabla
          const _FilaEncabezadoEventos(),
          const Divider(height: 1, color: Color(0xFFE5E7EB)),
          const SizedBox(height: 4),

          // Pendiente
          _FilaEvento(
            evento:    '1042 · 31 octubre 2026, 18:42 h',
            sucursal:  'Centro · Intrusión',
            badge:     const BadgeRojo(texto: 'Pendiente'),
            onDetalle: () {
            },
          ),
          const Divider(height: 1, color: Color(0xFFF3F4F6)),

          // Fila 2: Resuelto
          _FilaEvento(
            evento:    '1041 · 31 octubre 2026, 10:45 h',
            sucursal:  'Centro · Falla del sistema',
            badge:     const BadgeVerde(texto: 'Resuelto'),
            onDetalle: () {
            },
          ),
          const Divider(height: 1, color: Color(0xFFE5E7EB)),
          const SizedBox(height: 16),

          // Paginación
          const _FilaPaginacion(),
        ],
      ),
    );
  }
}

class _FilaEncabezadoEventos extends StatelessWidget {
  const _FilaEncabezadoEventos();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              'Evento / Fecha y hora',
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
              'Sucursal · Anomalía',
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
    );
  }
}

class _FilaEvento extends StatelessWidget {
  const _FilaEvento({
    required this.evento,
    required this.sucursal,
    required this.badge,
    required this.onDetalle,
  });

  final String     evento;
  final String     sucursal;
  final Widget     badge;
  final VoidCallback onDetalle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              evento,
              style: const TextStyle(
                fontSize: 13,
                color:    Color(0xFF111827),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              sucursal,
              style: const TextStyle(
                fontSize: 13,
                color:    Color(0xFF374151),
              ),
            ),
          ),
          Expanded(flex: 2, child: Align(alignment: Alignment.centerLeft, child: badge)),
          SizedBox(
            width: 100,
            child: OutlinedButton(
              onPressed: onDetalle,
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF374151),
                side:    const BorderSide(color: Color(0xFFD1D5DB)),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              child: const Text(
                '↗ Detalle',
                style: TextStyle(fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilaPaginacion extends StatelessWidget {
  const _FilaPaginacion();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        OutlinedButton(
          onPressed: null, // disabled
          style: OutlinedButton.styleFrom(
            side:    const BorderSide(color: Color(0xFFE5E7EB)),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          child: const Text(
            'Anterior',
            style: TextStyle(fontSize: 12),
          ),
        ),
        const SizedBox(width: 16),
        const Text(
          'Página 1 de 1 · 2 eventos',
          style: TextStyle(fontSize: 13, color: kTextoSecundario),
        ),
        const SizedBox(width: 16),
        OutlinedButton(
          onPressed: null,
          style: OutlinedButton.styleFrom(
            side:    const BorderSide(color: Color(0xFFE5E7EB)),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          child: const Text(
            'Siguiente',
            style: TextStyle(fontSize: 12),
          ),
        ),
      ],
    );
  }
}

//Actividad o auditoria
class _TarjetaActividad extends StatelessWidget {
  const _TarjetaActividad({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color:        Colors.white,
        borderRadius: BorderRadius.circular(10),
        border:       Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Actividad · Auditoría',
            style: TextStyle(
              fontSize:   16,
              fontWeight: FontWeight.bold,
              color:      Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Registro de acciones sobre los eventos. Fechas de auditoría en 2026.',
            style: TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
          const SizedBox(height: 16),

          // Encabezados de la tabla
          const _FilaEncabezadoActividad(),
          const Divider(height: 1, color: Color(0xFFE5E7EB)),
          const SizedBox(height: 4),

          const _FilaActividad(
            fecha:   '31/10/2026 · 18:42 h',
            usuario: 'Sistema',
            accion:  'Evento registrado',
            evento:  '1042',
          ),
          const Divider(height: 1, color: Color(0xFFF3F4F6)),

          const _FilaActividad(
            fecha:   '31/10/2026 · 10:46 h',
            usuario: 'Ana Pérez · OP-001',
            accion:  'Tomó la atención',
            evento:  '1041',
          ),
          const Divider(height: 1, color: Color(0xFFF3F4F6)),

          const _FilaActividad(
            fecha:   '31/10/2026 · 10:55 h',
            usuario: 'Ana Pérez · OP-001',
            accion:  'Evento resuelto',
            evento:  '1041',
          ),
        ],
      ),
    );
  }
}

class _FilaEncabezadoActividad extends StatelessWidget {
  const _FilaEncabezadoActividad();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              'Fecha y hora',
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
              'Usuario',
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
              'Acción',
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
              'Evento',
              style: TextStyle(
                fontSize:   12,
                fontWeight: FontWeight.w700,
                color:      kTextoSecundario,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilaActividad extends StatelessWidget {
  const _FilaActividad({
    required this.fecha,
    required this.usuario,
    required this.accion,
    required this.evento,
  });

  final String fecha;
  final String usuario;
  final String accion;
  final String evento;

  @override
  Widget build(BuildContext context) {
    const estilo = TextStyle(fontSize: 13, color: Color(0xFF374151));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(flex: 3, child: Text(fecha,   style: estilo)),
          Expanded(flex: 3, child: Text(usuario, style: estilo)),
          Expanded(flex: 3, child: Text(accion,  style: estilo)),
          Expanded(flex: 2, child: Text(evento,  style: estilo)),
        ],
      ),
    );
  }
}

class _CampoTexto extends StatelessWidget {
  const _CampoTexto({
    required this.label,
    required this.controller,
    this.requerido = false,
    this.hint,
  });

  final String                label;
  final TextEditingController controller;
  final bool                  requerido;
  final String?               hint;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text:  label,
            style: const TextStyle(
              fontSize:   13,
              fontWeight: FontWeight.w600,
              color:      Color(0xFF374151),
            ),
            children: requerido
                ? const [
                    TextSpan(
                      text:  ' *',
                      style: TextStyle(color: Colors.red),
                    ),
                  ]
                : [],
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          style: const TextStyle(fontSize: 14, color: Color(0xFF111827)),
          decoration: InputDecoration(
            hintText:  hint,
            hintStyle: const TextStyle(
              color: Color(0xFFADB5BD), fontSize: 14,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12, vertical: 12,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide:   const BorderSide(color: Color(0xFFCED4DA)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide:   const BorderSide(color: kBotonColor, width: 1.5),
            ),
            filled:    true,
            fillColor: Colors.white,
          ),
        ),
      ],
    );
  }
}

class _CampoDropdown extends StatelessWidget {
  const _CampoDropdown({
    required this.label,
    required this.opciones,
    required this.valorActual,
    required this.onCambiado,
    this.requerido = false,
  });

  final String                label;
  final List<String>          opciones;
  final String                valorActual;
  final ValueChanged<String?> onCambiado;
  final bool                  requerido;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text:  label,
            style: const TextStyle(
              fontSize:   13,
              fontWeight: FontWeight.w600,
              color:      Color(0xFF374151),
            ),
            children: requerido
                ? const [
                    TextSpan(
                      text:  ' *',
                      style: TextStyle(color: Colors.red),
                    ),
                  ]
                : [],
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: valorActual,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12, vertical: 12,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide:   const BorderSide(color: Color(0xFFCED4DA)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide:   const BorderSide(color: kBotonColor, width: 1.5),
            ),
            filled:    true,
            fillColor: Colors.white,
          ),
          items: opciones
              .map(
                (op) => DropdownMenuItem(
                  value: op,
                  child: Text(op, style: const TextStyle(fontSize: 14)),
                ),
              )
              .toList(),
          onChanged: onCambiado,
        ),
      ],
    );
  }
}
