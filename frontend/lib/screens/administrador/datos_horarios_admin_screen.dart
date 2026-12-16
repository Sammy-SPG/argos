import 'package:frontend/screens/administrador/admin_base_structure.dart';
import 'package:frontend/screens/administrador/contactos_admin_screen.dart';
import 'package:frontend/screens/administrador/historial_eventos_admin_screen.dart';
import 'package:frontend/screens/administrador/particiones_admin_screen.dart';
import 'package:frontend/screens/administrador/sucursales_admin_screen.dart';
import 'package:frontend/services/geografia_service.dart';
import 'package:frontend/services/gerente/sucursal_service.dart';
import 'package:frontend/state/controlador_sesion.dart';
import 'package:frontend/widgets/argos_layout.dart';
import 'package:frontend/widgets/datos_sucursal.dart';
import 'package:frontend/widgets/horario_semanal.dart';
import 'package:material_ui/material_ui.dart';

class DatosHorariosAdminScreen extends StatefulWidget {
  const DatosHorariosAdminScreen({
    super.key,
    required this.controlador,
    required this.nombreSucursal,
    required this.sucursalId,
  });

  final ControladorSesion controlador;
  final String nombreSucursal;
  final int sucursalId;

  @override
  State<DatosHorariosAdminScreen> createState() =>
      _DatosHorariosAdminScreenState();
}

typedef _Ubicacion = ({int municipioId, String nombre});

