import 'dart:convert';

import 'package:frontend/screens/administrador/admin_base_structure.dart';
import 'package:frontend/services/gerente/operador_service.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:http/http.dart' as http;
import 'package:frontend/config/ambiente.dart';
import 'package:material_ui/material_ui.dart';

// â”€â”€â”€ Modelo ligero de sucursal para el dropdown â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _SucursalItem {
  const _SucursalItem({required this.id, required this.nombre});
  final int id;
  final String nombre;
}

// Carga la lista de sucursales desde GET /sucursales.
Future<List<_SucursalItem>> _cargarSucursales(String token) async {
  try {
    final r = await http
        .get(
          Uri.parse('$kApiBaseUrl/sucursales'),
          headers: {'Authorization': 'Bearer $token'},
        )
        .timeout(const Duration(seconds: 8));
    if (r.statusCode == 200) {
      final lista = jsonDecode(r.body) as List<dynamic>;
      return lista.map((e) {
        final m = e as Map<String, dynamic>;
        return _SucursalItem(id: m['id'] as int, nombre: m['nombre'] as String);
      }).toList();
    }
  } catch (_) {}
  return [];
}

// â”€â”€â”€ Pantalla: Registrar operador â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class RegistrarOperadorAdminScreen extends StatefulWidget {
  const RegistrarOperadorAdminScreen({super.key, required this.controlador});
  final ControladorSesion controlador;

  @override
  State<RegistrarOperadorAdminScreen> createState() =>
      _RegistrarOperadorAdminScreenState();
}

