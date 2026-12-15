import 'package:flutter/foundation.dart';
import 'package:frontend/services/gerente/operador_service.dart';

// Controlador del listado de operadores de la sucursal del gerente.
class ControladorOperadores extends ChangeNotifier {
  ControladorOperadores({required this.token, required this.sucursalId})
    : _service = OperadorService(token: token);

  final String token;
  final int sucursalId;
  final OperadorService _service;

  bool cargando = false;
  List<OperadorResumen> operadores = [];
  String? error;

  // Lista de operadores/usuarios según alcance.
  // Si sucursalId == 0 el llamante es administrador (alcance global):
  // no se envía sucursalId al controlador y el backend devuelve todos.
  Future<void> cargar({String busqueda = '', String estado = 'Todos'}) async {
    cargando = true;
    error = null;
    notifyListeners();

    final texto = busqueda.trim();
    final pareceIdentificador =
        texto.isNotEmpty && RegExp(r'^[A-Za-z0-9\-]+$').hasMatch(texto);

    try {
      operadores = await _service.listar(
        nombre: pareceIdentificador ? null : (texto.isEmpty ? null : texto),
        numeroControl: pareceIdentificador ? texto : null,
        estado: estado,
      );
    } on ApiException catch (e) {
      error = e.mensaje;
      operadores = [];
    } catch (_) {
      error = 'Ocurrió un error inesperado.';
      operadores = [];
    }

    cargando = false;
    notifyListeners();
  }

  // Registra un operador nuevo en la sucursal de la sesión.
  // Devuelve null cuando todo salió bien si no, el mensaje de error.
  Future<String?> registrar({
    required String nombre,
    required String apellido,
    required String numeroControl,
    required String contrasena,
  }) async {
    try {
      await _service.crear(
        nombre: nombre,
        apellido: apellido,
        numeroControl: numeroControl,
        contrasena: contrasena,
        sucursalId: sucursalId,
      );
      return null;
    } on ApiException catch (e) {
      return e.mensaje;
    } catch (_) {
      return 'Ocurrió un error inesperado.';
    }
  }
}
