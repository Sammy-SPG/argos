import 'package:frontend/screens/gerente/gerente_base_structure.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:material_ui/material_ui.dart';

class FichaUsuarioScreen extends StatefulWidget {
  const FichaUsuarioScreen({
    super.key,
    required this.controlador,
    this.modoRegistro = false,
  });

  final ControladorSesion controlador;

  // Si es true, la pantalla actúa como formulario de registro de un nuevo
  // Si es false (valor por defecto), muestra la ficha de un usuario existente.
  final bool modoRegistro;

  @override
  State<FichaUsuarioScreen> createState() => _FichaUsuarioScreenState();
}

class _FichaUsuarioScreenState extends State<FichaUsuarioScreen> {
  //  Controladores de los campos editables
  final TextEditingController _nombre       = TextEditingController();
  final TextEditingController _apellido     = TextEditingController();
  final TextEditingController _identificador = TextEditingController();
  final TextEditingController _motivo       = TextEditingController();

  String _rolSeleccionado      = 'Operador';
  String _sucursalSeleccionada = 'Centro';

  static const List<String> _opcionesRol     = ['Operador', 'Gerente'];
  static const List<String> _opcionesSucursal = ['Centro'];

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
    return GerenteBaseStructure(
      controlador: widget.controlador,
      itemActivo:  1,
      child: _AreaContenido(
        modoRegistro:        widget.modoRegistro,
        nombre:              _nombre,
        apellido:            _apellido,
        identificador:       _identificador,
        motivo:              _motivo,
        rolSeleccionado:     _rolSeleccionado,
        sucursalSeleccionada: _sucursalSeleccionada,
        opcionesRol:         _opcionesRol,
        opcionesSucursal:    _opcionesSucursal,
        tieneDatosSeleccionados: _tieneDatosSeleccionados,
        onRolCambiado:       (v) {
          if (v != null) setState(() => _rolSeleccionado = v);
        },
        onSucursalCambiada:  (v) {
          if (v != null) setState(() => _sucursalSeleccionada = v);
        },
      ),
    );
  }
}

//Contenido
class _AreaContenido extends StatelessWidget {
  const _AreaContenido({
    required this.modoRegistro,
    required this.nombre,
    required this.apellido,
    required this.identificador,
    required this.motivo,
    required this.rolSeleccionado,
    required this.sucursalSeleccionada,
    required this.opcionesRol,
    required this.opcionesSucursal,
    required this.tieneDatosSeleccionados,
    required this.onRolCambiado,
    required this.onSucursalCambiada,
  });

  final bool                  modoRegistro;
  final TextEditingController nombre;
  final TextEditingController apellido;
  final TextEditingController identificador;
  final TextEditingController motivo;
  final String                rolSeleccionado;
  final String                sucursalSeleccionada;
  final List<String>          opcionesRol;
  final List<String>          opcionesSucursal;
  final bool                  tieneDatosSeleccionados;
  final ValueChanged<String?> onRolCambiado;
  final ValueChanged<String?> onSucursalCambiada;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 32, 32, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Título y subtítulo 
          Text(
            modoRegistro ? 'Registrar operador' : 'Ficha de usuario',
            style: const TextStyle(
              fontSize:   28,
              fontWeight: FontWeight.bold,
              color:      Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            modoRegistro
                ? 'Nuevo operador · Sucursal Centro'
                : 'Ana Pérez · OP-001 · Operador · Sucursal Centro',
            style: const TextStyle(fontSize: 13, color: kTextoSecundario),
          ),
          const SizedBox(height: 14),

          // Badges de estado: edicion
          if (!modoRegistro) ...[
            const Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                BadgeVerde(texto: 'Cuenta activa'),
                BadgeAmarillo(texto: 'Bloqueo temporal'),
              ],
            ),
            const SizedBox(height: 14),

