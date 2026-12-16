import 'package:frontend/services/gerente/sucursal_service.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

// Horario semanal: los 7 días que maneja el API.
class TarjetaHorarioSemanal extends StatelessWidget {
  const TarjetaHorarioSemanal({
    super.key,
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
            _FilaDiaHorario(key: ObjectKey(horario[i]), dia: horario[i]),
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
  const _FilaDiaHorario({super.key, required this.dia});

  final DiaHorario dia;

  @override
  State<_FilaDiaHorario> createState() => _FilaDiaHorarioState();
}

class _FilaDiaHorarioState extends State<_FilaDiaHorario> {
  late bool _laborable = widget.dia.laborable;

  String get _etiqueta =>
      TarjetaHorarioSemanal.etiquetasDia[widget.dia.dia] ?? widget.dia.dia;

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
              key: ValueKey(('entrada', _laborable)),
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
            key: ValueKey(('salida', _laborable)),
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
