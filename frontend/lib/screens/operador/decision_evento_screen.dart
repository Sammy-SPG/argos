import 'package:frontend/screens/operador/eventos_por_atender_screen.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

class DecisionEventoScreen extends StatefulWidget {
  const DecisionEventoScreen({super.key, required this.controlador});

  final ControladorSesion controlador;

  @override
  State<DecisionEventoScreen> createState() => _DecisionEventoScreenState();
}

class _DecisionEventoScreenState extends State<DecisionEventoScreen> {
  Future<void> _cerrarSesion() async {
    await widget.controlador.cerrarSesion();
    if (!mounted) return;
    Navigator.of(context).popUntil((ruta) => ruta.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final nombre        = widget.controlador.sesion?.nombre        ?? '';
    final apellido      = widget.controlador.sesion?.apellido      ?? '';
    final numeroControl = widget.controlador.sesion?.numeroControl ?? '';

    return Scaffold(
      backgroundColor: kFondoColor,
      body: SafeArea(child: Column(
        children: [
          ArgosNavbar(
            nombreUsuario:  '$nombre $apellido Â· $numeroControl',
            onCerrarSesion: _cerrarSesion,
          ),
          const ArgosSubNavbar(texto: 'Operador Â· Sucursal Centro'),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _Sidebar(),
                Expanded(
                  child: _AreaContenido(
                    controlador:   widget.controlador,
                    numeroControl: numeroControl,
                  ),
                ),
              ],
            ),
          ),
          const ArgosFooter(),
        ],
      ),
    ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar();

  @override
  Widget build(BuildContext context) {
    return Container(
      width:       160,
      color:       kSidebarColor,
      constraints: const BoxConstraints(minHeight: double.infinity),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // SecciÃ³n
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 20, 16, 12),
            child: Text(
              'OPERACIÃ“N ARGOS',
              style: TextStyle(
                color:         Colors.white38,
                fontSize:      10,
                fontWeight:    FontWeight.w600,
                letterSpacing: 1.2,
              ),
            ),
          ),

          // DecisiÃ³n y cierre
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(20),
              border: const Border(
                left: BorderSide(color: kBotonColor, width: 3),
              ),
            ),
            child: const Row(
              children: [
                Icon(Icons.task_alt_outlined, color: Colors.white, size: 16),
                SizedBox(width: 10),
                Flexible(
                  child: Text(
                    'DecisiÃ³n y cierre',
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

          // Estado de monitoreo
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Icon(Icons.wifi, color: Colors.white38, size: 14),
                ]),
                SizedBox(height: 4),
                Text(
                  'Monitoreo conectado',
                  style: TextStyle(color: Colors.white54, fontSize: 11),
                ),
                SizedBox(height: 2),
                // Fecha/hora en tiempo real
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
    required this.numeroControl,
  });

  final ControladorSesion controlador;
  final String            numeroControl;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // TÃ­tulo
          const Text(
            'DecisiÃ³n del evento 1042',
            style: TextStyle(
              fontSize:   28,
              fontWeight: FontWeight.bold,
              color:      Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Las decisiones corresponden al encargado vigente.',
            style: TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
          const SizedBox(height: 16),

          // Banner de estado actual
          // Datos reales del evento
          _BannerEstado(numeroControl: numeroControl),
          const SizedBox(height: 20),

          // Tarjeta de seguimiento del evento
          const _TarjetaSeguimiento(),
          const SizedBox(height: 20),

          // Formulario de decisiÃ³n
          _FormularioDecision(controlador: controlador),
        ],
      ),
    );
  }
}

//Estado
class _BannerEstado extends StatelessWidget {
  const _BannerEstado({required this.numeroControl});