            // Banner de bloqueo temporal 
            // Mostrar solo si la cuenta tiene bloqueo vigente
            const _BannerBloqueoAmarillo(),
            const SizedBox(height: 20),
          ] else
            const SizedBox(height: 6),

          if (!modoRegistro) ...[
            Container(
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
                    'Selección de usuario existente',
                    style: TextStyle(
                      fontSize:   16,
                      fontWeight: FontWeight.bold,
                      color:      Color(0xFF111827),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Conectar con API de búsqueda de usuarios
                  TextField(
                    decoration: InputDecoration(
                      hintText: 'Busca por nombre o número de control',
                      hintStyle: const TextStyle(
                        color: Color(0xFFADB5BD), fontSize: 14,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 12,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: const BorderSide(color: Color(0xFFCED4DA)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: const BorderSide(color: kBotonColor, width: 1.5),
                      ),
                      filled:    true,
                      fillColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],

          // Formulario de datos del usuario 
          _TarjetaDatosUsuario(
            modoRegistro:        modoRegistro,
            nombre:              nombre,
            apellido:            apellido,
            identificador:       identificador,
            rolSeleccionado:     rolSeleccionado,
            sucursalSeleccionada: sucursalSeleccionada,
            opcionesRol:         opcionesRol,
            opcionesSucursal:    opcionesSucursal,
            tieneDatosSeleccionados: tieneDatosSeleccionados,
            onRolCambiado:       onRolCambiado,
            onSucursalCambiada:  onSucursalCambiada,
          ),
          const SizedBox(height: 20),

          // Desbloqueo manual
          if (!modoRegistro)
            _TarjetaDesbloqueoManual(
              motivo: motivo,
              tieneDatosSeleccionados: tieneDatosSeleccionados,
            ),
        ],
      ),
    );
  }
}