class _DatosHorariosAdminScreenState extends State<DatosHorariosAdminScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _calle = TextEditingController();
  final _numero = TextEditingController();
  final _colonia = TextEditingController();
  final _cp = TextEditingController();

  late final _servicio = SucursalService(token: widget.controlador.token ?? '');
  DatosSucursal? _sucursal;
  _Ubicacion? _ubicacionEditada;
  List<DiaHorario> _horario = [];
  String _zonaHoraria = 'America/Mexico_City';
  String? _error;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    _cargarSucursal();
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

  Future<void> _cargarSucursal() async {
    setState(() => _error = null);
    try {
      final sucursal = await _servicio.obtener(widget.sucursalId);
      if (!mounted) return;
      setState(() {
        _aplicarDatos(sucursal);
        _horario = sucursal.horario;
      });
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.mensaje);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'No se pudieron cargar los datos de la sucursal.',
        );
      }
    }
  }

  void _aplicarDatos(DatosSucursal sucursal) {
    _sucursal = sucursal;
    _nombre.text = sucursal.nombre;
    _calle.text = sucursal.calle;
    _numero.text = sucursal.numero;
    _colonia.text = sucursal.colonia;
    _cp.text = sucursal.cp;
    _zonaHoraria = sucursal.zonaHoraria;
    _ubicacionEditada = null;
  }

  Future<void> _elegirMunicipio() async {
    final ubicacion = await showDialog<_Ubicacion>(
      context: context,
      builder: (_) => _SelectorMunicipio(
        servicio: GeografiaService(token: widget.controlador.token ?? ''),
      ),
    );
    if (mounted && ubicacion != null) {
      setState(() => _ubicacionEditada = ubicacion);
    }
  }

  String? _cambio(TextEditingController campo, String original) {
    final nuevo = campo.text.trim();
    return nuevo == original ? null : nuevo;
  }

  Future<void> _guardarDatos(DatosSucursal sucursal) async {
    if (!_formKey.currentState!.validate()) return;
    final municipioId = _ubicacionEditada?.municipioId;
    await _aplicarCambio(
      titulo: '¿Guardar los cambios de la sucursal?',
      confirmacion: 'Se actualizarán los datos de ${sucursal.nombre}.',
      aplicar: () async {
        final actualizada = await _servicio.actualizarDatos(
          sucursal.id,
          nombre: _cambio(_nombre, sucursal.nombre),
          calle: _cambio(_calle, sucursal.calle),
          numero: _cambio(_numero, sucursal.numero),
          colonia: _cambio(_colonia, sucursal.colonia),
          cp: _cambio(_cp, sucursal.cp),
          municipioId: municipioId == sucursal.municipioId ? null : municipioId,
        );
        if (mounted) setState(() => _aplicarDatos(actualizada));
        return 'Los datos de la sucursal se actualizaron.';
      },
    );
  }

  Future<void> _guardarHorario() async {
    await _aplicarCambio(
      titulo: '¿Guardar el horario?',
      confirmacion: 'Se actualizará el horario semanal de la sucursal.',
      aplicar: () async {
        final horario = await _servicio.actualizarHorario(
          widget.sucursalId,
          _horario,
        );
        if (mounted) setState(() => _horario = horario);
        return 'El horario semanal se actualizó.';
      },
    );
  }

  Future<void> _cambiarEstado(DatosSucursal sucursal) async {
    final activar = sucursal.estado != 'activa';
    await _aplicarCambio(
      titulo: activar ? '¿Activar la sucursal?' : '¿Desactivar la sucursal?',
      confirmacion: activar
          ? 'La sucursal quedará activa.'
          : 'La sucursal quedará inactiva.',
      aplicar: () async {
        final resultado = await _servicio.actualizarEstado(
          sucursal.id,
          activa: activar,
        );
        if (mounted) setState(() => _sucursal = resultado.sucursal);
        final mensaje = activar
            ? 'La sucursal quedó activa.'
            : 'La sucursal quedó inactiva.';
        return [mensaje, ?resultado.advertencia].join('\n');
      },
    );
  }

  Future<void> _aplicarCambio({
    required String titulo,
    required String confirmacion,
    required Future<String> Function() aplicar,
  }) async {
    if (_guardando) return;
    final confirmado = await ArgosDialogo.mostrarConfirmacion(
      context,
      titulo: titulo,
      mensaje: confirmacion,
    );
    if (!mounted || !confirmado || _guardando) return;
    setState(() => _guardando = true);

    String mensaje;
    var guardado = false;
    try {
      mensaje = await aplicar();
      guardado = true;
    } on ApiException catch (error) {
      mensaje = error.mensaje;
    } catch (_) {
      mensaje = 'No se pudo confirmar el resultado. Vuelve a abrir la ficha para consultar los datos actuales.';
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
    if (!mounted) return;
    await ArgosDialogo.mostrar(
      context,
      titulo: guardado ? 'Cambios guardados' : 'No se pudo guardar',
      mensaje: mensaje,
      tipo: guardado ? TipoDialogoArgos.exito : TipoDialogoArgos.error,
    );
  }

  @override
  Widget build(BuildContext context) {
    final sucursal = _sucursal;
    final nombreSucursal = sucursal?.nombre ?? widget.nombreSucursal;
    final error = _error;

    return AdminBaseStructure(
      controlador: widget.controlador,
      tipo: AdminSidebarTipo.sucursal,
      itemActivoSucursal: 4,
      nombreSucursal: nombreSucursal,
      sucursalId: widget.sucursalId,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(32, 32, 32, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextButton.icon(
              onPressed: _guardando
                  ? null
                  : () => SucursalesAdminScreen.volverAlListado(
                      context,
                      widget.controlador,
                    ),
              icon: const Icon(Icons.arrow_back, size: 18),
              label: const Text('Volver a sucursales'),
            ),
            const SizedBox(height: 12),
            const Text(
              'Datos y horarios',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '$nombreSucursal · Datos locales y horario de operación',
              style: const TextStyle(fontSize: 13, color: kTextoSecundario),
            ),
            const SizedBox(height: 14),
            if (error != null) ...[
              Text(error),
              TextButton(
                onPressed: _cargarSucursal,
                child: const Text('Reintentar'),
              ),
            ] else if (sucursal == null)
              const Center(child: CircularProgressIndicator())
            else ...[
              if (sucursal.estado == 'activa')
                const BadgeVerde(texto: 'Sucursal activa')
              else
                const BadgeRojo(texto: 'Sucursal inactiva'),
              const SizedBox(height: 20),
              IgnorePointer(
                ignoring: _guardando,
                child: TarjetaDatosSucursal(
                  formKey: _formKey,
                  nombre: _nombre,
                  calle: _calle,
                  numero: _numero,
                  colonia: _colonia,
                  cp: _cp,
                  zonaHoraria: _zonaHoraria,
                  onZonaHorariaCambiada: (valor) {
                    if (valor != null) setState(() => _zonaHoraria = valor);
                  },
                ),
              ),
              const SizedBox(height: 20),
              IgnorePointer(
                ignoring: _guardando,
                child: TarjetaHorarioSemanal(
                  horario: _horario,
                  onGuardado: _guardarHorario,
                ),
              ),
              const SizedBox(height: 20),
              _tarjetaUbicacion(sucursal),
              const SizedBox(height: 24),
              _acciones(sucursal),
            ],
          ],
        ),
      ),
    );
  }

  Widget _tarjetaUbicacion(DatosSucursal sucursal) {
    return _Tarjeta(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Municipio y estado', style: _tituloTarjeta),
          const SizedBox(height: 8),
          Text(_ubicacionEditada?.nombre ?? sucursal.ubicacion),
          TextButton(
            onPressed: _guardando ? null : _elegirMunicipio,
            child: const Text('Cambiar municipio'),
          ),
        ],
      ),
    );
  }

  Widget _acciones(DatosSucursal sucursal) {
    final controlador = widget.controlador;
    return Wrap(
      spacing: 12,
      runSpacing: 10,
      children: [
        BotonGuardarDatosSucursal(
          onPressed: _guardando ? null : () => _guardarDatos(sucursal),
        ),
        OutlinedButton(
          onPressed: _guardando ? null : () => _cambiarEstado(sucursal),
          child: Text(
            sucursal.estado == 'activa'
                ? 'Desactivar sucursal'
                : 'Activar sucursal',
          ),
        ),
        OutlinedButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ContactosAdminScreen(
                controlador: controlador,
                nombreSucursal: sucursal.nombre,
                sucursalId: sucursal.id,
              ),
            ),
          ),
          child: const Text('Contactos'),
        ),
        OutlinedButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ParticionesAdminScreen(
                controlador: controlador,
                nombreSucursal: sucursal.nombre,
                sucursalId: sucursal.id,
              ),
            ),
          ),
          child: const Text('Zonas y equipos'),
        ),
        OutlinedButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) =>
                  HistorialEventosAdminScreen(controlador: controlador),
            ),
          ),
          child: const Text('Ver historial'),
        ),
      ],
    );
  }
}

