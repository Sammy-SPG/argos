import 'package:frontend/screens/gerente/gerente_base_structure.dart';
import 'package:frontend/screens/gerente/historial_eventos_screen.dart';
import 'package:frontend/screens/gerente/particiones_screen.dart';
import 'package:frontend/services/gerente/sucursal_service.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/state/gerente/controlador_datos_horario.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

// Datos locales, horario semanal y descansos recurrentes de la sucursal.
class DatosHorarioScreen extends StatefulWidget {
  const DatosHorarioScreen({super.key, required this.controlador});

  final ControladorSesion controlador;

  @override
  State<DatosHorarioScreen> createState() => _DatosHorarioScreenState();
}

class _DatosHorarioScreenState extends State<DatosHorarioScreen> {
  late final ControladorDatosHorario _controlador;

  final TextEditingController _nombre = TextEditingController();
  final TextEditingController _calle = TextEditingController();
  final TextEditingController _numero = TextEditingController();
  final TextEditingController _colonia = TextEditingController();
  final TextEditingController _cp = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  // Filas de descansos recurrentes editables: día y mes.
  final List<TextEditingController> _ctrlsDia = [];
  final List<TextEditingController> _ctrlsMes = [];

  String _zonaHoraria = 'America/Mexico_City';

  @override
  void initState() {
    super.initState();
    _controlador = ControladorDatosHorario(
      token: widget.controlador.token ?? '',
      sucursalId: widget.controlador.sesion?.sucursalId ?? 0,
    );
    _controlador.addListener(_poblarFormularios);
    _controlador.cargar();
  }

  // Rellena los campos cuando la sucursal llega del API.
  void _poblarFormularios() {
    final sucursal = _controlador.sucursal;
    if (sucursal == null) return;
    if (_nombre.text.isEmpty) {
      _nombre.text = sucursal.nombre;
      _calle.text = sucursal.calle;
      _numero.text = sucursal.numero;
      _colonia.text = sucursal.colonia;
      _cp.text = sucursal.cp;
      _zonaHoraria = sucursal.zonaHoraria;
      setState(() {});
    }
    if (_ctrlsDia.isEmpty) {
      for (final fecha in _controlador.descansos) {
        _ctrlsDia.add(TextEditingController(text: fecha.dia.toString()));
        _ctrlsMes.add(TextEditingController(text: fecha.mes.toString()));
      }
      setState(() {});
    }
  }

