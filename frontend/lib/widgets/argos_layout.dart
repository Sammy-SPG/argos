import 'package:material_ui/material_ui.dart';

// ─── Constante de breakpoint ─────────────────────────────────────────────────
// Pantallas con ancho >= 700 usan sidebar fijo; las menores usan Drawer.
const double kBreakpointMovil = 700;

bool esPantallaMovil(BuildContext context) =>
    MediaQuery.sizeOf(context).width < kBreakpointMovil;

//Colores de las pantallas y elementos: compartido
const Color kNavbarColor = Color(0xFF1B2A4A);
const Color kSidebarColor = Color(0xFF1E2D4A);
const Color kSubNavColor = Color(0xFF2A4494);
const Color kBotonColor = Color(0xFF2A4494);
const Color kFondoColor = Color(0xFFF0F2F5);
const Color kTextoSecundario = Color(0xFF6B7280);

// ─── Navbar responsiva ───────────────────────────────────────────────────────
//Barra de navegacion
class ArgosNavbar extends StatelessWidget {
  const ArgosNavbar({
    super.key,
    required this.nombreUsuario,
    required this.onCerrarSesion,
    this.onAbrirDrawer,
  });

  final String nombreUsuario;
  final VoidCallback onCerrarSesion;
  // Si se pasa, en móvil se muestra el ícono de menú hamburguesa.
  final VoidCallback? onAbrirDrawer;

