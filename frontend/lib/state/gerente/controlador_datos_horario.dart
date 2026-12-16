import 'package:flutter/foundation.dart';
import 'package:frontend/services/gerente/sucursal_service.dart';

// Controlador de datos, horario semanal y descansos de la sucursal asignada.
class ControladorDatosHorario extends ChangeNotifier {
  ControladorDatosHorario({required this.token, required this.sucursalId})
    : _service = SucursalService(token: token);

  final String token;
  final int sucursalId;
  final SucursalService _service;

  bool cargando = false;
  String? error;

  DatosSucursal? sucursal;
  List<DiaHorario> horario = [];
  List<FechaDescanso> descansos = [];

  // Carga la sucursal con su horario y la lista de descansos recurrentes.
  Future<void> cargar() async {
    cargando = true;
    error = null;
    notifyListeners();

    try {
      sucursal = await _service.obtener(sucursalId);
      horario = sucursal!.horario;
      descansos = await _service.obtenerDescansos(sucursalId);
    } on ApiException catch (e) {
      error = e.mensaje;
    } catch (_) {
      error = 'Ocurrió un error inesperado.';
    }

    cargando = false;
    notifyListeners();
  }

  // Guarda los datos locales editables de la sucursal.
  Future<String?> guardarDatos({
    required String nombre,
    required String calle,
    required String numero,
    required String colonia,
    required String cp,
  }) async {
    try {
      await _service.actualizarDatos(
        sucursalId,
        nombre: nombre.trim(),
        calle: calle.trim(),
        numero: numero.trim(),
        colonia: colonia.trim(),
        cp: cp.trim(),
      );
      await cargar();
      return null;
    } on ApiException catch (e) {
      return e.mensaje;
    } catch (_) {
      return 'Ocurrió un error inesperado.';
    }
  }

  // Guarda el horario semanal completo (los 7 días).
  Future<String?> guardarHorario(List<DiaHorario> dias) async {
    try {
      horario = await _service.actualizarHorario(sucursalId, dias);
      return null;
    } on ApiException catch (e) {
      return e.mensaje;
    } catch (_) {
      return 'Ocurrió un error inesperado.';
    }
  }

  // Reemplaza la lista completa de descansos recurrentes.
  Future<String?> guardarDescansos(List<FechaDescanso> fechas) async {
    try {
      await _service.actualizarDescansos(sucursalId, fechas);
      descansos = fechas;
      return null;
    } on ApiException catch (e) {
      return e.mensaje;
    } catch (_) {
      return 'Ocurrió un error inesperado.';
    }
  }
}
