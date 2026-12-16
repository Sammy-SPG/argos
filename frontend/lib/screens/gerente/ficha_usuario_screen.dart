import 'package:frontend/screens/gerente/gerente_base_structure.dart';
import 'package:frontend/services/gerente/operador_service.dart';
import 'package:frontend/services/gerente/sucursal_service.dart' as svc;
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/state/gerente/controlador_operadores.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

// Ficha de usuario: consulta y edición del detalle, o registro de operador.
class FichaUsuarioScreen extends StatefulWidget {
  const FichaUsuarioScreen({
    super.key,
    required this.controlador,
    this.modoRegistro = false,
    this.operadorId,
  });

  final ControladorSesion controlador;

  // true: formulario de registro de un operador nuevo.
  // false: ficha del usuario indicado por operadorId.
  final bool modoRegistro;
  final int? operadorId;

  @override
  State<FichaUsuarioScreen> createState() => _FichaUsuarioScreenState();
}

class _FichaUsuarioScreenState extends State<FichaUsuarioScreen> {
  final TextEditingController _nombre = TextEditingController();
  final TextEditingController _apellido = TextEditingController();
  final TextEditingController _identificador = TextEditingController();
  final TextEditingController _contrasena = TextEditingController();
  final TextEditingController _motivo = TextEditingController();

  bool _cargando = false;
  bool _guardando = false;
  String? _error;
  OperadorDetalle? _detalle;

  // Nombre real de la sucursal, cargado con GET /sucursales/:id.
  String _nombreSucursal = 'Sucursal asignada';

