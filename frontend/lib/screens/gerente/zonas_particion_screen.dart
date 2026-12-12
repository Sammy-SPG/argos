
import 'package:frontend/screens/gerente/equipos_zona_screen.dart';
import 'package:frontend/screens/gerente/gerente_base_structure.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

class _DatosZona {
  _DatosZona({
    required this.numero,
    required this.nombre,
    required this.sensores,
    required this.camaras,
  });

  String numero;
  String nombre;
  String sensores;
  String camaras;
}


class ZonasParticionScreen extends StatefulWidget {
  const ZonasParticionScreen({
    super.key,
    required this.controlador,
    required this.nombreParticion,
    required this.numeroCuenta,
    this.numeroZonasInicial,
  });

  final ControladorSesion controlador;
  final String nombreParticion;
  final String numeroCuenta;
  final int? numeroZonasInicial;

  @override
  State<ZonasParticionScreen> createState() => _ZonasParticionScreenState();
}

class _ZonasParticionScreenState extends State<ZonasParticionScreen> {
  // Estado para agregar nueva zona 
  bool _agregandoZona    = false;
  final _formKeyZona     = GlobalKey<FormState>();
  final _ctrlNombreZona  = TextEditingController();
  final _ctrlNumeroZona  = TextEditingController();

  // Estado para edición
  int?  _indiceEditandoZona;
  final _ctrlEditNombre = TextEditingController();
  final _ctrlEditNumero = TextEditingController();

  //  Datos estáticos 
  late final List<_DatosZona> _zonas;

  @override
  void initState() {
    super.initState();
    final n = widget.numeroZonasInicial ?? 0;
    if (n > 0) {
      _zonas = List.generate(
        n,
        (i) => _DatosZona(numero: '', nombre: '', sensores: '0', camaras: '0'),
      );
    } else {
      _zonas = [
        _DatosZona(numero: '03', nombre: 'Acceso principal', sensores: '1', camaras: '2'),
        _DatosZona(numero: '04', nombre: 'Almacén',          sensores: '1', camaras: '0'),
      ];
    }
  }

  @override
  void dispose() {
    _ctrlNombreZona.dispose();
    _ctrlNumeroZona.dispose();
    _ctrlEditNombre.dispose();
    _ctrlEditNumero.dispose();
    super.dispose();
  }

  void _iniciarEdicion(int indice) {
    setState(() {
      _indiceEditandoZona = indice;
      _ctrlEditNombre.text = _zonas[indice].nombre;
      _ctrlEditNumero.text = _zonas[indice].numero;
    });
  }