class _RegistrarOperadorAdminScreenState
    extends State<RegistrarOperadorAdminScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _apellido = TextEditingController();
  final _numeroControl = TextEditingController();
  final _contrasena = TextEditingController();
  _SucursalItem? _sucursalSel;
  List<_SucursalItem> _sucursales = [];
  bool _cargando = true;
  bool _enviando = false;

  @override
  void initState() {
    super.initState();
    _cargarSucursales(widget.controlador.token ?? '').then((lista) {
      if (mounted) {
        setState(() {
          _sucursales = lista;
          _cargando = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _nombre.dispose();
    _apellido.dispose();
    _numeroControl.dispose();
    _contrasena.dispose();
    super.dispose();
  }

  Future<void> _registrar() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await ArgosDialogo.mostrarConfirmacion(
      context,
      titulo: 'Â¿Registrar operador?',
      mensaje:
          'Se crearÃ¡ la cuenta para '
          '${_nombre.text.trim()} ${_apellido.text.trim()}.',
    );
    if (!mounted || !ok) return;
    setState(() => _enviando = true);

    final servicio = OperadorService(token: widget.controlador.token ?? '');
    String? error;
    try {
      await servicio.crear(
        nombre: _nombre.text,
        apellido: _apellido.text,
        numeroControl: _numeroControl.text,
        contrasena: _contrasena.text,
        sucursalId: _sucursalSel?.id,
      );
    } on ApiException catch (e) {
      error = e.mensaje;
    } catch (_) {
      error = 'OcurriÃ³ un error inesperado.';
    }

    setState(() => _enviando = false);
    if (!mounted) return;

    if (error == null) {
      await ArgosDialogo.mostrar(
        context,
        titulo: 'Operador registrado',
        mensaje: 'La cuenta fue creada correctamente.',
        tipo: TipoDialogoArgos.exito,
      );
      if (mounted) Navigator.of(context).pop();
    } else {
      await ArgosDialogo.mostrar(
        context,
        titulo: 'No se pudo registrar',
        mensaje: error,
        tipo: TipoDialogoArgos.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminBaseStructure(
      controlador: widget.controlador,
      tipo: AdminSidebarTipo.global,
      itemActivoGlobal: 1,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(32, 32, 32, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Registrar operador',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Nueva cuenta de operador Â· AdministraciÃ³n global',
              style: TextStyle(fontSize: 13, color: kTextoSecundario),
            ),
            const SizedBox(height: 20),
            if (_cargando)
              const Center(child: CircularProgressIndicator())
            else
              _FormularioUsuario(
                formKey: _formKey,
                nombre: _nombre,
                apellido: _apellido,
                numeroControl: _numeroControl,
                contrasena: _contrasena,
                sucursales: _sucursales,
                sucursalSel: _sucursalSel,
                sucursalRequerida: false,
                enviando: _enviando,
                etiquetaBoton: 'Registrar operador',
                onSucursalCambiada: (s) => setState(() => _sucursalSel = s),
                onGuardar: _registrar,
              ),
          ],
        ),
      ),
    );
  }
}

// â”€â”€â”€ Pantalla: Registrar gerente â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class RegistrarGerenteAdminScreen extends StatefulWidget {
  const RegistrarGerenteAdminScreen({super.key, required this.controlador});
  final ControladorSesion controlador;

  @override
  State<RegistrarGerenteAdminScreen> createState() =>
      _RegistrarGerenteAdminScreenState();
}

class _RegistrarGerenteAdminScreenState
    extends State<RegistrarGerenteAdminScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _apellido = TextEditingController();
  final _numeroControl = TextEditingController();
  final _contrasena = TextEditingController();
  _SucursalItem? _sucursalSel;
  List<_SucursalItem> _sucursales = [];
  bool _cargando = true;
  bool _enviando = false;

  @override
  void initState() {
    super.initState();
    _cargarSucursales(widget.controlador.token ?? '').then((lista) {
      if (mounted) {
        setState(() {
          _sucursales = lista;
          _cargando = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _nombre.dispose();
    _apellido.dispose();
    _numeroControl.dispose();
    _contrasena.dispose();
    super.dispose();
  }

  Future<void> _registrar() async {
    if (!_formKey.currentState!.validate()) return;
    if (_sucursalSel == null) {
      await ArgosDialogo.mostrar(
        context,
        titulo: 'Sucursal requerida',
        mensaje: 'Debes asignar una sucursal al gerente.',
        tipo: TipoDialogoArgos.error,
      );
      return;
    }
    final ok = await ArgosDialogo.mostrarConfirmacion(
      context,
      titulo: 'Â¿Registrar gerente?',
      mensaje:
          'Se crearÃ¡ la cuenta para '
          '${_nombre.text.trim()} ${_apellido.text.trim()} '
          'en ${_sucursalSel!.nombre}.',
    );
    if (!mounted || !ok) return;
    setState(() => _enviando = true);

    final token = widget.controlador.token ?? '';
    final cuerpo = jsonEncode({
      'nombre': _nombre.text.trim(),
      'apellido': _apellido.text.trim(),
      'numeroControl': _numeroControl.text.trim(),
      'contrasena': _contrasena.text,
      'sucursalId': _sucursalSel!.id,
    });

    String? error;
    try {
      final r = await http
          .post(
            Uri.parse('$kApiBaseUrl/usuarios/gerentes'),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
            body: cuerpo,
          )
          .timeout(const Duration(seconds: 10));
      if (r.statusCode == 409) {
        error = 'Ya existe una cuenta con ese nÃºmero de control.';
      } else if (r.statusCode == 403) {
        error = 'No tienes permiso para registrar gerentes.';
      } else if (r.statusCode != 201) {
        error = 'Error del servidor (${r.statusCode}).';
      }
    } catch (_) {
      error = 'No se puede conectar con el servidor.';
    }

    setState(() => _enviando = false);
    if (!mounted) return;

    if (error == null) {
      await ArgosDialogo.mostrar(
        context,
        titulo: 'Gerente registrado',
        mensaje: 'La cuenta fue creada correctamente.',
        tipo: TipoDialogoArgos.exito,
      );
      if (mounted) Navigator.of(context).pop();
    } else {
      await ArgosDialogo.mostrar(
        context,
        titulo: 'No se pudo registrar',
        mensaje: error,
        tipo: TipoDialogoArgos.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminBaseStructure(
      controlador: widget.controlador,
      tipo: AdminSidebarTipo.global,
      itemActivoGlobal: 1,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(32, 32, 32, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Registrar gerente',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Nueva cuenta de gerente Â· AdministraciÃ³n global',
              style: TextStyle(fontSize: 13, color: kTextoSecundario),
            ),
            const SizedBox(height: 20),
            if (_cargando)
              const Center(child: CircularProgressIndicator())
            else
              _FormularioUsuario(
                formKey: _formKey,
                nombre: _nombre,
                apellido: _apellido,
                numeroControl: _numeroControl,
                contrasena: _contrasena,
                sucursales: _sucursales,
                sucursalSel: _sucursalSel,
                sucursalRequerida: true,
                enviando: _enviando,
                etiquetaBoton: 'Registrar gerente',
                onSucursalCambiada: (s) => setState(() => _sucursalSel = s),
                onGuardar: _registrar,
              ),
          ],
        ),
      ),
    );
  }
}

// â”€â”€â”€ Formulario compartido â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _FormularioUsuario extends StatelessWidget {
  const _FormularioUsuario({
    required this.formKey,
    required this.nombre,
    required this.apellido,
    required this.numeroControl,
    required this.contrasena,
    required this.sucursales,
    required this.sucursalSel,
    required this.sucursalRequerida,
    required this.enviando,
    required this.etiquetaBoton,
    required this.onSucursalCambiada,
    required this.onGuardar,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController nombre;
  final TextEditingController apellido;
  final TextEditingController numeroControl;
  final TextEditingController contrasena;
  final List<_SucursalItem> sucursales;
  final _SucursalItem? sucursalSel;
  final bool sucursalRequerida;
  final bool enviando;
  final String etiquetaBoton;
  final ValueChanged<_SucursalItem?> onSucursalCambiada;
  final VoidCallback onGuardar;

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
            const Text(
              'Datos del usuario',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: _Campo(
                    label: 'Nombre',
                    requerido: true,
                    controller: nombre,
                    hint: 'Nombre',
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Obligatorio' : null,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _Campo(
                    label: 'Apellido',
                    requerido: true,
                    controller: apellido,
                    hint: 'Apellido',
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Obligatorio' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            _Campo(
              label: 'NÃºmero de control',
              requerido: true,
              controller: numeroControl,
              hint: 'Identificador Ãºnico',
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Obligatorio' : null,
            ),
            const SizedBox(height: 14),

            _Campo(
              label: 'ContraseÃ±a',
              requerido: true,
              controller: contrasena,
              hint: 'MÃ­nimo 8 caracteres',
              ocultar: true,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Obligatorio';
                if (v.trim().length < 8) return 'MÃ­nimo 8 caracteres';
                return null;
              },
            ),
            const SizedBox(height: 14),

            // Dropdown de sucursales reales.
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    text: sucursalRequerida
                        ? 'Sucursal (obligatoria)'
                        : 'Sucursal (opcional)',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF374151),
                    ),
                    children: sucursalRequerida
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
                DropdownButtonFormField<_SucursalItem>(
                  initialValue: sucursalSel,
                  hint: Text(
                    sucursales.isEmpty
                        ? 'No hay sucursales registradas'
                        : 'Selecciona una sucursal',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFFADB5BD),
                    ),
                  ),
                  isExpanded: true,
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
                      borderSide: const BorderSide(
                        color: kBotonColor,
                        width: 1.5,
                      ),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  items: sucursales
                      .map(
                        (s) => DropdownMenuItem<_SucursalItem>(
                          value: s,
                          child: Text(
                            s.nombre,
                            style: const TextStyle(fontSize: 14),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: onSucursalCambiada,
                ),
              ],
            ),
            const SizedBox(height: 24),

            Wrap(
              spacing: 12,
              children: [
                ElevatedButton(
                  onPressed: enviando ? null : onGuardar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kBotonColor,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: kBotonColor.withAlpha(120),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    elevation: 1,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: enviando
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          etiquetaBoton,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: TextButton.styleFrom(
                    foregroundColor: kTextoSecundario,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  child: const Text('Cancelar', style: TextStyle(fontSize: 13)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Campo extends StatelessWidget {
  const _Campo({
    required this.label,
    required this.controller,
    required this.hint,
    this.requerido = false,
    this.ocultar = false,
    this.validator,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final bool requerido;
  final bool ocultar;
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
          obscureText: ocultar,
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
          ),
        ),
      ],
    );
  }
}