  bool get _tieneDatosSeleccionados =>
      !widget.modoRegistro &&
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
    } else {
      _cargarNombreSucursal();
    }
  }

  // Carga la ficha real con GET /usuarios/:id.
  Future<void> _cargarDetalle() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final servicio = OperadorService(token: widget.controlador.token ?? '');
      final detalle = await servicio.obtenerDetalle(widget.operadorId!);
      if (!mounted) return;
      setState(() {
        _detalle = detalle;
        _nombre.text = detalle.nombre;
        _apellido.text = detalle.apellido;
        _identificador.text = detalle.numeroControl;
        _cargando = false;
      });
      // El nombre de la sucursal usa el sucursalId que trae la ficha.
      await _cargarNombreSucursal();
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

  // Carga el nombre de la sucursal del operador o de la sesión.
  Future<void> _cargarNombreSucursal() async {
    final sesion = widget.controlador.sesion;
    final idSucursal = _detalle?.sucursalId ?? sesion?.sucursalId;
    if (idSucursal == null) return;

    try {
      final servicio = svc.SucursalService(
        token: widget.controlador.token ?? '',
      );
      final sucursal = await servicio.obtener(idSucursal);
      if (!mounted) return;
      setState(() {
        _nombreSucursal = sucursal.nombre;
      });
    } catch (_) {
      // Sin nombre disponible se conserva la etiqueta genérica.
    }
  }

  Future<void> _guardarCambios() async {
    final detalle = _detalle;
    if (detalle == null || _guardando) return;
    setState(() => _guardando = true);
    try {
      final servicio = OperadorService(token: widget.controlador.token ?? '');
      final actualizado = await servicio.actualizar(
        detalle.id,
        nombre: _nombre.text,
        apellido: _apellido.text,
        numeroControl: _identificador.text,
      );
      if (!mounted) return;
      setState(() {
        _detalle = actualizado;
        _nombre.text = actualizado.nombre;
        _apellido.text = actualizado.apellido;
        _identificador.text = actualizado.numeroControl;
      });
      await ArgosDialogo.mostrar(
        context,
        titulo: 'Cambios guardados',
        mensaje: 'Los cambios se guardaron correctamente.',
        tipo: TipoDialogoArgos.exito,
      );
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

  // Cambia el estado de la cuenta del operador cargado.
  Future<void> _cambiarEstadoCuenta({
    required String estado,
    required String tituloExito,
    required String mensajeExito,
  }) async {
    final id = widget.operadorId;
    if (id == null) return;
    try {
      final servicio = OperadorService(token: widget.controlador.token ?? '');
      await servicio.actualizarEstado(id, estado);
    } on ApiException catch (e) {
      if (!mounted) return;
      await ArgosDialogo.mostrar(
        context,
        titulo: 'No se pudo actualizar la cuenta',
        mensaje: e.mensaje,
        tipo: TipoDialogoArgos.error,
      );
      return;
    }
    if (!mounted) return;
    await ArgosDialogo.mostrar(
      context,
      titulo: tituloExito,
      mensaje: mensajeExito,
      tipo: TipoDialogoArgos.exito,
    );
    await _cargarDetalle();
  }

  @override
  void dispose() {
    _nombre.dispose();
    _apellido.dispose();
    _identificador.dispose();
    _contrasena.dispose();
    _motivo.dispose();
    super.dispose();
  }

  // Registra el operador con POST /usuarios/operadores.
  Future<void> _registrarOperador() async {
    final sesion = widget.controlador.sesion;
    final controladorOperadores = ControladorOperadores(
      token: widget.controlador.token ?? '',
      sucursalId: sesion?.sucursalId ?? 0,
    );
    final error = await controladorOperadores.registrar(
      nombre: _nombre.text,
      apellido: _apellido.text,
      numeroControl: _identificador.text,
      contrasena: _contrasena.text,
    );
    controladorOperadores.dispose();
    if (!mounted) return;
    if (error == null) {
      await ArgosDialogo.mostrar(
        context,
        titulo: 'Operador registrado',
        mensaje: 'El operador fue registrado correctamente.',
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
    final bloqueo = _detalle?.bloqueo;

    return GerenteBaseStructure(
      controlador: widget.controlador,
      itemActivo: 1,
      volverAlSeleccionarSeccionActiva: !widget.modoRegistro,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(32, 32, 32, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.modoRegistro ? 'Registrar operador' : 'Ficha de usuario',
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.modoRegistro
                  ? 'Nuevo operador · $_nombreSucursal'
                  : (_detalle == null
                        ? 'Detalle del operador'
                        : '${_detalle!.nombreCompleto} · '
                              '${_detalle!.numeroControl} · '
                              '${_detalle!.rolEtiqueta} · '
                              '$_nombreSucursal'),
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
              // Badges de estado de la cuenta y del bloqueo vigente.
              if (!widget.modoRegistro) ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (_detalle?.estadoEtiqueta == 'Bloqueado')
                      const BadgeAmarillo(texto: 'Cuenta bloqueada')
                    else if (_detalle?.estadoEtiqueta == 'Activo')
                      const BadgeVerde(texto: 'Cuenta activa')
                    else
                      const BadgeRojo(texto: 'Cuenta inactiva'),
                    if (bloqueo != null)
                      const BadgeAmarillo(texto: 'Bloqueo temporal'),
                  ],
                ),
                const SizedBox(height: 14),

                // Aviso de bloqueo vigente con su vencimiento.
                if (bloqueo != null) _BannerBloqueoAmarillo(bloqueo: bloqueo),
                const SizedBox(height: 20),
              ] else
                const SizedBox(height: 6),

              // Formulario de datos del usuario.
              _TarjetaDatosUsuario(
                modoRegistro: widget.modoRegistro,
                nombre: _nombre,
                apellido: _apellido,
                identificador: _identificador,
                contrasena: _contrasena,
                rol: _detalle?.rolEtiqueta ?? 'Operador',
                sucursal: _nombreSucursal,
                estadoCuenta: _detalle?.estadoEtiqueta ?? '—',
                tieneDatosSeleccionados: _tieneDatosSeleccionados,
                guardando: _guardando,
                onGuardar: _detalle == null ? null : _guardarCambios,
                onRegistrar: _registrarOperador,
                onCambiarEstado: _cambiarEstadoCuenta,
              ),
              const SizedBox(height: 20),

              // Desbloqueo manual.
              if (!widget.modoRegistro)
                _TarjetaDesbloqueoManual(
                  motivo: _motivo,
                  tieneDatosSeleccionados: _tieneDatosSeleccionados,
                ),
            ],
          ],
        ),
      ),
    );
  }
}

// Aviso de bloqueo temporal vigente con su vencimiento.
class _BannerBloqueoAmarillo extends StatelessWidget {
  const _BannerBloqueoAmarillo({required this.bloqueo});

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
                  'Inició el $_inicio y vence el $_vencimiento. '
                  'El acceso permanece bloqueado hasta que termine el periodo '
                  'o se realice un desbloqueo manual.',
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

// Datos editables del usuario.
class _TarjetaDatosUsuario extends StatefulWidget {
  const _TarjetaDatosUsuario({
    required this.modoRegistro,
    required this.nombre,
    required this.apellido,
    required this.identificador,
    required this.contrasena,
    required this.rol,
    required this.sucursal,
    required this.estadoCuenta,
    required this.tieneDatosSeleccionados,
    required this.guardando,
    required this.onGuardar,
    required this.onRegistrar,
    required this.onCambiarEstado,
  });