  Future<void> _guardarEdicion(int indice) async {
    setState(() {
      _zonas[indice].nombre = _ctrlEditNombre.text.trim();
      _zonas[indice].numero = _ctrlEditNumero.text.trim();
      _indiceEditandoZona   = null;
    });
    await ArgosDialogo.mostrar(
      context,
      titulo:  'Zona actualizada',
      mensaje: 'Los cambios fueron guardados correctamente.',
      tipo:    TipoDialogoArgos.exito,
    );
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  void _cancelarEdicion() {
    setState(() => _indiceEditandoZona = null);
    Navigator.of(context).pop();
  }

  Future<void> _guardarNuevaZona() async {
    if (!_formKeyZona.currentState!.validate()) return;
    _ctrlNombreZona.clear();
    _ctrlNumeroZona.clear();
    setState(() => _agregandoZona = false);
    await ArgosDialogo.mostrar(
      context,
      titulo:  'Zona guardada',
      mensaje: 'La zona fue agregada correctamente.',
      tipo:    TipoDialogoArgos.exito,
    );
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return GerenteBaseStructure(
      controlador: widget.controlador,
      itemActivo: 3,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(32, 32, 32, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Título y subtítulo 
            Text(
              'Zonas de ${widget.nombreParticion}',
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Sucursal Centro · Cuenta ${widget.numeroCuenta}',
              style: const TextStyle(fontSize: 13, color: kTextoSecundario),
            ),
            const SizedBox(height: 20),

            //  Banner info
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFBFDBFE)),
              ),
              child: Row(
                children: const [
                  Icon(Icons.info_outline, color: Color(0xFF2563EB), size: 16),
                  SizedBox(width: 10),
                  Text(
                    '2 zonas · 2 sensores · 2 cámaras',
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF1D4ED8),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Botón agregar zona 
            ElevatedButton(
              onPressed: _agregandoZona
                  ? null
                  : () => setState(() => _agregandoZona = true),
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
                '+ Agregar zona',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 20),

            // Tabla de zonas 
            _TarjetaZonas(
              controlador:        widget.controlador,
              zonas:              _zonas,
              agregandoZona:      _agregandoZona,
              formKeyZona:        _formKeyZona,
              ctrlNombreZona:     _ctrlNombreZona,
              ctrlNumeroZona:     _ctrlNumeroZona,
              indiceEditandoZona: _indiceEditandoZona,
              ctrlEditNombre:     _ctrlEditNombre,
              ctrlEditNumero:     _ctrlEditNumero,
              onGuardarNueva:     _guardarNuevaZona,
              onCancelarNueva:    () => setState(() {
                _agregandoZona = false;
                _ctrlNombreZona.clear();
                _ctrlNumeroZona.clear();
              }),
              onIniciarEdicion:   _iniciarEdicion,
              onGuardarEdicion:   _guardarEdicion,
              onCancelarEdicion:  _cancelarEdicion,
            ),
            const SizedBox(height: 16),

            //  Botón volver 
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                '← Volver a particiones',
                style: TextStyle(fontSize: 13, color: kBotonColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

//Zonas
class _TarjetaZonas extends StatelessWidget {
  const _TarjetaZonas({
    required this.controlador,
    required this.zonas,
    required this.agregandoZona,
    required this.formKeyZona,
    required this.ctrlNombreZona,
    required this.ctrlNumeroZona,
    required this.indiceEditandoZona,
    required this.ctrlEditNombre,
    required this.ctrlEditNumero,
    required this.onGuardarNueva,
    required this.onCancelarNueva,
    required this.onIniciarEdicion,
    required this.onGuardarEdicion,
    required this.onCancelarEdicion,
  });

  final ControladorSesion         controlador;
  final List<_DatosZona>          zonas;
  final bool                      agregandoZona;
  final GlobalKey<FormState>      formKeyZona;
  final TextEditingController     ctrlNombreZona;
  final TextEditingController     ctrlNumeroZona;
  final int?                      indiceEditandoZona;
  final TextEditingController     ctrlEditNombre;
  final TextEditingController     ctrlEditNumero;
  final VoidCallback              onGuardarNueva;
  final VoidCallback              onCancelarNueva;
  final void Function(int)        onIniciarEdicion;
  final Future<void> Function(int) onGuardarEdicion;
  final VoidCallback              onCancelarEdicion;

  static InputDecoration _inputDeco(String hint) => InputDecoration(
        hintText: hint,
        hintStyle:
            const TextStyle(color: Color(0xFFADB5BD), fontSize: 13),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        isDense: true,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xFFCED4DA)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: kBotonColor, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Colors.red, width: 1.5),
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
            'Zonas asignadas',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 16),

          // Encabezados
          const Row(
            children: [
              SizedBox(
                width: 48,
                child: Text(
                  'Número',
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
                  'Zona',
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
                flex: 1,
                child: Text(
                  'Sensores',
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
                  'Cámaras',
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

          // Zonas editables
          for (int i = 0; i < zonas.length; i++) ...[
            if (i > 0) const Divider(height: 12),
            if (indiceEditandoZona == i)
              //  Fila en modo edición
              Row(
                children: [
                  SizedBox(
                    width: 48,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: TextFormField(
                        controller: ctrlEditNumero,
                        style: const TextStyle(fontSize: 13),
                        decoration: _inputDeco('Núm.'),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: TextFormField(
                        controller: ctrlEditNombre,
                        style: const TextStyle(fontSize: 13),
                        decoration: _inputDeco('Nombre de la zona'),
                      ),
                    ),
                  ),
                  const Expanded(flex: 2, child: SizedBox()),
                  const Expanded(flex: 1, child: SizedBox()),
                  const Expanded(flex: 1, child: SizedBox()),
                  Expanded(
                    flex: 3,
                    child: Wrap(
                      spacing: 8,
                      children: [
                        ElevatedButton(
                          onPressed: () => onGuardarEdicion(i),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kBotonColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6,
                            ),
                            elevation: 1,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          child: const Text('Guardar',
                              style: TextStyle(fontSize: 12)),
                        ),
                        OutlinedButton(
                          onPressed: onCancelarEdicion,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF374151),
                            side: const BorderSide(color: Color(0xFFD1D5DB)),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          child: const Text('Cancelar',
                              style: TextStyle(fontSize: 12)),
                        ),
                      ],
                    ),
                  ),
                ],
              )
            else
              _FilaZona(
                numero:    zonas[i].numero,
                nombreZona: zonas[i].nombre,
                estadoWidget: const BadgeVerde(texto: 'Activo'),
                sensores:  zonas[i].sensores,
                camaras:   zonas[i].camaras,
                onVerEquipos: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => EquiposZonaScreen(
                      controlador: controlador,
                      numeroZona:  zonas[i].numero,
                      nombreZona:  zonas[i].nombre,
                      estadoZona:  'Activa',
                    ),
                  ),
                ),
                onEditar: () => onIniciarEdicion(i),
              ),
          ],

          // Fila de agregar nueva zona 
          if (agregandoZona) ...[
            const Divider(height: 12),
            Form(
              key: formKeyZona,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 80,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: TextFormField(
                        controller: ctrlNumeroZona,
                        style: const TextStyle(fontSize: 13),
                        decoration: _inputDeco('Número *'),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Obligatorio'
                            : null,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: TextFormField(
                        controller: ctrlNombreZona,
                        style: const TextStyle(fontSize: 13),
                        decoration: _inputDeco('Nombre de la zona *'),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Obligatorio'
                            : null,
                      ),
                    ),
                  ),
                  const Expanded(flex: 2, child: SizedBox()),
                  const Expanded(flex: 1, child: SizedBox()),
                  const Expanded(flex: 1, child: SizedBox()),
                  Expanded(
                    flex: 3,
                    child: Wrap(
                      spacing: 8,
                      children: [
                        ElevatedButton(
                          onPressed: onGuardarNueva,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kBotonColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6,
                            ),
                            elevation: 1,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          child: const Text('Guardar',
                              style: TextStyle(fontSize: 12)),
                        ),
                        OutlinedButton(
                          onPressed: onCancelarNueva,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF374151),
                            side: const BorderSide(color: Color(0xFFD1D5DB)),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          child: const Text('Cancelar',
                              style: TextStyle(fontSize: 12)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Fila de la tabla de zonas.
class _FilaZona extends StatelessWidget {
  const _FilaZona({
    required this.numero,
    required this.nombreZona,
    required this.estadoWidget,
    required this.sensores,
    required this.camaras,
    required this.onVerEquipos,
    required this.onEditar,
  });

  final String numero;
  final String nombreZona;
  final Widget estadoWidget;
  final String sensores;
  final String camaras;
  final VoidCallback onVerEquipos;
  final VoidCallback onEditar;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 48,
          child: Text(
            numero,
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
            nombreZona,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Color(0xFF111827),
            ),
          ),
        ),
        Expanded(flex: 2, child: Align(alignment: Alignment.centerLeft, child: estadoWidget)),
        Expanded(
          flex: 1,
          child: Text(
            sensores,
            style: const TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
        ),
        Expanded(
          flex: 1,
          child: Text(
            camaras,
            style: const TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
        ),
        Expanded(
          flex: 3,
          child: Wrap(
            spacing: 8,
            children: [
              OutlinedButton(
                onPressed: onVerEquipos,
                style: OutlinedButton.styleFrom(
                  foregroundColor: kBotonColor,
                  side: const BorderSide(color: Color(0xFFBFDBFE)),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: const Text(
                  'Ver equipos',
                  style: TextStyle(fontSize: 12),
                ),
              ),
              OutlinedButton(
                onPressed: onEditar,
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF374151),
                  side: const BorderSide(color: Color(0xFFD1D5DB)),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: const Text(
                  'Editar',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
