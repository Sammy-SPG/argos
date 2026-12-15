import 'package:frontend/screens/administrador/admin_base_structure.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

// Historial de eventos — alcance global del administrador.
class HistorialEventosAdminScreen extends StatefulWidget {
  const HistorialEventosAdminScreen({super.key, required this.controlador});

  final ControladorSesion controlador;

  @override
  State<HistorialEventosAdminScreen> createState() =>
      _HistorialEventosAdminScreenState();
}

class _HistorialEventosAdminScreenState
    extends State<HistorialEventosAdminScreen> {
  String _sucursal = 'Todas';
  String _estado = 'Todos';
  String _tipo = 'Todos';
  final _desde = TextEditingController(text: '01/10/2026');
  final _hasta = TextEditingController(text: '31/10/2026');
  final _busqueda = TextEditingController();
  int _tabActivo = 0; // 0=Eventos, 1=Actividad

  static const _sucursales = ['Todas', 'Centro', 'Norte', 'Sur'];
  static const _estados = [
    'Todos',
    'Pendiente',
    'En atención',
    'Confirmado',
    'Resuelto',
    'Descartado',
  ];
  static const _tipos = ['Todos', 'Intrusión', 'Incendio', 'Falla del sistema'];

  @override
  void dispose() {
    _desde.dispose();
    _hasta.dispose();
    _busqueda.dispose();
    super.dispose();
  }

  // Genera y abre el PDF del historial con los eventos y actividad actuales.
  Future<void> _exportarPDF(BuildContext context) async {
    final doc = pw.Document();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (ctx) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'ARGOS · Historial de eventos',
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),
            pw.Text(
              'Sucursal: $_sucursal  |  Estado: $_estado  |  '
              'Tipo: $_tipo  |  Desde: ${_desde.text}  Hasta: ${_hasta.text}',
              style: const pw.TextStyle(fontSize: 10),
            ),
            pw.SizedBox(height: 8),
            pw.Divider(),
          ],
        ),
        build: (ctx) => [
          // Tabla de eventos.
          pw.Text(
            'Eventos',
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300),
            columnWidths: {
              0: const pw.FlexColumnWidth(4),
              1: const pw.FlexColumnWidth(3),
              2: const pw.FlexColumnWidth(2),
            },
            children: [
              // Encabezado.
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                children: [
                  _celda('Evento / Fecha', negrita: true),
                  _celda('Sucursal · Anomalía', negrita: true),
                  _celda('Estado', negrita: true),
                ],
              ),
              // Fila 1.
              pw.TableRow(
                children: [
                  _celda('1042 · 31 oct 2026, 18:42 h'),
                  _celda('Centro · Intrusión'),
                  _celda('Pendiente'),
                ],
              ),
              // Fila 2.
              pw.TableRow(
                children: [
                  _celda('1041 · 31 oct 2026, 10:45 h'),
                  _celda('Centro · Falla del sistema'),
                  _celda('Resuelto'),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 20),

          // Tabla de actividad.
          pw.Text(
            'Actividad · Auditoría',
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300),
            columnWidths: {
              0: const pw.FlexColumnWidth(3),
              1: const pw.FlexColumnWidth(3),
              2: const pw.FlexColumnWidth(3),
              3: const pw.FlexColumnWidth(1),
            },
            children: [
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                children: [
                  _celda('Fecha y hora', negrita: true),
                  _celda('Usuario', negrita: true),
                  _celda('Acción', negrita: true),
                  _celda('Evento', negrita: true),
                ],
              ),
              for (final a in _actividad)
                pw.TableRow(
                  children: [
                    _celda(a.$1),
                    _celda(a.$2),
                    _celda(a.$3),
                    _celda(a.$4),
                  ],
                ),
            ],
          ),

          pw.SizedBox(height: 20),
          pw.Text(
            'ARGOS · Operación segura · ${DateTime.now().year}',
            style: const pw.TextStyle(fontSize: 9),
          ),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (_) async => doc.save(),
      name: 'historial_eventos_argos.pdf',
    );
  }

  static pw.Widget _celda(String texto, {bool negrita = false}) => pw.Padding(
    padding: const pw.EdgeInsets.all(6),
    child: pw.Text(
      texto,
      style: pw.TextStyle(
        fontSize: 9,
        fontWeight: negrita ? pw.FontWeight.bold : pw.FontWeight.normal,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return AdminBaseStructure(
      controlador: widget.controlador,
      tipo: AdminSidebarTipo.global,
      itemActivoGlobal: 4,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(32, 32, 32, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Historial de eventos',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Consulta de eventos y actividad · Todas las sucursales',
              style: TextStyle(fontSize: 13, color: kTextoSecundario),
            ),
            const SizedBox(height: 20),

            // Filtros.
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Filtros de consulta',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF111827),
                    ),
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: _Dropdown(
                          label: 'Sucursal',
                          opciones: _sucursales,
                          valorActual: _sucursal,
                          onCambiado: (v) {
                            if (v != null) setState(() => _sucursal = v);
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _Dropdown(
                          label: 'Estado',
                          opciones: _estados,
                          valorActual: _estado,
                          onCambiado: (v) {
                            if (v != null) setState(() => _estado = v);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(
                        child: _Campo(
                          label: 'Desde',
                          controller: _desde,
                          hint: 'DD/MM/YYYY',
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _Campo(
                          label: 'Hasta',
                          controller: _hasta,
                          hint: 'DD/MM/YYYY',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(
                        child: _Dropdown(
                          label: 'Tipo de evento',
                          opciones: _tipos,
                          valorActual: _tipo,
                          onCambiado: (v) {
                            if (v != null) setState(() => _tipo = v);
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _Campo(
                          label: 'Buscar evento',
                          controller: _busqueda,
                          hint: 'Identificador o anomalía',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  Wrap(
                    spacing: 10,
                    children: [
                      ElevatedButton(
                        onPressed: () => setState(() {}),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kBotonColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          elevation: 1,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        child: const Text(
                          'Filtrar',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _exportarPDF(context),
                        icon: const Icon(
                          Icons.picture_as_pdf_outlined,
                          size: 16,
                        ),
                        label: const Text(
                          'Exportar PDF',
                          style: TextStyle(fontSize: 13),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF374151),
                          side: const BorderSide(color: Color(0xFFD1D5DB)),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                      OutlinedButton(
                        onPressed: () => setState(() {
                          _sucursal = 'Todas';
                          _estado = 'Todos';
                          _tipo = 'Todos';
                          _desde.text = '01/10/2026';
                          _hasta.text = '31/10/2026';
                          _busqueda.clear();
                        }),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF374151),
                          side: const BorderSide(color: Color(0xFFD1D5DB)),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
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
            ),
            const SizedBox(height: 20),

            // Tabs.
            Row(
              children: [
                _TabBtn(
                  label: 'Eventos',
                  activo: _tabActivo == 0,
                  onTap: () => setState(() => _tabActivo = 0),
                ),
                const SizedBox(width: 8),
                _TabBtn(
                  label: 'Actividad',
                  activo: _tabActivo == 1,
                  onTap: () => setState(() => _tabActivo = 1),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Tabla eventos.
            if (_tabActivo == 0)
              Container(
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
                      'Eventos',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF111827),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Row(
                      children: [
                        Expanded(
                          flex: 4,
                          child: Text(
                            'Evento / Fecha y hora',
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
                            'Sucursal · Anomalía',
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
                      evento: '1042 · 31 de octubre de 2026, 18:42 h',
                      sucursalAnomalia: 'Centro · Intrusión',
                      estadoWidget: const BadgeRojo(texto: 'Pendiente'),
                    ),
                    const Divider(height: 16),
                    _FilaEvento(
                      evento: '1041 · 31 de octubre de 2026, 10:45 h',
                      sucursalAnomalia: 'Centro · Falla del sistema',
                      estadoWidget: const BadgeVerde(texto: 'Resuelto'),
                    ),
                    const Divider(height: 16),

                    // Paginación.
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        OutlinedButton(
                          onPressed: null,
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
                            'Anterior',
                            style: TextStyle(fontSize: 13),
                          ),
                        ),
                        const Text(
                          'Página 1 de 1 · 2 eventos',
                          style: TextStyle(
                            fontSize: 12,
                            color: kTextoSecundario,
                          ),
                        ),
                        OutlinedButton(
                          onPressed: null,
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
                            'Siguiente',
                            style: TextStyle(fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              )
            // Tabla actividad.
            else
              Container(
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
                      'Actividad · Auditoría',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF111827),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Registro de acciones sobre los eventos. '
                      'Fechas de auditoría en 2026.',
                      style: TextStyle(fontSize: 12, color: kTextoSecundario),
                    ),
                    const SizedBox(height: 16),
                    const Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Text(
                            'Fecha y hora',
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
                            'Usuario',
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
                            'Acción',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: kTextoSecundario,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: Text(
                            'Evento',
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

                    for (final a in _actividad) ...[
                      Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: Text(
                              a.$1,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF374151),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Text(
                              a.$2,
                              style: const TextStyle(
                                fontSize: 13,
                                color: kTextoSecundario,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Text(
                              a.$3,
                              style: const TextStyle(
                                fontSize: 13,
                                color: kTextoSecundario,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: Text(
                              a.$4,
                              style: const TextStyle(
                                fontSize: 13,
                                color: kTextoSecundario,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 16),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  static const _actividad = [
    ('31/10/2026 · 18:42 h', 'Sistema', 'Evento registrado', '1042'),
    ('31/10/2026 · 10:46 h', 'Ana Pérez · OP-001', 'Tomó la atención', '1041'),
    ('31/10/2026 · 10:55 h', 'Ana Pérez · OP-001', 'Evento resuelto', '1041'),
  ];
}

class _FilaEvento extends StatelessWidget {
  const _FilaEvento({
    required this.evento,
    required this.sucursalAnomalia,
    required this.estadoWidget,
  });

  final String evento;
  final String sucursalAnomalia;
  final Widget estadoWidget;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 4,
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
            sucursalAnomalia,
            style: const TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
        ),
        Expanded(
          flex: 2,
          child: Align(alignment: Alignment.centerLeft, child: estadoWidget),
        ),
        SizedBox(
          width: 90,
          child: OutlinedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.open_in_new, size: 13),
            label: const Text('Detalle', style: TextStyle(fontSize: 12)),
            style: OutlinedButton.styleFrom(
              foregroundColor: kBotonColor,
              side: const BorderSide(color: Color(0xFFBFDBFE)),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TabBtn extends StatelessWidget {
  const _TabBtn({
    required this.label,
    required this.activo,
    required this.onTap,
  });

  final String label;
  final bool activo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: activo ? kBotonColor : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: activo ? kBotonColor : const Color(0xFFD1D5DB),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: activo ? Colors.white : const Color(0xFF374151),
          ),
        ),
      ),
    );
  }
}

class _Campo extends StatelessWidget {
  const _Campo({required this.label, required this.controller, this.hint});

  final String label;
  final TextEditingController controller;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          style: const TextStyle(fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFFADB5BD), fontSize: 14),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(color: Color(0xFFCED4DA)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(color: kBotonColor, width: 1.5),
            ),
            filled: true,
            fillColor: Colors.white,
          ),
        ),
      ],
    );
  }
}

class _Dropdown extends StatelessWidget {
  const _Dropdown({
    required this.label,
    required this.opciones,
    required this.valorActual,
    required this.onCambiado,
  });

  final String label;
  final List<String> opciones;
  final String valorActual;
  final ValueChanged<String?> onCambiado;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: valorActual,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(color: Color(0xFFCED4DA)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(color: kBotonColor, width: 1.5),
            ),
            filled: true,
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
