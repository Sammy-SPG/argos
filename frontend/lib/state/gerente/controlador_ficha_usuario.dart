import 'package:flutter/foundation.dart';

// Controlador de la ficha individual de un operador.
// TODO: recibir OperadorService por inyección.
class ControladorFichaUsuario extends ChangeNotifier {
  // true mientras se realiza una operación asíncrona.
  bool cargando = false;

  // Datos del usuario cargados desde el API; null hasta llamar a cargar().
  // TODO: reemplazar dynamic por un DTO real.
  dynamic usuario;

  // Mensaje de error; null si no hay error.
  String? mensajeError;

  // true si la cuenta tiene un bloqueo temporal vigente.
  bool tieneBloqueoVigente = false;

  // Carga los datos del operador con [idUsuario].
  Future<void> cargar(String idUsuario) async {
    cargando = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 200));

    usuario             = {'nombre': 'Ana', 'apellido': 'Pérez', 'id': idUsuario};
    tieneBloqueoVigente = true;
    cargando            = false;
    notifyListeners();
  }

  // Guarda los cambios de los datos del operador.
  Future<void> guardarCambios(Map<String, dynamic> datos) async {
    cargando = true;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 300));
    cargando = false;
    notifyListeners();
  }

  // Desactiva la cuenta del operador.
  Future<void> desactivarCuenta() async {
    cargando = true;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 300));
    cargando = false;
    notifyListeners();
  }

  // Reactiva la cuenta del operador.
  Future<void> reactivarCuenta() async {
    cargando = true;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 300));
    cargando = false;
    notifyListeners();
  }

  // Desbloquea manualmente el acceso. El motivo queda registrado en la cuenta.
  Future<void> desbloquearCuenta(String motivo) async {
    cargando = true;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 300));
    tieneBloqueoVigente = false;
    cargando            = false;
    notifyListeners();
  }
}