  @override
  Widget build(BuildContext context) {
    final movil = esPantallaMovil(context);

    return Container(
      color: kNavbarColor,
      padding: EdgeInsets.symmetric(
        horizontal: movil ? 16 : 32,
        vertical: movil ? 10 : 14,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              // Hamburger en móvil.
              if (movil && onAbrirDrawer != null) ...[
                InkWell(
                  onTap: onAbrirDrawer,
                  borderRadius: BorderRadius.circular(4),
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(Icons.menu, color: Colors.white, size: 22),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              const Text(
                'ARGOS',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              if (!movil) ...[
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
            ],
          ),

          // Usuario y cerrar sesión.
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!movil)
                  Flexible(
                    child: Text(
                      nombreUsuario,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ),
                SizedBox(width: movil ? 0 : 20),
                InkWell(
                  onTap: () async {
                    final confirmado = await ArgosDialogo.mostrarConfirmacion(
                      context,
                      titulo: 'Confirmación',
                      mensaje: '¿Esta seguro de cerrar su sesión?\n\nConfirme para cerrar la sesión.',
                      etiquetaConfirmar: 'Confirmar',
                      etiquetaCancelar: 'Cancelar',
                      tipo: TipoDialogoArgos.info,
                    );
                    if (confirmado) onCerrarSesion();
                  },
                  borderRadius: BorderRadius.circular(4),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: Text(
                      movil ? 'Salir' : 'Cerrar sesión',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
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

class ArgosSubNavbar extends StatelessWidget {
  const ArgosSubNavbar({super.key, required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) {
    final movil = esPantallaMovil(context);
    return Container(
      color: kSubNavColor,
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: movil ? 16 : 32, vertical: 9),
      child: Text(
        texto,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

// Footer
class ArgosFooter extends StatelessWidget {
  const ArgosFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Text(
        'ARGOS · Operación segura · ${DateTime.now().year}',
        style: const TextStyle(fontSize: 11, color: kTextoSecundario),
      ),
    );
  }
}

void volverAPantallaAnterior(BuildContext context) {
  final pantalla = ModalRoute.of(context);
  if (pantalla == null) return;
  // En móvil el primer pop puede cerrar el menú lateral de la misma ruta.
  Navigator.of(context).popUntil((ruta) => ruta != pantalla || ruta.isFirst);
}

// ─── Scaffold responsivo compartido ─────────────────────────────────────────
// En escritorio (>= 700px): navbar + subnavbar + [sidebar|contenido] + footer.
// En móvil  (< 700px):      navbar con hamburguesa + subnavbar + contenido
//                           + Drawer deslizable con el sidebar.
class ArgosScaffoldResponsivo extends StatelessWidget {
  const ArgosScaffoldResponsivo({
    super.key,
    required this.nombreUsuario,
    required this.textoSubNavbar,
    required this.sidebar,
    required this.contenido,
    required this.onCerrarSesion,
  });

  final String nombreUsuario;
  final String textoSubNavbar;
  final Widget sidebar;
  final Widget contenido;
  final VoidCallback onCerrarSesion;

  @override
  Widget build(BuildContext context) {
    final movil = esPantallaMovil(context);

    if (movil) {
      final tecladoVisible = MediaQuery.viewInsetsOf(context).bottom > 0;
      return Scaffold(
        backgroundColor: kFondoColor,
        // El drawer muestra el sidebar completo desde la izquierda.
        drawer: Drawer(
          width: 220,
          backgroundColor: kSidebarColor,
          child: SafeArea(child: sidebar),
        ),
        body: SafeArea(
          child: Builder(
            builder: (ctx) {
              return Column(
                children: [
                  ArgosNavbar(
                    nombreUsuario: nombreUsuario,
                    onCerrarSesion: onCerrarSesion,
                    onAbrirDrawer: () => Scaffold.of(ctx).openDrawer(),
                  ),
                  Visibility(
                    visible: !tecladoVisible,
                    child: ArgosSubNavbar(texto: textoSubNavbar),
                  ),
                  Expanded(child: contenido),
                  Visibility(
                    visible: !tecladoVisible,
                    child: const ArgosFooter(),
                  ),
                ],
              );
            },
          ),
        ),
      );
    }

    // Escritorio: layout original con sidebar fijo.
    return Scaffold(
      backgroundColor: kFondoColor,
      body: SafeArea(
        child: Column(
          children: [
            ArgosNavbar(
              nombreUsuario: nombreUsuario,
              onCerrarSesion: onCerrarSesion,
            ),
            ArgosSubNavbar(texto: textoSubNavbar),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  sidebar,
                  Expanded(child: contenido),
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

// ─── Widget que hace el layout Row([sidebar, contenido]) responsivo ──────────
// Úsalo en lugar de Row directamente cuando el sidebar sea opcional en móvil.
class ArgosLayoutContenido extends StatelessWidget {
  const ArgosLayoutContenido({
    super.key,
    required this.sidebar,
    required this.contenido,
  });

  final Widget sidebar;
  final Widget contenido;

  @override
  Widget build(BuildContext context) {
    if (esPantallaMovil(context)) {
      // En móvil el sidebar ya está en el Drawer del ArgosScaffoldResponsivo
      // o se puede ignorar; solo se muestra el contenido.
      return contenido;
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        sidebar,
        Expanded(child: contenido),
      ],
    );
  }
}

class BadgeRojo extends StatelessWidget {
  const BadgeRojo({super.key, required this.texto, this.icono});

  final String texto;
  final IconData? icono;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFFEE2E2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFFCA5A5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icono ?? Icons.error_outline,
            color: const Color(0xFFDC2626),
            size: 13,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              texto,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF991B1B),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Badge: azul para estados informativos.
class BadgeAzul extends StatelessWidget {
  const BadgeAzul({super.key, required this.texto, this.icono});

  final String texto;
  final IconData? icono;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFBFDBFE)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icono ?? Icons.info_outline,
            color: const Color(0xFF2563EB),
            size: 13,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              texto,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF1D4ED8),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Badge: verde para estados de cuenta activa o sin problemas.
class BadgeVerde extends StatelessWidget {
  const BadgeVerde({super.key, required this.texto, this.icono});

  final String texto;
  final IconData? icono;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFDCFCE7),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF86EFAC)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icono ?? Icons.check_circle_outline,
            color: const Color(0xFF16A34A),
            size: 13,
          ),
          const SizedBox(width: 4),
          Text(
            texto,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF15803D),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// Badge: amarillo para advertencias o bloqueos temporales.
class BadgeAmarillo extends StatelessWidget {
  const BadgeAmarillo({super.key, required this.texto, this.icono});

  final String texto;
  final IconData? icono;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF9C3),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFFDE047)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icono ?? Icons.warning_amber_outlined,
            color: const Color(0xFF854D0E),
            size: 13,
          ),
          const SizedBox(width: 4),
          Text(
            texto,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF854D0E),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

//Ventanas de dialogo: Exito (verde), Cancelado (Amarillo), Error (Rojo) e Informativo (Azul)
enum TipoDialogoArgos { exito, cancelado, error, info }

class ArgosDialogo {
  ArgosDialogo._();

  //Diálogo informativo con un único botón de cierre.
  static Future<void> mostrar(
    BuildContext context, {
    required String titulo,
    required String mensaje,
    TipoDialogoArgos tipo = TipoDialogoArgos.exito,
    String etiquetaBoton = 'Entendido',
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _DialogoArgos(
        titulo: titulo,
        mensaje: mensaje,
        tipo: tipo,
        etiquetaBoton: etiquetaBoton,
        esConfirmacion: false,
      ),
    );
  }

  // Muestra un diálogo de confirmación con botones "Confirmar" y "Cancelar".
  static Future<bool> mostrarConfirmacion(
    BuildContext context, {
    required String titulo,
    required String mensaje,
    String etiquetaConfirmar = 'Confirmar',
    String etiquetaCancelar = 'Cancelar',
    TipoDialogoArgos tipo = TipoDialogoArgos.info,
  }) async {
    final resultado = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _DialogoArgos(
        titulo: titulo,
        mensaje: mensaje,
        tipo: tipo,
        etiquetaBoton: etiquetaConfirmar,
        etiquetaCancelar: etiquetaCancelar,
        esConfirmacion: true,
      ),
    );
    return resultado ?? false;
  }
}

class _DialogoArgos extends StatelessWidget {
  const _DialogoArgos({
    required this.titulo,
    required this.mensaje,
    required this.tipo,
    required this.etiquetaBoton,
    required this.esConfirmacion,
    this.etiquetaCancelar,
  });

  final String titulo;
  final String mensaje;
  final TipoDialogoArgos tipo;
  final String etiquetaBoton;
  final String? etiquetaCancelar;
  final bool esConfirmacion;

  ({IconData icono, Color color}) get _estilo => switch (tipo) {
    TipoDialogoArgos.exito => (
      icono: Icons.check_circle_outline,
      color: const Color(0xFF16A34A),
    ),
    TipoDialogoArgos.cancelado => (
      icono: Icons.cancel_outlined,
      color: const Color(0xFFCA8A04),
    ),
    TipoDialogoArgos.error => (
      icono: Icons.error_outline,
      color: const Color(0xFFDC2626),
    ),
    TipoDialogoArgos.info => (
      icono: Icons.info_outline,
      color: const Color(0xFF2563EB),
    ),
  };

  @override
  Widget build(BuildContext context) {
    final estilo = _estilo;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      backgroundColor: Colors.white,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(28, 28, 28, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Título con ícono
              Row(
                children: [
                  Icon(estilo.icono, color: estilo.color, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      titulo,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF111827),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              Text(
                mensaje,
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF374151),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),

              // Botones
              Align(
                alignment: Alignment.centerRight,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.end,
                  children: [
                    // Botón cancelar (solo en diálogos de confirmación)
                    if (esConfirmacion) ...[
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        style: TextButton.styleFrom(
                          foregroundColor: kTextoSecundario,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                        ),
                        child: Text(etiquetaCancelar ?? 'Cancelar'),
                      ),
                    ],

                    // Botón principal
                    ElevatedButton(
                      onPressed: () =>
                          Navigator.of(context)
                              .pop(esConfirmacion ? true : null),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kBotonColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                        elevation: 1,
                      ),
                      child: Text(
                        etiquetaBoton,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