  final String numeroControl;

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
            // Encargado y estado real del evento
            child: Text(
              'Estado actual: En atenciÃ³n Â· '
              'Encargado vigente: $numeroControl. '
              'Revisa la decisiÃ³n y documenta el motivo antes de registrarla.',
              style: const TextStyle(
                fontSize: 13,
                color:    Color(0xFF1D4ED8),
                height:   1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

//Seguimiento del evento
class _TarjetaSeguimiento extends StatelessWidget {
  const _TarjetaSeguimiento();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color:        Colors.white,
        borderRadius: BorderRadius.circular(8),
        border:       Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Etiqueta superior
          const Text(
            'SEGUIMIENTO DEL EVENTO',
            style: TextStyle(
              fontSize:      11,
              fontWeight:    FontWeight.w600,
              color:         kTextoSecundario,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 14),

          // Pasos
          // Paso activo dinÃ¡mico segÃºn estado real del evento
          Row(
            children: const [
              Expanded(child: _PasoSeguimiento(
                label:   'Pendiente',
                icono:   Icons.access_time_outlined,
                activo:  false,
              )),
              Expanded(child: _PasoSeguimiento(
                label:   'En atenciÃ³n',
                icono:   Icons.access_time_outlined,
                activo:  true,
              )),
              Expanded(child: _PasoSeguimiento(
                label:   'Confirmado',
                icono:   Icons.check_circle_outline,
                activo:  false,
              )),
              Expanded(child: _PasoSeguimiento(
                label:   'Resuelto',
                icono:   Icons.check_circle_outline,
                activo:  false,
              )),
            ],
          ),
          const SizedBox(height: 14),

          // Estado actual con badge
          Row(
            children: const [
              Text(
                'Estado actual',
                style: TextStyle(fontSize: 13, color: kTextoSecundario),
              ),
              SizedBox(width: 10),
              BadgeAzul(texto: 'En atenciÃ³n'),
            ],
          ),
        ],
      ),
    );
  }
}

class _PasoSeguimiento extends StatelessWidget {
  const _PasoSeguimiento({
    required this.label,
    required this.icono,
    required this.activo,
  });

  final String   label;
  final IconData icono;
  final bool     activo;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color:        activo
            ? const Color(0xFFEFF6FF)
            : const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: activo
              ? const Color(0xFF2563EB)
              : const Color(0xFFE5E7EB),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icono,
            size:  14,
            color: activo
                ? const Color(0xFF2563EB)
                : kTextoSecundario,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize:   12,
                fontWeight: activo ? FontWeight.w600 : FontWeight.normal,
                color:      activo
                    ? const Color(0xFF1D4ED8)
                    : kTextoSecundario,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

//Toma de decisiÃ³n
class _FormularioDecision extends StatefulWidget {
  const _FormularioDecision({required this.controlador});

  final ControladorSesion controlador;

  @override
  State<_FormularioDecision> createState() => _FormularioDecisionState();
}

class _FormularioDecisionState extends State<_FormularioDecision> {
  //Decision:
  // TODO: estas opciones corresponden a las acciones del backend:
  //       confirmar incidente real â†’ evento_confirmacion
  //       descartar (falsa alarma) â†’ evento_descarte
  //       resolver el evento       â†’ evento_resolucion
  static const List<String> _opciones = [
    'Confirmar incidente real',
    'Descartar Â· Falsa alarma',
    'Resolver el evento',
  ];

