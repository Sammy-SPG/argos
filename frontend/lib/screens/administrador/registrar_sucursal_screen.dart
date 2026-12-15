import 'dart:convert';

import 'package:frontend/screens/administrador/admin_base_structure.dart';
import 'package:frontend/services/geografia_service.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:http/http.dart' as http;
import 'package:frontend/config/ambiente.dart';
import 'package:material_ui/material_ui.dart';

// Alta de sucursal — administrador global.
class RegistrarSucursalScreen extends StatefulWidget {
  const RegistrarSucursalScreen({super.key, required this.controlador});

  final ControladorSesion controlador;

  @override
  State<RegistrarSucursalScreen> createState() =>
      _RegistrarSucursalScreenState();
}

class _RegistrarSucursalScreenState extends State<RegistrarSucursalScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _calle = TextEditingController();
  final _numero = TextEditingController();
  final _colonia = TextEditingController();
  final _cp = TextEditingController();

  List<EstadoGeo> _estados = [];
  List<MunicipioGeo> _municipios = [];
  EstadoGeo? _estadoSel;
  MunicipioGeo? _municipioSel;

  bool _cargandoGeo = true;
  bool _cargandoMun = false;
  bool _enviando = false;

  late final GeografiaService _geo;

  @override
  void initState() {
    super.initState();
    _geo = GeografiaService(token: widget.controlador.token ?? '');
    _cargarEstados();
  }

  @override
  void dispose() {
    _nombre.dispose();
    _calle.dispose();
    _numero.dispose();
    _colonia.dispose();
    _cp.dispose();
    super.dispose();
  }

  Future<void> _cargarEstados() async {
    final estados = await _geo.listarEstados();
    if (mounted) {
      setState(() {
        _estados = estados;
        _cargandoGeo = false;
      });
    }
  }

  Future<void> _onEstadoCambiado(EstadoGeo? estado) async {
    if (estado == null) return;
    setState(() {
      _estadoSel = estado;
      _municipioSel = null;
      _municipios = [];
      _cargandoMun = true;
    });
    final muns = await _geo.listarMunicipios(estado.id);
    if (mounted) {
      setState(() {
        _municipios = muns;
        _cargandoMun = false;
      });
    }
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    if (_municipioSel == null) {
      await ArgosDialogo.mostrar(
        context,
        titulo: 'Selecciona un municipio',
        mensaje: 'Debes seleccionar el estado y el municipio de la sucursal.',
        tipo: TipoDialogoArgos.error,
      );
      return;
    }

    setState(() => _enviando = true);

    final ok = await ArgosDialogo.mostrarConfirmacion(
      context,
      titulo: '¿Registrar sucursal?',
      mensaje:
          'Se creará la sucursal "${_nombre.text.trim()}" '
          'en ${_municipioSel!.nombre}, ${_estadoSel!.nombre}.',
    );
    if (!mounted || !ok) {
      setState(() => _enviando = false);
      return;
    }

    final token = widget.controlador.token ?? '';
    final cuerpo = jsonEncode({
      'nombre': _nombre.text.trim(),
      'calle': _calle.text.trim(),
      'numero': _numero.text.trim(),
      'colonia': _colonia.text.trim(),
      'cp': _cp.text.trim(),
      'municipioId': _municipioSel!.id,
    });

    late http.Response r;
    try {
      r = await http
          .post(
            Uri.parse('$kApiBaseUrl/sucursales'),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
            body: cuerpo,
          )
          .timeout(const Duration(seconds: 10));
    } catch (_) {
      if (mounted) {
        setState(() => _enviando = false);
        await ArgosDialogo.mostrar(
          context,
          titulo: 'Sin conexión',
          mensaje: 'No se puede conectar con el servidor.',
          tipo: TipoDialogoArgos.error,
        );
      }
      return;
    }

    setState(() => _enviando = false);
    if (!mounted) return;

    if (r.statusCode == 201) {
      await ArgosDialogo.mostrar(
        context,
        titulo: 'Sucursal registrada',
        mensaje:
            'La sucursal "${_nombre.text.trim()}" fue creada correctamente.',
        tipo: TipoDialogoArgos.exito,
      );
      if (mounted) Navigator.of(context).pop();
    } else if (r.statusCode == 409) {
      await ArgosDialogo.mostrar(
        context,
        titulo: 'Nombre duplicado',
        mensaje: 'Ya existe una sucursal con ese nombre.',
        tipo: TipoDialogoArgos.error,
      );
    } else {
      await ArgosDialogo.mostrar(
        context,
        titulo: 'Error del servidor',
        mensaje: 'No se pudo registrar la sucursal (${r.statusCode}).',
        tipo: TipoDialogoArgos.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminBaseStructure(
      controlador: widget.controlador,
      tipo: AdminSidebarTipo.global,
      itemActivoGlobal: 2,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(32, 32, 32, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Registrar sucursal',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Nueva sucursal · Administración global',
              style: TextStyle(fontSize: 13, color: kTextoSecundario),
            ),
            const SizedBox(height: 20),

            if (_cargandoGeo)
              const Center(child: CircularProgressIndicator())
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Datos de la sucursal',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF111827),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Nombre.
                      _Campo(
                        label: 'Nombre de la sucursal',
                        requerido: true,
                        controller: _nombre,
                        hint: 'Ej. Sucursal Norte',
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Obligatorio'
                            : null,
                      ),
                      const SizedBox(height: 14),

                      // Estado → Municipio en cascada.
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _DropdownGeo<EstadoGeo>(
                              label: 'Estado',
                              requerido: true,
                              hint: 'Selecciona un estado',
                              items: _estados,
                              itemLabel: (e) => e.nombre,
                              valor: _estadoSel,
                              onCambiado: _onEstadoCambiado,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _cargandoMun
                                ? const Padding(
                                    padding: EdgeInsets.only(top: 24),
                                    child: Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                  )
                                : _DropdownGeo<MunicipioGeo>(
                                    label: 'Municipio',
                                    requerido: true,
                                    hint: _estadoSel == null
                                        ? 'Primero selecciona estado'
                                        : 'Selecciona un municipio',
                                    items: _municipios,
                                    itemLabel: (m) => m.nombre,
                                    valor: _municipioSel,
                                    onCambiado: (m) =>
                                        setState(() => _municipioSel = m),
                                  ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Dirección.
                      Row(
                        children: [
                          Expanded(
                            child: _Campo(
                              label: 'Calle',
                              requerido: true,
                              controller: _calle,
                              hint: 'Nombre de la calle',
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Obligatorio'
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 16),
                          SizedBox(
                            width: 110,
                            child: _Campo(
                              label: 'Número',
                              requerido: true,
                              controller: _numero,
                              hint: '#100',
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Obligatorio'
                                  : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      Row(
                        children: [
                          Expanded(
                            child: _Campo(
                              label: 'Colonia',
                              requerido: true,
                              controller: _colonia,
                              hint: 'Nombre de la colonia',
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Obligatorio'
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 16),
                          SizedBox(
                            width: 140,
                            child: _Campo(
                              label: 'Código postal',
                              requerido: true,
                              controller: _cp,
                              hint: '5 dígitos',
                              teclado: TextInputType.number,
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'Obligatorio';
                                }
                                if (!RegExp(r'^\d{5}$').hasMatch(v.trim())) {
                                  return '5 dígitos exactos';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      Wrap(
                        spacing: 12,
                        children: [
                          ElevatedButton(
                            onPressed: _enviando ? null : _guardar,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: kBotonColor,
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: kBotonColor.withAlpha(
                                120,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 12,
                              ),
                              elevation: 1,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            child: _enviando
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(
                                    'Registrar sucursal',
                                    style: TextStyle(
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
                            child: const Text(
                              'Cancelar',
                              style: TextStyle(fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// Dropdown genérico para listas de geografía.
class _DropdownGeo<T> extends StatelessWidget {
  const _DropdownGeo({
    required this.label,
    required this.hint,
    required this.items,
    required this.itemLabel,
    required this.onCambiado,
    this.valor,
    this.requerido = false,
  });

  final String label;
  final String hint;
  final List<T> items;
  final String Function(T) itemLabel;
  final T? valor;
  final ValueChanged<T?> onCambiado;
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
        DropdownButtonFormField<T>(
          initialValue: valor,
          hint: Text(
            hint,
            style: const TextStyle(fontSize: 14, color: Color(0xFFADB5BD)),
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
              borderSide: const BorderSide(color: kBotonColor, width: 1.5),
            ),
            filled: true,
            fillColor: Colors.white,
          ),
          items: items
              .map(
                (item) => DropdownMenuItem<T>(
                  value: item,
                  child: Text(
                    itemLabel(item),
                    style: const TextStyle(fontSize: 14),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          onChanged: onCambiado,
        ),
      ],
    );
  }
}

class _Campo extends StatelessWidget {
  const _Campo({
    required this.label,
    required this.controller,
    required this.hint,
    this.requerido = false,
    this.teclado = TextInputType.text,
    this.validator,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final bool requerido;
  final TextInputType teclado;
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
          keyboardType: teclado,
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