  @override
  void dispose() {
    _controlador.removeListener(_poblarFormularios);
    _controlador.dispose();
    _nombre.dispose();
    _calle.dispose();
    _numero.dispose();
    _colonia.dispose();
    _cp.dispose();
    for (final c in _ctrlsDia) {
      c.dispose();
    }
    for (final c in _ctrlsMes) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _guardarDatos() async {
    if (!_formKey.currentState!.validate()) return;
    final confirmado = await ArgosDialogo.mostrarConfirmacion(
      context,
      titulo: '¿Desea guardar los cambios?',
      mensaje: 'Los cambios se aplicarán a los datos de la sucursal.',
    );
    if (!mounted || !confirmado) return;
    final error = await _controlador.guardarDatos(
      nombre: _nombre.text,
      calle: _calle.text,
      numero: _numero.text,
      colonia: _colonia.text,
      cp: _cp.text,
    );
    if (!mounted) return;
    await ArgosDialogo.mostrar(
      context,
      titulo: error == null ? 'Cambios guardados' : 'No se pudo guardar',
      mensaje:
          error ?? 'Los datos de la sucursal se actualizaron correctamente.',
      tipo: error == null ? TipoDialogoArgos.exito : TipoDialogoArgos.error,
    );
  }

  Future<void> _guardarHorario() async {
    final confirmado = await ArgosDialogo.mostrarConfirmacion(
      context,
      titulo: '¿Guardar el horario?',
      mensaje: 'Se reemplazará el horario semanal completo de la sucursal.',
    );
    if (!mounted || !confirmado) return;
    final error = await _controlador.guardarHorario(_controlador.horario);
    if (!mounted) return;
    await ArgosDialogo.mostrar(
      context,
      titulo: error == null ? 'Horario guardado' : 'No se pudo guardar',
      mensaje: error ?? 'El horario semanal fue actualizado.',
      tipo: error == null ? TipoDialogoArgos.exito : TipoDialogoArgos.error,
    );
  }

  Future<void> _guardarDescansos() async {
    final confirmado = await ArgosDialogo.mostrarConfirmacion(
      context,
      titulo: '¿Guardar los descansos?',
      mensaje: 'Se reemplazará la lista completa de descansos recurrentes.',
    );
    if (!mounted || !confirmado) return;

    final fechas = <FechaDescanso>[];
    for (int i = 0; i < _ctrlsDia.length; i++) {
      final dia = int.tryParse(_ctrlsDia[i].text.trim());
      final mes = int.tryParse(_ctrlsMes[i].text.trim());
      if (dia == null || mes == null || dia < 1 || mes < 1 || mes > 12) {
        if (!mounted) return;
        await ArgosDialogo.mostrar(
          context,
          titulo: 'Descansos inválidos',
          mensaje: 'Revisa el día y el mes de cada fila antes de guardar.',
          tipo: TipoDialogoArgos.error,
        );
        return;
      }
      fechas.add(FechaDescanso(dia: dia, mes: mes));
    }

    final error = await _controlador.guardarDescansos(fechas);
    if (!mounted) return;
    await ArgosDialogo.mostrar(
      context,
      titulo: error == null ? 'Descansos guardados' : 'No se pudo guardar',
      mensaje: error ?? 'Los descansos recurrentes fueron actualizados.',
      tipo: error == null ? TipoDialogoArgos.exito : TipoDialogoArgos.error,
    );
  }

  @override
  Widget build(BuildContext context) {
    return GerenteBaseStructure(
      controlador: widget.controlador,
      itemActivo: 2,
      child: ListenableBuilder(
        listenable: _controlador,
        builder: (context, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(32, 32, 32, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Datos y horarios',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_controlador.sucursal?.nombre ?? 'Sucursal asignada'} · '
                  'Datos locales y horario de operación',
                  style: const TextStyle(fontSize: 13, color: kTextoSecundario),
                ),
                const SizedBox(height: 14),

                if (_controlador.sucursal?.estado == 'activa')
                  const BadgeVerde(texto: 'Sucursal activa')
                else if (_controlador.sucursal != null)
                  const BadgeRojo(texto: 'Sucursal inactiva'),
                const SizedBox(height: 20),

                if (_controlador.cargando)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_controlador.error != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      _controlador.error!,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFFDC2626),
                      ),
                    ),
                  )
                else ...[
                  _TarjetaDatosSucursal(
                    formKey: _formKey,
                    nombre: _nombre,
                    calle: _calle,
                    numero: _numero,
                    colonia: _colonia,
                    cp: _cp,
                    zonaHoraria: _zonaHoraria,
                    onZonaHorariaCambiada: (v) {
                      if (v != null) setState(() => _zonaHoraria = v);
                    },
                  ),
                  const SizedBox(height: 20),

                  _TarjetaHorarioSemanal(
                    horario: _controlador.horario,
                    onGuardado: _guardarHorario,
                  ),
                  const SizedBox(height: 20),

                  _TarjetaDescansos(
                    ctrlsDia: _ctrlsDia,
                    ctrlsMes: _ctrlsMes,
                    onGuardado: _guardarDescansos,
                    onAgregarFila: () => setState(() {
                      _ctrlsDia.add(TextEditingController());
                      _ctrlsMes.add(TextEditingController());
                    }),
                    onQuitarFila: (indice) => setState(() {
                      _ctrlsDia.removeAt(indice).dispose();
                      _ctrlsMes.removeAt(indice).dispose();
                    }),
                  ),
                  const SizedBox(height: 24),

                  _FilaBotonesAccion(
                    controlador: widget.controlador,
                    nombreCtrl: _nombre,
                    onGuardarDatos: _guardarDatos,
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

// Datos locales de la sucursal: los campos que acepta el API.
class _TarjetaDatosSucursal extends StatelessWidget {
  const _TarjetaDatosSucursal({
    required this.formKey,
    required this.nombre,
    required this.calle,
    required this.numero,
    required this.colonia,
    required this.cp,
    required this.zonaHoraria,
    required this.onZonaHorariaCambiada,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController nombre;
  final TextEditingController calle;
  final TextEditingController numero;
  final TextEditingController colonia;
  final TextEditingController cp;
  final String zonaHoraria;
  final ValueChanged<String?> onZonaHorariaCambiada;

  static String? _validarObligatorio(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Este campo es obligatorio.';
    }
    return null;
  }

  static String? _validarCp(String? value) {
    if (value == null || !RegExp(r'^\d{5}$').hasMatch(value.trim())) {
      return 'Debe ser un código postal de 5 dígitos.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              nombre.text.isEmpty ? 'Sucursal asignada' : nombre.text,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: _CampoTexto(
                    label: 'Nombre',
                    requerido: true,
                    controller: nombre,
                    hint: 'Nombre de la sucursal',
                    validator: _validarObligatorio,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _CampoTexto(
                    label: 'Calle',
                    requerido: true,
                    controller: calle,
                    hint: 'Calle',
                    validator: _validarObligatorio,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: _CampoTexto(
                    label: 'Número',
                    requerido: true,
                    controller: numero,
                    hint: 'Número exterior',
                    validator: _validarObligatorio,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _CampoTexto(
                    label: 'Colonia',
                    requerido: true,
                    controller: colonia,
                    hint: 'Colonia',
                    validator: _validarObligatorio,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: _CampoTexto(
                    label: 'Código postal',
                    requerido: true,
                    controller: cp,
                    hint: '5 dígitos',
                    validator: _validarCp,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _CampoDropdown(
                    label: 'Zona horaria',
                    requerido: true,
                    opciones: const ['America/Mexico_City'],
                    valorActual: zonaHoraria,
                    onCambiado: onZonaHorariaCambiada,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Horario semanal: los 7 días que maneja el API.
class _TarjetaHorarioSemanal extends StatelessWidget {
  const _TarjetaHorarioSemanal({
    required this.horario,
    required this.onGuardado,
  });

  final List<DiaHorario> horario;
  final Future<void> Function() onGuardado;

  static const Map<String, String> etiquetasDia = {
    'lunes': 'Lunes',
    'martes': 'Martes',
    'miércoles': 'Miércoles',
    'jueves': 'Jueves',
    'viernes': 'Viernes',
    'sábado': 'Sábado',
    'domingo': 'Domingo',
  };

  @override
  Widget build(BuildContext context) {
    return Container(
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
            'Horario semanal',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Marca los días laborables y captura la apertura y el cierre en '
            'formato HH:MM. Los días no laborables no deben llevar horas.',
            style: TextStyle(fontSize: 12, color: kTextoSecundario),
          ),
          const SizedBox(height: 16),

          const Row(
            children: [
              Expanded(flex: 3, child: Text('Día', style: _estiloEncabezado)),
              Expanded(
                flex: 2,
                child: Text('Laborable', style: _estiloEncabezado),
              ),
              Expanded(
                flex: 2,
                child: Text('Apertura', style: _estiloEncabezado),
              ),
              Expanded(
                flex: 2,
                child: Text('Cierre', style: _estiloEncabezado),
              ),
            ],
          ),
          const Divider(height: 16),

          for (int i = 0; i < horario.length; i++) ...[
            if (i > 0) const Divider(height: 12),
            _FilaDiaHorario(dia: horario[i]),
          ],
          const SizedBox(height: 16),

          ElevatedButton(
            onPressed: onGuardado,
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
              'Guardar horario',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  static const TextStyle _estiloEncabezado = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    color: kTextoSecundario,
  );
}

// Fila de un día del horario semanal.
class _FilaDiaHorario extends StatefulWidget {
  const _FilaDiaHorario({required this.dia});

  final DiaHorario dia;

  @override
  State<_FilaDiaHorario> createState() => _FilaDiaHorarioState();
}

class _FilaDiaHorarioState extends State<_FilaDiaHorario> {
  late bool _laborable = widget.dia.laborable;

  String get _etiqueta =>
      _TarjetaHorarioSemanal.etiquetasDia[widget.dia.dia] ?? widget.dia.dia;

  OutlineInputBorder _borde() => OutlineInputBorder(
    borderRadius: BorderRadius.circular(6),
    borderSide: const BorderSide(color: Color(0xFFCED4DA)),
  );

  InputDecoration _deco(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Color(0xFFADB5BD), fontSize: 13),
    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    isDense: true,
    enabledBorder: _borde(),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(6),
      borderSide: const BorderSide(color: kBotonColor, width: 1.5),
    ),
    filled: true,
    fillColor: Colors.white,
  );

  @override
  Widget build(BuildContext context) {
    final dia = widget.dia;

    return Row(
      children: [
        Expanded(
          flex: 3,
          child: Text(
            _etiqueta,
            style: const TextStyle(fontSize: 13, color: Color(0xFF111827)),
          ),
        ),
        Expanded(
          flex: 2,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Switch(
              value: _laborable,
              onChanged: (valor) {
                setState(() => _laborable = valor);
                dia.laborable = valor;
                if (!valor) {
                  dia.entrada = null;
                  dia.salida = null;
                }
              },
            ),
          ),
        ),
        Expanded(
          flex: 2,
          child: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextFormField(
              initialValue: dia.entrada ?? '',
              enabled: _laborable,
              style: const TextStyle(fontSize: 13),
              decoration: _deco('09:00'),
              onChanged: (texto) =>
                  dia.entrada = texto.trim().isEmpty ? null : texto.trim(),
            ),
          ),
        ),
        Expanded(
          flex: 2,
          child: TextFormField(
            initialValue: dia.salida ?? '',
            enabled: _laborable,
            style: const TextStyle(fontSize: 13),
            decoration: _deco('18:00'),
            onChanged: (texto) =>
                dia.salida = texto.trim().isEmpty ? null : texto.trim(),
          ),
        ),
      ],
    );
  }
}

// Descansos recurrentes: filas editables de día y mes.
class _TarjetaDescansos extends StatelessWidget {
  const _TarjetaDescansos({
    required this.ctrlsDia,
    required this.ctrlsMes,
    required this.onGuardado,
    required this.onAgregarFila,
    required this.onQuitarFila,
  });

  final List<TextEditingController> ctrlsDia;
  final List<TextEditingController> ctrlsMes;
  final Future<void> Function() onGuardado;
  final VoidCallback onAgregarFila;
  final void Function(int) onQuitarFila;

  OutlineInputBorder _borde() => OutlineInputBorder(
    borderRadius: BorderRadius.circular(6),
    borderSide: const BorderSide(color: Color(0xFFCED4DA)),
  );

  InputDecoration _deco(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Color(0xFFADB5BD), fontSize: 13),
    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    isDense: true,
    enabledBorder: _borde(),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(6),
      borderSide: const BorderSide(color: kBotonColor, width: 1.5),
    ),
    filled: true,
    fillColor: Colors.white,
  );

  @override
  Widget build(BuildContext context) {
    return Container(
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
            'Descansos recurrentes',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Días del año en los que la sucursal no opera. El guardado '
            'reemplaza la lista completa.',
            style: TextStyle(fontSize: 12, color: kTextoSecundario),
          ),
          const SizedBox(height: 16),

          for (int i = 0; i < ctrlsDia.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            Row(
              children: [
                SizedBox(
                  width: 90,
                  child: TextFormField(
                    controller: ctrlsDia[i],
                    keyboardType: TextInputType.number,
                    style: const TextStyle(fontSize: 13),
                    decoration: _deco('Día'),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 90,
                  child: TextFormField(
                    controller: ctrlsMes[i],
                    keyboardType: TextInputType.number,
                    style: const TextStyle(fontSize: 13),
                    decoration: _deco('Mes'),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () => onQuitarFila(i),
                  child: const Text(
                    'Quitar',
                    style: TextStyle(fontSize: 12, color: Color(0xFFDC2626)),
                  ),
                ),
              ],
            ),
          ],
          if (ctrlsDia.isEmpty)
            const Text(
              'Sin descansos recurrentes registrados.',
              style: TextStyle(fontSize: 13, color: kTextoSecundario),
            ),
          const SizedBox(height: 12),

          Wrap(
            spacing: 10,
            children: [
              OutlinedButton(
                onPressed: onAgregarFila,
                style: OutlinedButton.styleFrom(
                  foregroundColor: kBotonColor,
                  side: const BorderSide(color: Color(0xFFBFDBFE)),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: const Text(
                  '+ Agregar descanso',
                  style: TextStyle(fontSize: 13),
                ),
              ),
              ElevatedButton(
                onPressed: onGuardado,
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
                child: const Text(
                  'Guardar descansos',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Botones de acción de la sección.
class _FilaBotonesAccion extends StatelessWidget {
  const _FilaBotonesAccion({
    required this.controlador,
    required this.nombreCtrl,
    required this.onGuardarDatos,
  });

  final ControladorSesion controlador;
  final TextEditingController nombreCtrl;
  final Future<void> Function() onGuardarDatos;

  Future<void> _confirmarDesactivar(BuildContext context) async {
    final confirmado = await ArgosDialogo.mostrarConfirmacion(
      context,
      titulo: '¿Está seguro de desactivar la sucursal?',
      mensaje: 'La sucursal quedará inactiva.',
      tipo: TipoDialogoArgos.error,
    );
    if (!context.mounted) return;
    if (confirmado) {
      // TODO: el endpoint de estado requiere alcance global (administrador).
      await ArgosDialogo.mostrar(
        context,
        titulo: 'Acción no disponible',
        mensaje:
            'El cambio de estado de la sucursal requiere permisos de '
            'administrador; queda pendiente en el API para el gerente.',
        tipo: TipoDialogoArgos.info,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 10,
      children: [
        ElevatedButton(
          onPressed: onGuardarDatos,
          style: ElevatedButton.styleFrom(
            backgroundColor: kBotonColor,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          child: const Text(
            'Guardar cambios',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ),

        OutlinedButton(
          onPressed: nombreCtrl.text.trim().isNotEmpty
              ? () => _confirmarDesactivar(context)
              : null,
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFFDC2626),
            side: const BorderSide(color: Color(0xFFFCA5A5)),
            backgroundColor: const Color(0xFFFFF1F2),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          child: const Text(
            'Desactivar sucursal',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          ),
        ),

        OutlinedButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ParticionesScreen(controlador: controlador),
            ),
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF374151),
            side: const BorderSide(color: Color(0xFFD1D5DB)),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          child: const Text('Zonas y equipos', style: TextStyle(fontSize: 13)),
        ),

        OutlinedButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => HistorialEventosScreen(controlador: controlador),
            ),
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF374151),
            side: const BorderSide(color: Color(0xFFD1D5DB)),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          child: const Text('Ver historial', style: TextStyle(fontSize: 13)),
        ),
      ],
    );
  }
}

// Campos reutilizables.
class _CampoTexto extends StatelessWidget {
  const _CampoTexto({
    required this.label,
    required this.controller,
    this.requerido = false,
    this.hint,
    this.validator,
  });

  final String label;
  final TextEditingController controller;
  final bool requerido;
  final String? hint;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF374151),
            ),
            children: requerido
                ? const [
                    TextSpan(
                      text: ' *',
                      style: TextStyle(color: Colors.red),
                    ),
                  ]
                : [],
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          validator: validator,
          style: const TextStyle(fontSize: 14, color: Color(0xFF111827)),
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

class _CampoDropdown extends StatelessWidget {
  const _CampoDropdown({
    required this.label,
    required this.opciones,
    required this.valorActual,
    required this.onCambiado,
    this.requerido = false,
  });

  final String label;
  final List<String> opciones;
  final String valorActual;
  final ValueChanged<String?> onCambiado;
  final bool requerido;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF374151),
            ),
            children: requerido
                ? const [
                    TextSpan(
                      text: ' *',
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