//Bloqueo temporal
class _BannerBloqueoAmarillo extends StatelessWidget {
  const _BannerBloqueoAmarillo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color:        const Color(0xFFFEFCE8),
        borderRadius: BorderRadius.circular(8),
        border:       Border.all(color: const Color(0xFFFDE047)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(
              Icons.warning_amber_outlined,
              color: Color(0xFF854D0E),
              size:  18,
            ),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bloqueo temporal vigente por intentos fallidos',
                  style: TextStyle(
                    fontSize:   13,
                    fontWeight: FontWeight.w700,
                    color:      Color(0xFF854D0E),
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'La cuenta está activa, pero el acceso permanece bloqueado '
                  'hasta que termine el periodo o se realice un desbloqueo manual.',
                  style: TextStyle(
                    fontSize: 13,
                    color:    Color(0xFF854D0E),
                    height:   1.4,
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

//Datos del usuario
class _TarjetaDatosUsuario extends StatefulWidget {
  const _TarjetaDatosUsuario({
    required this.modoRegistro,
    required this.nombre,
    required this.apellido,
    required this.identificador,
    required this.rolSeleccionado,
    required this.sucursalSeleccionada,
    required this.opcionesRol,
    required this.opcionesSucursal,
    required this.tieneDatosSeleccionados,
    required this.onRolCambiado,
    required this.onSucursalCambiada,
  });

  final bool                  modoRegistro;
  final TextEditingController nombre;
  final TextEditingController apellido;
  final TextEditingController identificador;
  final String                rolSeleccionado;
  final String                sucursalSeleccionada;
  final List<String>          opcionesRol;
  final List<String>          opcionesSucursal;
  final bool                  tieneDatosSeleccionados;
  final ValueChanged<String?> onRolCambiado;
  final ValueChanged<String?> onSucursalCambiada;

  @override
  State<_TarjetaDatosUsuario> createState() => _TarjetaDatosUsuarioState();
}

class _TarjetaDatosUsuarioState extends State<_TarjetaDatosUsuario> {
  final _formKey = GlobalKey<FormState>();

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
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Datos del usuario',
              style: TextStyle(
                fontSize:   16,
                fontWeight: FontWeight.bold,
                color:      Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 20),

            // Nombre y Apellido
            Row(
              children: [
                Expanded(
                  child: _CampoTexto(
                    label:      'Nombre',
                    requerido:  true,
                    controller: widget.nombre,
                    hint:       'Nombre del operador',
                    validator:  _validarNombreApellido,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _CampoTexto(
                    label:      'Apellido',
                    requerido:  true,
                    controller: widget.apellido,
                    hint:       'Apellido del operador',
                    validator:  _validarNombreApellido,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Identificador
            _CampoTexto(
              label:      'Identificador',
              requerido:  true,
              controller: widget.identificador,
              hint:       'Ej. OP-001',
              validator:  _validarIdentificador,
            ),
            const SizedBox(height: 14),

            // Rol y Sucursal en fila
            Row(
              children: [
                Expanded(
                  child: _CampoDropdown(
                    label:      'Rol',
                    requerido:  true,
                    opciones:   widget.opcionesRol,
                    valorActual: widget.rolSeleccionado,
                    onCambiado: widget.onRolCambiado,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _CampoDropdown(
                    label:       'Sucursal',
                    requerido:   true,
                    opciones:    widget.opcionesSucursal,
                    valorActual: widget.sucursalSeleccionada,
                    onCambiado:  widget.onSucursalCambiada,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            if (!widget.modoRegistro) ...[
              _CampoTexto(
                label:      'Estado de la cuenta',
                requerido:  true,
                controller: TextEditingController(text: 'Activa'),
                soloLectura: true,
              ),
              const SizedBox(height: 24),
            ] else
              const SizedBox(height: 24),

            // Botones de acción
            Wrap(
              spacing:    10,
              runSpacing: 10,
              children: [
                // Guardar cambios / Registrar operador
                ElevatedButton(
                  onPressed: () async {
                    if (!_formKey.currentState!.validate()) return;
                    final confirmado = await ArgosDialogo.mostrarConfirmacion(
                      context,
                      titulo:  widget.modoRegistro
                          ? '¿Desea registrar el operador?'
                          : '¿Desea guardar los cambios?',
                      mensaje: widget.modoRegistro
                          ? 'Se creará la cuenta del nuevo operador.'
                          : 'Los cambios se aplicarán a la cuenta del usuario.',
                    );
                    if (!context.mounted) return;
                    if (confirmado) {
                      await ArgosDialogo.mostrar(
                        context,
                        titulo:  widget.modoRegistro
                            ? 'Operador registrado'
                            : 'Cambios guardados',
                        mensaje: widget.modoRegistro
                            ? 'El operador fue registrado correctamente.'
                            : 'Los cambios se guardaron correctamente.',
                        tipo:    TipoDialogoArgos.exito,
                      );
                    } else {
                      if (!context.mounted) return;
                      await ArgosDialogo.mostrar(
                        context,
                        titulo:  'Cambios cancelados',
                        mensaje: 'No se realizaron cambios en la cuenta.',
                        tipo:    TipoDialogoArgos.cancelado,
                      );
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
                  child: Text(
                    widget.modoRegistro ? 'Registrar operador' : 'Guardar cambios',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),

                // Desactivar / Restablecer
                if (!widget.modoRegistro) ...[
                  // Desactivar cuenta
                  OutlinedButton(
                    onPressed: widget.tieneDatosSeleccionados
                        ? () async {
                            final confirmado = await ArgosDialogo.mostrarConfirmacion(
                              context,
                              titulo:  '¿Está seguro de desactivar la cuenta?',
                              mensaje: 'La cuenta quedará inactiva y el usuario no podrá '
                                  'iniciar sesión.',
                              tipo:    TipoDialogoArgos.error,
                            );
                            if (!context.mounted) return;
                            if (confirmado) {
                              await ArgosDialogo.mostrar(
                                context,
                                titulo:  'Cuenta desactivada con éxito',
                                mensaje: 'La cuenta fue desactivada correctamente.',
                                tipo:    TipoDialogoArgos.exito,
                              );
                            }
                          }
                        : null,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFDC2626),
                      side:            const BorderSide(color: Color(0xFFFCA5A5)),
                      backgroundColor: const Color(0xFFFFF1F2),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    child: const Text(
                      'Desactivar cuenta',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                  ),

                  // Restablecer cuenta
                  OutlinedButton(
                    onPressed: widget.tieneDatosSeleccionados
                        ? () async {
                            final confirmado = await ArgosDialogo.mostrarConfirmacion(
                              context,
                              titulo:  '¿Está seguro de reactivar la cuenta?',
                              mensaje: 'La cuenta volverá a estar activa y el usuario '
                                  'podrá iniciar sesión.',
                            );
                            if (!context.mounted) return;
                            if (confirmado) {
                              await ArgosDialogo.mostrar(
                                context,
                                titulo:  'Cuenta reactivada con éxito',
                                mensaje: 'La cuenta fue reactivada correctamente.',
                                tipo:    TipoDialogoArgos.exito,
                              );
                            }
                          }
                        : null,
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
                      'Restablecer cuenta',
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
              ],
            ),
          ],
        ),
      ),
    );
  }
}

//Debloqueo manual: tarjeta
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
        color:        Colors.white,
        borderRadius: BorderRadius.circular(10),
        border:       Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Desbloqueo manual',
              style: TextStyle(
                fontSize:   16,
                fontWeight: FontWeight.bold,
                color:      Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 16),

            // Etiqueta del campo
            RichText(
              text: const TextSpan(
                text:  'Motivo del desbloqueo',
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

            // Textarea
            TextFormField(
              controller: widget.motivo,
              maxLines:   4,
              style: const TextStyle(fontSize: 14),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Este campo es obligatorio.';
                }
                return null;
              },
              decoration: InputDecoration(
                hintText:  'Escribe aquí',
                hintStyle: const TextStyle(
                  color: Color(0xFFADB5BD), fontSize: 14,
                ),
                contentPadding: const EdgeInsets.all(12),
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
            const SizedBox(height: 8),

            // Texto helper
            const Text(
              'Obligatorio. El motivo quedará registrado en la actividad de la '
              'cuenta.\nVerifica la identidad de la persona antes de desbloquear '
              'el acceso.',
              style: TextStyle(fontSize: 12, color: kTextoSecundario, height: 1.5),
            ),
            const SizedBox(height: 20),

            // Botón desbloquear
            OutlinedButton(
              onPressed: widget.tieneDatosSeleccionados
                  ? () async {
                      if (!_formKey.currentState!.validate()) return;
                      final confirmado = await ArgosDialogo.mostrarConfirmacion(
                        context,
                        titulo:  '¿Está seguro de desbloquear la cuenta?',
                        mensaje: 'Se registrará el motivo y se desbloqueará el acceso.',
                      );
                      if (!context.mounted) return;
                      if (confirmado) {
                        // TODO: llamar al API para registrar el desbloqueo con el motivo
                        await ArgosDialogo.mostrar(
                          context,
                          titulo:  'Cuenta desbloqueada con éxito',
                          mensaje: 'El desbloqueo se registró correctamente.',
                          tipo:    TipoDialogoArgos.exito,
                        );
                      } else {
                        if (!context.mounted) return;
                        await ArgosDialogo.mostrar(
                          context,
                          titulo:  'Desbloqueo cancelado',
                          mensaje: 'No se realizó ningún cambio en la cuenta.',
                          tipo:    TipoDialogoArgos.cancelado,
                        );
                      }
                    }
                  : null,
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF374151),
                side:    const BorderSide(color: Color(0xFFD1D5DB)),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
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

//Formularios
class _CampoTexto extends StatelessWidget {
  const _CampoTexto({
    required this.label,
    required this.controller,
    this.requerido   = false,
    this.soloLectura = false,
    this.hint,
    this.validator,
  });

  final String                label;
  final TextEditingController controller;
  final bool                  requerido;
  final bool                  soloLectura;
  final String?               hint;
  final String? Function(String?)?  validator;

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
          controller:  controller,
          readOnly:    soloLectura,
          validator:   validator,
          style: TextStyle(
            fontSize: 14,
            color: soloLectura ? kTextoSecundario : const Color(0xFF111827),
          ),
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
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide:   const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            filled:    true,
            fillColor: soloLectura
                ? const Color(0xFFF9FAFB)
                : Colors.white,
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