const _tituloTarjeta = TextStyle(fontSize: 16, fontWeight: FontWeight.bold);

class _Tarjeta extends StatelessWidget {
  const _Tarjeta({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: const Color(0xFFE5E7EB)),
    ),
    child: child,
  );
}

class _SelectorMunicipio extends StatefulWidget {
  const _SelectorMunicipio({required this.servicio});
  final GeografiaService servicio;

  @override
  State<_SelectorMunicipio> createState() => _SelectorMunicipioState();
}

class _SelectorMunicipioState extends State<_SelectorMunicipio> {
  late Future<List<EstadoGeo>> _estados = widget.servicio.listarEstados();
  Future<List<MunicipioGeo>>? _municipios;
  EstadoGeo? _estado;
  MunicipioGeo? _municipio;

  void _elegirEstado(EstadoGeo? estado) {
    if (estado == null) return;
    setState(() {
      _estado = estado;
      _municipio = null;
      _municipios = widget.servicio.listarMunicipios(estado.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final estado = _estado;
    final municipio = _municipio;
    return AlertDialog(
      title: const Text('Cambiar municipio'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _catalogo<EstadoGeo>(
            futuro: _estados,
            etiqueta: 'Estado',
            seleccion: estado,
            nombre: (estado) => estado.nombre,
            alCambiar: _elegirEstado,
            reintentar: () => setState(() {
              _estados = widget.servicio.listarEstados();
            }),
          ),
          if (estado != null) ...[
            const SizedBox(height: 16),
            _catalogo<MunicipioGeo>(
              key: ValueKey(estado.id),
              futuro: _municipios!,
              etiqueta: 'Municipio',
              seleccion: municipio,
              nombre: (municipio) => municipio.nombre,
              alCambiar: (municipio) => setState(() => _municipio = municipio),
              reintentar: () => _elegirEstado(estado),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: estado == null || municipio == null
              ? null
              : () {
                  Navigator.pop<_Ubicacion>(context, (
                    municipioId: municipio.id,
                    nombre: '${municipio.nombre}, ${estado.nombre}',
                  ));
                },
          child: const Text('Seleccionar'),
        ),
      ],
    );
  }

  Widget _catalogo<T>({
    Key? key,
    required Future<List<T>> futuro,
    required String etiqueta,
    required T? seleccion,
    required String Function(T) nombre,
    required ValueChanged<T?> alCambiar,
    required VoidCallback reintentar,
  }) => FutureBuilder<List<T>>(
    key: key,
    future: futuro,
    builder: (context, resultado) {
      if (resultado.connectionState != ConnectionState.done) {
        return const LinearProgressIndicator();
      }
      final opciones = resultado.data ?? [];
      if (opciones.isEmpty) {
        return TextButton(
          onPressed: reintentar,
          child: const Text('No se cargó el catálogo. Reintentar'),
        );
      }
      return DropdownButtonFormField<T>(
        initialValue: seleccion,
        isExpanded: true,
        decoration: InputDecoration(labelText: etiqueta),
        items: [
          for (final opcion in opciones)
            DropdownMenuItem<T>(
              value: opcion,
              child: Text(nombre(opcion), overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: alCambiar,
      );
    },
  );
}
