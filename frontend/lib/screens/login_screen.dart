//   Pantalla de inicio de sesión de ARGOS.
import 'package:frontend/services/auth_service.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:material_ui/material_ui.dart';

const Color _kNavbarColor = Color(0xFF1B2A4A);
const Color _kBotonColor = Color(0xFF2A4494);
const Color _kFondoColor = Color(0xFFF0F2F5);
const Color _kTextoSecundario = Color(0xFF6B7280);

// Pantalla de inicio de sesión.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.controlador});

  final ControladorSesion controlador;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identificador = TextEditingController();
  final _contrasena = TextEditingController();
  bool _ocultarContrasena = true;
  bool _enviando = false;
  String? _error;

  @override
  void dispose() {
    _identificador.dispose();
    _contrasena.dispose();
    super.dispose();
  }

  // Valida el formulario y envía las credenciales al API.
  Future<void> _enviar() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _enviando = true;
      _error = null;
    });

    try {
      await widget.controlador.iniciarSesion(
        numeroControl: _identificador.text.trim(),
        contrasena: _contrasena.text,
      );
    } on AuthException catch (e) {
      setState(() => _error = e.mensaje);
    } catch (_) {
      setState(() => _error = 'Ocurrió un error inesperado. Intenta de nuevo.');
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kFondoColor,
      body: SafeArea(
        child: Column(
          children: [
            const _NavbarArgos(),
            Expanded(
              child: _ContenidoCentral(
                formKey: _formKey,
                identificador: _identificador,
                contrasena: _contrasena,
                ocultarContrasena: _ocultarContrasena,
                enviando: _enviando,
                error: _error,
                onToggleContrasena: () =>
                    setState(() => _ocultarContrasena = !_ocultarContrasena),
                onEnviar: _enviar,
              ),
            ),
            const _Footer(),
          ],
        ),
      ),
    );
  }
}

class _NavbarArgos extends StatelessWidget {
  const _NavbarArgos();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _kNavbarColor,
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Marca
          Row(
            children: [
              const Text(
                'ARGOS',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(width: 10),
              Container(width: 1, height: 16, color: Colors.white38),
              const SizedBox(width: 10),
              const Text(
                'CENTRO DE MONITOREO',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
          const Row(
            children: [
              Icon(Icons.lock_outline, color: Colors.white70, size: 14),
              SizedBox(width: 6),
              Text(
                'Acceso seguro',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ContenidoCentral extends StatelessWidget {
  const _ContenidoCentral({
    required this.formKey,
    required this.identificador,
    required this.contrasena,
    required this.ocultarContrasena,
    required this.enviando,
    required this.error,
    required this.onToggleContrasena,
    required this.onEnviar,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController identificador;
  final TextEditingController contrasena;
  final bool ocultarContrasena;
  final bool enviando;
  final String? error;
  final VoidCallback onToggleContrasena;
  final VoidCallback onEnviar;

  @override
  Widget build(BuildContext context) {
    final esEscritorio = MediaQuery.sizeOf(context).width >= 800;

    final tarjeta = _TarjetaFormulario(
      formKey: formKey,
      identificador: identificador,
      contrasena: contrasena,
      ocultarContrasena: ocultarContrasena,
      enviando: enviando,
      error: error,
      onToggleContrasena: onToggleContrasena,
      onEnviar: onEnviar,
    );

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: esEscritorio ? 64 : 24,
        vertical: 48,
      ),
      child: esEscritorio
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Expanded(flex: 3, child: _ColumnaIzquierda()),
                const SizedBox(width: 48),
                Expanded(flex: 2, child: tarjeta),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // "Bienvenido a ARGOS" encima del formulario en móvil.
                const _BienvenidoMovil(),
                const SizedBox(height: 20),
                tarjeta,
                const SizedBox(height: 32),
                // Recuadro "Cada señal cuenta..." debajo del formulario.
                const _RecuadroFrase(),
              ],
            ),
    );
  }
}

// Título "Bienvenido" para móvil: aparece encima del formulario.
class _BienvenidoMovil extends StatelessWidget {
  const _BienvenidoMovil();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Bienvenido a ARGOS',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Color(0xFF111827),
            height: 1.1,
          ),
        ),
        SizedBox(height: 4),
        Text(
          'Acceso para usuarios registrados',
          style: TextStyle(fontSize: 14, color: _kTextoSecundario),
        ),
      ],
    );
  }
}

// Recuadro "Cada señal cuenta..." para móvil: aparece debajo del formulario.
class _RecuadroFrase extends StatelessWidget {
  const _RecuadroFrase();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Cada señal cuenta.\nCada respuesta protege.',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1F2937),
              height: 1.3,
            ),
          ),
          SizedBox(height: 12),
          Text(
            'Centro de monitoreo de alarmas por sucursal. '
            'Acceso exclusivo a personal autorizado.',
            style: TextStyle(
              fontSize: 13,
              color: _kTextoSecundario,
              height: 1.5,
            ),
          ),
          SizedBox(height: 14),
          Row(
            children: [
              _BadgeInfo(texto: 'Sesión protegida'),
              SizedBox(width: 8),
              Text('·', style: TextStyle(color: _kTextoSecundario)),
              SizedBox(width: 8),
              _BadgeInfo(texto: 'Registro de actividad'),
            ],
          ),
        ],
      ),
    );
  }
}