  final bool modoRegistro;
  final TextEditingController nombre;
  final TextEditingController apellido;
  final TextEditingController identificador;
  final TextEditingController contrasena;
  final String rol;
  final String sucursal;
  final String estadoCuenta;
  final bool tieneDatosSeleccionados;
  final bool guardando;
  final Future<void> Function()? onGuardar;
  final Future<void> Function() onRegistrar;
  final Future<void> Function({
    required String estado,
    required String tituloExito,
    required String mensajeExito,
  })
  onCambiarEstado;

  @override
  State<_TarjetaDatosUsuario> createState() => _TarjetaDatosUsuarioState();
}

class _TarjetaDatosUsuarioState extends State<_TarjetaDatosUsuario> {
  final _formKey = GlobalKey<FormState>();

  static String? _validarDatoEditable(String? value) {
    final texto = value?.trim() ?? '';
    if (texto.isEmpty) return 'Este campo es obligatorio.';
    if (texto.runes.length > 191) return 'El máximo es de 191 caracteres.';
    return null;
  }

  static String? _validarNombreApellido(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Este campo es obligatorio.';
    }
    if (!RegExp(r'^[a-zA-ZáéíóúÁÉÍÓÚüÜñÑ\s]+$').hasMatch(value.trim())) {
      return 'Este campo no acepta números ni caracteres especiales.';
    }
    return null;
  }