  String  _decisionSeleccionada = 'Confirmar incidente real';
  final   TextEditingController _observacion = TextEditingController();
  final   GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _observacion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color:        Colors.white,
        borderRadius: BorderRadius.circular(8),
        border:       Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // TÃ­tulo del formulario
          const Text(
            'Registrar decisiÃ³n',
            style: TextStyle(
              fontSize:   18,
              fontWeight: FontWeight.bold,
              color:      Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 20),

          // DecisiÃ³n 
          RichText(
            text: const TextSpan(
              text: 'DecisiÃ³n',
              style: TextStyle(
                fontSize:   13,
                fontWeight: FontWeight.w600,
                color:      Color(0xFF374151),
              ),
              children: [
                TextSpan(
                  text:  ' *',
                  style: TextStyle(color: Colors.red),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            initialValue: _decisionSeleccionada,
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
                borderSide:   const BorderSide(
                  color: kBotonColor, width: 1.5,
                ),
              ),
              filled:    true,
              fillColor: Colors.white,
            ),
            items: _opciones
                .map((opcion) => DropdownMenuItem(
                      value: opcion,
                      child: Text(opcion,
                          style: const TextStyle(fontSize: 14)),
                    ))
                .toList(),
            onChanged: (valor) {
              if (valor != null) {
                setState(() => _decisionSeleccionada = valor);
              }
            },
          ),
          const SizedBox(height: 16),

          //  ObservaciÃ³n 
          RichText(
            text: const TextSpan(
              text: 'ObservaciÃ³n, motivo o resultado de gestiÃ³n.',
              style: TextStyle(
                fontSize:   13,
                fontWeight: FontWeight.w600,
                color:      Color(0xFF374151),
              ),
              children: [
                TextSpan(
                  text:  ' *',
                  style: TextStyle(color: Colors.red),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: _observacion,
            maxLines:   5,
            style:      const TextStyle(fontSize: 14),
            validator: (valor) {
              if (valor == null || valor.trim().isEmpty) {
                return 'Este campo es obligatorio.';
              }
              return null;
            },
            decoration: InputDecoration(
              hintText:  'Describe la decisiÃ³n y su motivo',
              hintStyle: const TextStyle(
                color:    Color(0xFFADB5BD),
                fontSize: 14,
              ),
              contentPadding: const EdgeInsets.all(12),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide:   const BorderSide(color: Color(0xFFCED4DA)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide:   const BorderSide(
                  color: kBotonColor, width: 1.5,
                ),
              ),
              filled:    true,
              fillColor: Colors.white,
            ),
          ),
          const SizedBox(height: 24),

          Wrap(
            spacing:  10,
            runSpacing: 10,
            children: [
              // Registrar decisiÃ³n (azul)
              ElevatedButton(
                onPressed: () async {
                  if (!_formKey.currentState!.validate()) return;
                  await ArgosDialogo.mostrar(
                    context,
                    titulo:  'OperaciÃ³n completada',
                    mensaje: 'DecisiÃ³n registrada con Ã©xito\n\n'
                        'La decisiÃ³n se registrÃ³ correctamente.',
                    tipo: TipoDialogoArgos.exito,
                  );
                  if (!context.mounted) return;
                
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (_) => EventosPorAtenderScreen(
                        controlador: widget.controlador,
                      ),
                    ),
                    // Deja solo la raÃ­z (_RaizNavegacion) bajo la nueva ruta.
                    (ruta) => ruta.isFirst,
                  );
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
                  'Registrar decisiÃ³n',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),

              // Volver al evento
              OutlinedButton(
                // Regresa a la pantalla anterior en la pila de navegaciÃ³n
                onPressed: () => Navigator.of(context).pop(),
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
                  'Volver al evento',
                  style: TextStyle(fontSize: 13),
                ),
              ),

              // Liberar atenciÃ³n
              OutlinedButton(
                onPressed: () async {
                  await ArgosDialogo.mostrar(
                    context,
                    titulo:  'OperaciÃ³n completada',
                    mensaje: 'AtenciÃ³n liberada con Ã©xito\n\n'
                        'La liberaciÃ³n se completÃ³ correctamente.',
                    tipo: TipoDialogoArgos.exito,
                  );
                  if (!context.mounted) return;
                  // Liberar vuelve a EventosPorAtenderScreen igual que registrar.
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (_) => EventosPorAtenderScreen(
                        controlador: widget.controlador,
                      ),
                    ),
                    (ruta) => ruta.isFirst,
                  );
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFDC2626),
                  side:    const BorderSide(color: Color(0xFFFCA5A5)),
                  backgroundColor: const Color(0xFFFFF1F2),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: const Text(
                  'Liberar atenciÃ³n',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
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