// Columna izquierda de escritorio: solo la frase grande, sin el título.
class _ColumnaIzquierda extends StatelessWidget {
  const _ColumnaIzquierda();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Cada señal cuenta.\nCada respuesta protege.',
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1F2937),
            height: 1.3,
          ),
        ),
        SizedBox(height: 16),
        Text(
          'Centro de monitoreo de alarmas por sucursal. '
          'Acceso exclusivo a personal autorizado.',
          style: TextStyle(fontSize: 14, color: _kTextoSecundario, height: 1.5),
        ),
        SizedBox(height: 20),
        Row(
          children: [
            _BadgeInfo(texto: 'Sesión protegida'),
            SizedBox(width: 8),
            Text('·', style: TextStyle(color: _kTextoSecundario)),
            SizedBox(width: 8),
            _BadgeInfo(texto: 'Registro de actividad'),
          ],
        ),
      ],
    );
  }
}

class _BadgeInfo extends StatelessWidget {
  const _BadgeInfo({required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Text(
      texto,
      style: const TextStyle(
        fontSize: 12,
        color: _kTextoSecundario,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}

class _TarjetaFormulario extends StatelessWidget {
  const _TarjetaFormulario({
    required this.formKey,
    required this.identificador,
    required this.contrasena,
    required this.ocultarContrasena,
    required this.enviando,
    required this.error,
    required this.onToggleContrasena,
    required this.onEnviar,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController identificador;
  final TextEditingController contrasena;
  final bool ocultarContrasena;
  final bool enviando;
  final String? error;
  final VoidCallback onToggleContrasena;

  final VoidCallback onEnviar;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 3,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Iniciar sesión',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF111827),
                ),
              ),
              const SizedBox(height: 20),

              const _EtiquetaCampo(
                texto: 'Identificador de acceso',
                requerido: true,
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: identificador,
                enabled: !enviando,
                autofillHints: const [AutofillHints.username],
                textInputAction: TextInputAction.next,
                style: const TextStyle(fontSize: 14),
                decoration: _decoracionCampo(hint: 'OP-001'),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'El identificador es obligatorio.'
                    : null,
              ),
              const SizedBox(height: 4),
              const Text(
                'Usa el identificador de tu cuenta.',
                style: TextStyle(fontSize: 11, color: _kTextoSecundario),
              ),
              const SizedBox(height: 16),

              const _EtiquetaCampo(texto: 'Contraseña', requerido: true),
              const SizedBox(height: 6),
              TextFormField(
                controller: contrasena,
                enabled: !enviando,
                obscureText: ocultarContrasena,
                autofillHints: const [AutofillHints.password],
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => onEnviar(),
                style: const TextStyle(fontSize: 14),
                decoration: _decoracionCampo(hint: '').copyWith(
                  suffixIcon: IconButton(
                    tooltip: ocultarContrasena ? 'Mostrar' : 'Ocultar',
                    iconSize: 18,
                    icon: Icon(
                      ocultarContrasena
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: _kTextoSecundario,
                    ),
                    onPressed: onToggleContrasena,
                  ),
                ),
                validator: (v) => (v == null || v.isEmpty)
                    ? 'La contraseña es obligatoria.'
                    : null,
              ),
              const SizedBox(height: 20),

              if (error != null) ...[
                _MensajeError(mensaje: error!),
                const SizedBox(height: 14),
              ],

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: enviando ? null : onEnviar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _kBotonColor,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: _kBotonColor.withAlpha(120),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    elevation: 1,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: enviando
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Iniciar sesión',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 14),

              const Text(
                'Si tu acceso está bloqueado, contacta al administrador.',
                style: TextStyle(fontSize: 11, color: _kTextoSecundario),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _decoracionCampo({required String hint}) {
    return InputDecoration(
      hintText: hint.isEmpty ? null : hint,
      hintStyle: const TextStyle(color: Color(0xFFADB5BD), fontSize: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: Color(0xFFCED4DA)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: _kBotonColor, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: Colors.red, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      filled: true,
      fillColor: Colors.white,
    );
  }
}

class _EtiquetaCampo extends StatelessWidget {
  const _EtiquetaCampo({required this.texto, this.requerido = false});

  final String texto;
  final bool requerido;

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        text: texto,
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
    );
  }
}

class _MensajeError extends StatelessWidget {
  const _MensajeError({required this.mensaje});

  final String mensaje;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFEE2E2),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFFCA5A5)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Color(0xFFDC2626), size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              mensaje,
              style: const TextStyle(fontSize: 12, color: Color(0xFF991B1B)),
            ),
          ),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
      child: Text(
        'ARGOS · Operación segura · ${DateTime.now().year}',
        style: const TextStyle(fontSize: 11, color: _kTextoSecundario),
      ),
    );
  }
}
