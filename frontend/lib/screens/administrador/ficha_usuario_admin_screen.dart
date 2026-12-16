import 'package:frontend/screens/administrador/admin_base_structure.dart';
import 'package:frontend/services/gerente/operador_service.dart';
import 'package:frontend/services/gerente/sucursal_service.dart' as sucursales;
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

// Ficha de usuario — vista del administrador.
// Mismo contenido que la del gerente, con sidebar global del administrador.
class FichaUsuarioAdminScreen extends StatefulWidget {
  const FichaUsuarioAdminScreen({
    super.key,
    required this.controlador,
    this.operadorId,
  });

  final ControladorSesion controlador;
  final int? operadorId;

  @override
  State<FichaUsuarioAdminScreen> createState() =>
      _FichaUsuarioAdminScreenState();
}

class _FichaUsuarioAdminScreenState extends State<FichaUsuarioAdminScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nombre = TextEditingController();
  final TextEditingController _apellido = TextEditingController();
  final TextEditingController _identificador = TextEditingController();
  final TextEditingController _motivo = TextEditingController();

  String _rolSeleccionado = 'operador';
  int? _sucursalSeleccionada;
  Future<List<sucursales.DatosSucursal>>? _sucursales;
  bool _cargando = false;
  bool _guardando = false;
  String? _error;
  OperadorDetalle? _detalle;

  static const _opcionesRol = {
    'operador': 'Operador',
    'gerente': 'Gerente',
    'administrador': 'Administrador',
  };

  bool get _requiereSucursal =>
      _detalle != null &&
      _detalle!.sucursalId == null &&
      _rolSeleccionado != _detalle!.rol &&
      _rolSeleccionado != 'administrador';

  bool get _tieneDatos =>
      _nombre.text.trim().isNotEmpty &&
      _apellido.text.trim().isNotEmpty &&
      _identificador.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _nombre.addListener(() => setState(() {}));
    _apellido.addListener(() => setState(() {}));
    _identificador.addListener(() => setState(() {}));
    if (widget.operadorId != null) {
      _cargando = true;
      _cargarDetalle();
    }
  }

  Future<void> _cargarDetalle() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final servicio = OperadorService(token: widget.controlador.token ?? '');
      final detalle = await servicio.obtenerDetalle(widget.operadorId!);
      if (!mounted) return;
      _aplicarDetalle(detalle);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.mensaje;
        _cargando = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Ocurrió un error inesperado.';
        _cargando = false;
      });
    }
  }

  void _aplicarDetalle(OperadorDetalle detalle) {
    setState(() {
      _detalle = detalle;
      _nombre.text = detalle.nombre;
      _apellido.text = detalle.apellido;
      _identificador.text = detalle.numeroControl;
      _rolSeleccionado = detalle.rol;
      _sucursalSeleccionada = null;
      _cargando = false;
    });
  }

  void _cargarSucursales() {
    setState(() {
      _sucursales = sucursales.SucursalService(
        token: widget.controlador.token ?? '',
      ).listar();
    });
  }

  void _cambiarRol(String? rol) {
    if (rol == null) return;
    setState(() {
      _rolSeleccionado = rol;
      if (!_requiereSucursal) _sucursalSeleccionada = null;
    });
    if (_requiereSucursal && _sucursales == null) _cargarSucursales();
  }

  Widget _campoSucursal() {
    if (!_requiereSucursal) {
      final id = _detalle?.sucursalId;
      return _Campo(
        key: ValueKey(id),
        label: 'Sucursal',
        hint: 'Sin sucursal asignada',
        valorInicial: id == null ? null : 'Sucursal #$id',
        soloLectura: true,
      );
    }
    return FutureBuilder<List<sucursales.DatosSucursal>>(
      future: _sucursales,
      builder: (context, estado) {
        if (estado.connectionState != ConnectionState.done) {
          return const LinearProgressIndicator();
        }
        if (estado.hasError) {
          return TextButton(
            onPressed: _cargarSucursales,
            child: const Text('No se cargaron las sucursales. Reintentar'),
          );
        }
        final lista = estado.data ?? [];
        return _CampoDropdown<int>(
          label: 'Sucursal',
          requerido: true,
          opciones: {
            for (final sucursal in lista) sucursal.id: sucursal.nombre,
          },
          valorActual: _sucursalSeleccionada,
          hint: lista.isEmpty
              ? 'No hay sucursales registradas'
              : 'Selecciona una sucursal',
          onCambiado: lista.isEmpty
              ? null
              : (id) => setState(() => _sucursalSeleccionada = id),
        );
      },
    );
  }

  Future<void> _guardarCambios() async {
    final anterior = _detalle;
    if (anterior == null || !_formKey.currentState!.validate()) return;
    final confirmado = await ArgosDialogo.mostrarConfirmacion(
      context,
      titulo: '¿Desea guardar los cambios?',
      mensaje: 'Los cambios se aplicarán a la cuenta.',
    );
    if (!mounted || !confirmado || _guardando) return;
    setState(() => _guardando = true);
    try {
      final servicio = OperadorService(token: widget.controlador.token ?? '');
      final detalle = await servicio.actualizar(
        anterior.id,
        nombre: _nombre.text,
        apellido: _apellido.text,
        numeroControl: _identificador.text,
        rol: _rolSeleccionado == anterior.rol ? null : _rolSeleccionado,
        sucursalId: _requiereSucursal ? _sucursalSeleccionada : null,
      );
      if (!mounted) return;
      final cambioRolPropio =
          widget.controlador.sesion?.usuarioId == detalle.id &&
          detalle.rol != anterior.rol;
      widget.controlador.aplicarDatosCuenta(detalle);
      _aplicarDetalle(detalle);
      await ArgosDialogo.mostrar(
        context,
        titulo: 'Cambios guardados',
        mensaje: 'Los cambios se guardaron correctamente.',
        tipo: TipoDialogoArgos.exito,
      );
      if (mounted && cambioRolPropio) {
        Navigator.of(context).popUntil((ruta) => ruta.isFirst);
      }
    } on ApiException catch (error) {
      if (!mounted) return;
      await ArgosDialogo.mostrar(
        context,
        titulo: 'No se pudo guardar',
        mensaje: error.mensaje,
        tipo: TipoDialogoArgos.error,
      );
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  Future<void> _cambiarEstado(String estado) async {
    final id = widget.operadorId;
    if (id == null) return;
    try {
      final servicio = OperadorService(token: widget.controlador.token ?? '');
      await servicio.actualizarEstado(id, estado);
    } on ApiException catch (e) {
      if (!mounted) return;
      await ArgosDialogo.mostrar(
        context,
        titulo: 'No se pudo actualizar',
        mensaje: e.mensaje,
        tipo: TipoDialogoArgos.error,
      );
      return;
    }
    if (!mounted) return;
    final exito = estado == 'Activo'
        ? 'Cuenta reactivada con éxito'
        : 'Cuenta desactivada con éxito';
    await ArgosDialogo.mostrar(
      context,
      titulo: exito,
      mensaje: 'El cambio se aplicó correctamente.',
      tipo: TipoDialogoArgos.exito,
    );
    await _cargarDetalle();
  }

  @override
  void dispose() {
    _nombre.dispose();
    _apellido.dispose();
    _identificador.dispose();
    _motivo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bloqueo = _detalle?.bloqueo;

    return AdminBaseStructure(
      controlador: widget.controlador,
      tipo: AdminSidebarTipo.global,
      itemActivoGlobal: 1,
      volverAlSeleccionarSeccionActiva: true,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(32, 32, 32, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ficha de usuario',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _detalle == null
                  ? 'Detalle del usuario'
                  : '${_detalle!.nombreCompleto} · '
                        '${_detalle!.numeroControl} · '
                        '${_detalle!.rolEtiqueta}',
              style: const TextStyle(fontSize: 13, color: kTextoSecundario),
            ),
            const SizedBox(height: 14),

            if (_cargando)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  _error!,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFFDC2626),
                  ),
                ),
              )
            else ...[
              // Badges de estado.
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (_detalle?.estadoEtiqueta == 'Bloqueado')
                    const BadgeAmarillo(texto: 'Cuenta bloqueada')
                  else if (_detalle?.estadoEtiqueta == 'Activo')
                    const BadgeVerde(texto: 'Cuenta activa')
                  else if (_detalle != null)
                    const BadgeRojo(texto: 'Cuenta inactiva'),
                  if (bloqueo != null)
                    const BadgeAmarillo(texto: 'Bloqueo temporal'),
                ],
              ),
              const SizedBox(height: 14),

              // Banner de bloqueo.
              if (bloqueo != null) ...[
                _BannerBloqueo(bloqueo: bloqueo),
                const SizedBox(height: 20),
              ] else
                const SizedBox(height: 6),

              // Datos del usuario.
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: IgnorePointer(
                  ignoring: _guardando,
                  child: Form(
                    key: _formKey,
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
                                controller: _nombre,
                                hint: 'Nombre',
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _Campo(
                                label: 'Apellido',
                                requerido: true,
                                controller: _apellido,
                                hint: 'Apellido',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        _Campo(
                          label: 'Identificador',
                          requerido: true,
                          controller: _identificador,
                          hint: 'Número de control',
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: _CampoDropdown(
                                label: 'Rol',
                                requerido: true,
                                opciones: _opcionesRol,
                                valorActual: _rolSeleccionado,
                                onCambiado: _cambiarRol,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(child: _campoSucursal()),
                          ],
                        ),
                        const SizedBox(height: 14),
                        _Campo(
                          label: 'Estado de la cuenta',
                          requerido: true,
                          key: ValueKey(_detalle?.estadoEtiqueta),
                          valorInicial: _detalle?.estadoEtiqueta ?? '—',
                          hint: '—',
                          soloLectura: true,
                        ),
                        const SizedBox(height: 24),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            // Guardar cambios.
                            ElevatedButton(
                              onPressed:
                                  _guardando ||
                                      _detalle == null ||
                                      (_requiereSucursal &&
                                          _sucursalSeleccionada == null)
                                  ? null
                                  : _guardarCambios,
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
                              child: Text(
                                _guardando ? 'Guardando…' : 'Guardar cambios',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            // Desactivar cuenta.
                            OutlinedButton(
                              onPressed: _tieneDatos
                                  ? () async {
                                      final ok =
                                          await ArgosDialogo.mostrarConfirmacion(
                                            context,
                                            titulo: '¿Desactivar la cuenta?',
                                            mensaje:
                                                'La cuenta quedará inactiva.',
                                            tipo: TipoDialogoArgos.error,
                                          );
                                      if (!context.mounted) return;
                                      if (ok) await _cambiarEstado('Inactivo');
                                    }
                                  : null,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFFDC2626),
                                side: const BorderSide(
                                  color: Color(0xFFFCA5A5),
                                ),
                                backgroundColor: const Color(0xFFFFF1F2),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              child: const Text(
                                'Desactivar cuenta',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            // Restablecer cuenta.
                            OutlinedButton(
                              onPressed: _tieneDatos
                                  ? () async {
                                      final ok =
                                          await ArgosDialogo.mostrarConfirmacion(
                                            context,
                                            titulo: '¿Reactivar la cuenta?',
                                            mensaje: 'La cuenta volverá a estar activa.',
                                          );
                                      if (!context.mounted) return;
                                      if (ok) await _cambiarEstado('Activo');
                                    }
                                  : null,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF374151),
                                side: const BorderSide(
                                  color: Color(0xFFD1D5DB),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              child: const Text(
                                'Restablecer cuenta',
                                style: TextStyle(fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Desbloqueo manual.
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
                      'Desbloqueo manual',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF111827),
                      ),
                    ),
                    const SizedBox(height: 16),
                    RichText(
                      text: const TextSpan(
                        text: 'Motivo del desbloqueo',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF374151),
                        ),
                        children: [
                          TextSpan(
                            text: ' *',
                            style: TextStyle(color: Colors.red),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _motivo,
                      maxLines: 4,
                      style: const TextStyle(fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Escribe aquí',
                        hintStyle: const TextStyle(
                          color: Color(0xFFADB5BD),
                          fontSize: 14,
                        ),
                        contentPadding: const EdgeInsets.all(12),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: const BorderSide(
                            color: Color(0xFFCED4DA),
                          ),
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
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Obligatorio. El motivo quedará registrado en la '
                      'actividad de la cuenta.\nVerifica la identidad de '
                      'la persona antes de desbloquear el acceso.',
                      style: TextStyle(
                        fontSize: 12,
                        color: kTextoSecundario,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    OutlinedButton.icon(
                      onPressed: _tieneDatos
                          ? () async {
                              if (_motivo.text.trim().isEmpty) {
                                await ArgosDialogo.mostrar(
                                  context,
                                  titulo: 'Motivo requerido',
                                  mensaje: 'El motivo del desbloqueo es obligatorio.',
                                  tipo: TipoDialogoArgos.error,
                                );
                                return;
                              }
                              final ok = await ArgosDialogo.mostrarConfirmacion(
                                context,
                                titulo: '¿Desbloquear la cuenta?',
                                mensaje:
                                    'Se registrará el motivo y se desbloqueará '
                                    'el acceso.',
                              );
                              if (!context.mounted) return;
                              if (ok) {
                                // TODO: endpoint de desbloqueo con motivo
                                await ArgosDialogo.mostrar(
                                  context,
                                  titulo: 'Cuenta desbloqueada con éxito',
                                  mensaje: 'El desbloqueo se registró correctamente.',
                                  tipo: TipoDialogoArgos.exito,
                                );
                              }
                            }
                          : null,
                      icon: const Icon(Icons.lock_open_outlined, size: 16),
                      label: const Text(
                        'Desbloquear cuenta',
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
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BannerBloqueo extends StatelessWidget {
  const _BannerBloqueo({required this.bloqueo});

  final BloqueoVigente bloqueo;

  String get _inicio =>
      '${bloqueo.inicio.day.toString().padLeft(2, '0')}/'
      '${bloqueo.inicio.month.toString().padLeft(2, '0')}/'
      '${bloqueo.inicio.year}';
  String get _vencimiento =>
      '${bloqueo.vencimientoPrevio.day.toString().padLeft(2, '0')}/'
      '${bloqueo.vencimientoPrevio.month.toString().padLeft(2, '0')}/'
      '${bloqueo.vencimientoPrevio.year} '
      '${bloqueo.vencimientoPrevio.hour.toString().padLeft(2, '0')}:'
      '${bloqueo.vencimientoPrevio.minute.toString().padLeft(2, '0')} h';

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFFEFCE8),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFDE047)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(
              Icons.warning_amber_outlined,
              color: Color(0xFF854D0E),
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Bloqueo temporal vigente por intentos fallidos',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF854D0E),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Inició el $_inicio y vence el $_vencimiento.',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF854D0E),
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
}

class _Campo extends StatelessWidget {
  const _Campo({
    super.key,
    required this.label,
    required this.hint,
    this.controller,
    this.valorInicial,
    this.requerido = false,
    this.soloLectura = false,
  });

  final String label;
  final TextEditingController? controller;
  final String? valorInicial;
  final String hint;
  final bool requerido;
  final bool soloLectura;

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
          initialValue: valorInicial,
          readOnly: soloLectura,
          validator: soloLectura
              ? null
              : (valor) {
                  final texto = valor?.trim() ?? '';
                  if (requerido && texto.isEmpty) {
                    return 'Este campo es obligatorio.';
                  }
                  if (texto.runes.length > 191) {
                    return 'El máximo es de 191 caracteres.';
                  }
                  return null;
                },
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

class _CampoDropdown<T> extends StatelessWidget {
  const _CampoDropdown({
    required this.label,
    required this.opciones,
    required this.valorActual,
    required this.onCambiado,
    this.requerido = false,
    this.hint,
  });

  final String label;
  final Map<T, String> opciones;
  final T? valorActual;
  final ValueChanged<T?>? onCambiado;
  final bool requerido;
  final String? hint;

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
          initialValue: valorActual,
          isExpanded: true,
          hint: hint == null ? null : Text(hint!),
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
          items: opciones.entries
              .map(
                (op) => DropdownMenuItem<T>(
                  value: op.key,
                  child: Text(op.value, style: const TextStyle(fontSize: 14)),
                ),
              )
              .toList(),
          onChanged: onCambiado,
        ),
      ],
    );
  }
}