  static String? _validarIdentificador(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Este campo es obligatorio.';
    }
    if (!RegExp(r'^[a-zA-Z0-9\-]+$').hasMatch(value.trim())) {
      return 'Solo se permiten letras, números y guiones.';
    }
    return null;
  }

  static String? _validarContrasena(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Este campo es obligatorio.';
    }
    if (value.trim().length < 8) {
      return 'La contraseña debe tener al menos 8 caracteres.';
    }
    return null;
  }

  Future<void> _confirmarYRegistrar() async {
    if (!_formKey.currentState!.validate()) return;
    final confirmado = await ArgosDialogo.mostrarConfirmacion(
      context,
      titulo: '¿Desea registrar el operador?',
      mensaje: 'Se creará la cuenta del nuevo operador.',
    );
    if (!mounted) return;
    if (confirmado) {
      await widget.onRegistrar();
    } else {
      await ArgosDialogo.mostrar(
        context,
        titulo: 'Registro cancelado',
        mensaje: 'No se realizaron cambios en las cuentas.',
        tipo: TipoDialogoArgos.cancelado,
      );
    }
  }

  Future<void> _confirmarGuardarCambios() async {
    if (!_formKey.currentState!.validate()) return;
    final confirmado = await ArgosDialogo.mostrarConfirmacion(
      context,
      titulo: '¿Desea guardar los cambios?',
      mensaje: 'Los cambios se aplicarán a la cuenta del usuario.',
    );
    if (!mounted) return;
    if (confirmado) {
      await widget.onGuardar?.call();
    } else {
      await ArgosDialogo.mostrar(
        context,
        titulo: 'Cambios cancelados',
        mensaje: 'No se realizaron cambios en la cuenta.',
        tipo: TipoDialogoArgos.cancelado,
      );
    }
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
      child: IgnorePointer(
        ignoring: widget.guardando,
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

              // Nombre y Apellido
              Row(
                children: [
                  Expanded(
                    child: _CampoTexto(
                      label: 'Nombre',
                      requerido: true,
                      controller: widget.nombre,
                      hint: 'Nombre del operador',
                      validator: widget.modoRegistro
                          ? _validarNombreApellido
                          : _validarDatoEditable,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _CampoTexto(
                      label: 'Apellido',
                      requerido: true,
                      controller: widget.apellido,
                      hint: 'Apellido del operador',
                      validator: widget.modoRegistro
                          ? _validarNombreApellido
                          : _validarDatoEditable,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Identificador y, en registro, la contraseña de la cuenta.
              Row(
                children: [
                  Expanded(
                    child: _CampoTexto(
                      label: 'Identificador',
                      requerido: true,
                      controller: widget.identificador,
                      hint: 'Número de control',
                      validator: widget.modoRegistro
                          ? _validarIdentificador
                          : _validarDatoEditable,
                    ),
                  ),
                  const SizedBox(width: 16),
                  if (widget.modoRegistro)
                    Expanded(
                      child: _CampoTexto(
                        label: 'Contraseña',
                        requerido: true,
                        controller: widget.contrasena,
                        hint: 'Mínimo 8 caracteres',
                        ocultar: true,
                        validator: _validarContrasena,
                      ),
                    )
                  else
                    const Expanded(child: SizedBox()),
                ],
              ),
              const SizedBox(height: 14),

              // Rol y Sucursal.
              Row(
                children: [
                  Expanded(
                    child: _CampoDropdown(
                      label: 'Rol',
                      requerido: true,
                      valorActual: widget.rol,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _CampoDropdown(
                      label: 'Sucursal',
                      requerido: true,
                      key: ValueKey(widget.sucursal),
                      valorActual: widget.sucursal,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              if (!widget.modoRegistro) ...[
                _CampoTexto(
                  label: 'Estado de la cuenta',
                  requerido: true,
                  controller: TextEditingController(text: widget.estadoCuenta),
                  soloLectura: true,
                ),
                const SizedBox(height: 24),
              ] else
                const SizedBox(height: 24),

              // Botones de acción.
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  // Guardar cambios / Registrar operador.
                  ElevatedButton(
                    onPressed: widget.modoRegistro
                        ? _confirmarYRegistrar
                        : widget.guardando || widget.onGuardar == null
                        ? null
                        : _confirmarGuardarCambios,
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
                      widget.modoRegistro
                          ? 'Registrar operador'
                          : widget.guardando
                          ? 'Guardando…'
                          : 'Guardar cambios',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  // Desactivar / Restablecer / Desbloquear.
                  if (!widget.modoRegistro) ...[
                    OutlinedButton(
                      onPressed: widget.tieneDatosSeleccionados
                          ? () async {
                              final confirmado =
                                  await ArgosDialogo.mostrarConfirmacion(
                                    context,
                                    titulo:
                                        '¿Está seguro de desactivar la cuenta?',
                                    mensaje:
                                        'La cuenta quedará inactiva y el usuario no '
                                        'podrá iniciar sesión.',
                                    tipo: TipoDialogoArgos.error,
                                  );
                              if (!mounted) return;
                              if (confirmado) {
                                await widget.onCambiarEstado(
                                  estado: 'Inactivo',
                                  tituloExito: 'Cuenta desactivada con éxito',
                                  mensajeExito: 'La cuenta fue desactivada correctamente.',
                                );
                              }
                            }
                          : null,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFDC2626),
                        side: const BorderSide(color: Color(0xFFFCA5A5)),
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

                    OutlinedButton(
                      onPressed: widget.tieneDatosSeleccionados
                          ? () async {
                              final confirmado =
                                  await ArgosDialogo.mostrarConfirmacion(
                                    context,
                                    titulo:
                                        '¿Está seguro de reactivar la cuenta?',
                                    mensaje:
                                        'La cuenta volverá a estar activa y el '
                                        'usuario podrá iniciar sesión.',
                                  );
                              if (!mounted) return;
                              if (confirmado) {
                                await widget.onCambiarEstado(
                                  estado: 'Activo',
                                  tituloExito: 'Cuenta reactivada con éxito',
                                  mensajeExito:
                                      'La cuenta fue reactivada correctamente.',
                                );
                              }
                            }
                          : null,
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
                        'Restablecer cuenta',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),

                    OutlinedButton(
                      onPressed:
                          widget.tieneDatosSeleccionados &&
                              widget.estadoCuenta == 'Bloqueado'
                          ? () async {
                              final confirmado =
                                  await ArgosDialogo.mostrarConfirmacion(
                                    context,
                                    titulo: '¿Desbloquear la cuenta?',
                                    mensaje:
                                        'Registre el motivo en la tarjeta de '
                                        'desbloqueo manual y confirme allí.',
                                  );
                              if (!mounted) return;
                              if (confirmado) {
                                await ArgosDialogo.mostrar(
                                  this.context,
                                  titulo: 'Use el desbloqueo manual',
                                  mensaje:
                                      'El motivo es obligatorio: complételo en '
                                      'la tarjeta inferior y confirme.',
                                  tipo: TipoDialogoArgos.info,
                                );
                              }
                            }
                          : null,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: kBotonColor,
                        side: const BorderSide(color: Color(0xFFBFDBFE)),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: const Text(
                        'Desbloquear acceso',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),

                    if (!widget.tieneDatosSeleccionados)
                      const Padding(
                        padding: EdgeInsets.only(top: 6),
                        child: Text(
                          'Completa los datos del usuario para habilitar estas '
                          'opciones.',
                          style: TextStyle(
                            fontSize: 12,
                            color: kTextoSecundario,
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Desbloqueo manual con motivo obligatorio.
class _TarjetaDesbloqueoManual extends StatefulWidget {
  const _TarjetaDesbloqueoManual({
    required this.motivo,
    required this.tieneDatosSeleccionados,
  });

  final TextEditingController motivo;
  final bool tieneDatosSeleccionados;

  @override
  State<_TarjetaDesbloqueoManual> createState() =>
      _TarjetaDesbloqueoManualState();
}

class _TarjetaDesbloqueoManualState extends State<_TarjetaDesbloqueoManual> {
  final _formKey = GlobalKey<FormState>();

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
        key: _formKey,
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
              controller: widget.motivo,
              maxLines: 4,
              style: const TextStyle(fontSize: 14),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Este campo es obligatorio.';
                }
                return null;
              },
              decoration: InputDecoration(
                hintText: 'Escribe aquí',
                hintStyle: const TextStyle(
                  color: Color(0xFFADB5BD),
                  fontSize: 14,
                ),
                contentPadding: const EdgeInsets.all(12),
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
            const SizedBox(height: 8),

            const Text(
              'Obligatorio. El motivo quedará registrado en la actividad de '
              'la cuenta.\nVerifica la identidad de la persona antes de '
              'desbloquear el acceso.',
              style: TextStyle(
                fontSize: 12,
                color: kTextoSecundario,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),

            OutlinedButton(
              onPressed: widget.tieneDatosSeleccionados
                  ? () async {
                      if (!_formKey.currentState!.validate()) return;
                      final confirmado = await ArgosDialogo.mostrarConfirmacion(
                        context,
                        titulo: '¿Está seguro de desbloquear la cuenta?',
                        mensaje:
                            'Se registrará el motivo y se desbloqueará el '
                            'acceso.',
                      );
                      if (!mounted) return;
                      if (confirmado) {
                        // TODO: conectar con el endpoint de desbloqueo
                        // manual cuando el API lo exponga.
                        await ArgosDialogo.mostrar(
                          this.context,
                          titulo: 'Cuenta desbloqueada con éxito',
                          mensaje: 'El desbloqueo se registró correctamente.',
                          tipo: TipoDialogoArgos.exito,
                        );
                      } else {
                        if (!mounted) return;
                        await ArgosDialogo.mostrar(
                          this.context,
                          titulo: 'Desbloqueo cancelado',
                          mensaje: 'No se realizó ningún cambio en la cuenta.',
                          tipo: TipoDialogoArgos.cancelado,
                        );
                      }
                    }
                  : null,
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
                'Desbloquear cuenta',
                style: TextStyle(fontSize: 13),
              ),
            ),
            if (!widget.tieneDatosSeleccionados)
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: Text(
                  'Completa los datos del usuario para habilitar esta opción.',
                  style: TextStyle(fontSize: 12, color: kTextoSecundario),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// Campos reutilizables del formulario.
class _CampoTexto extends StatelessWidget {
  const _CampoTexto({
    required this.label,
    required this.controller,
    this.requerido = false,
    this.soloLectura = false,
    this.ocultar = false,
    this.hint,
    this.validator,
  });

  final String label;
  final TextEditingController controller;
  final bool requerido;
  final bool soloLectura;
  final bool ocultar;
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
          readOnly: soloLectura,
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
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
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
    super.key,
    required this.label,
    required this.valorActual,
    this.requerido = false,
  });

  final String label;
  final String valorActual;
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
          items: [
            DropdownMenuItem(
              value: valorActual,
              child: Text(valorActual, style: const TextStyle(fontSize: 14)),
            ),
          ],
          onChanged: null,
        ),
      ],
    );
  }
}
