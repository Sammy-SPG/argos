import 'package:flutter/foundation.dart';

// Controlador de estado para los datos y el horario de la sucursal.
class ControladorDatosHorario extends ChangeNotifier {
  //  Estado público 

  // true mientras se realiza una operación asíncrona.
  bool cargando = false;

  // Mensaje de error, o null si no hay error.
  String? mensajeError;

  // Datos actuales de la sucursal cargados desde el API.
  dynamic sucursal;

  // Lista de filas del horario semanal.
  List<Map<String, dynamic>> horario = [];

  //  Métodos públicos 

  // Carga los datos básicos y el horario de la sucursal.
  Future<void> cargarDatos(String sucursalId) async {
    cargando = true;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 200));

    // Datos de ejemplo
    sucursal = {
      'id':          sucursalId,
      'nombre':      'Centro',
      'direccion':   'Calle de ejemplo, #100',
      'ciudad':      'Ciudad de México',
      'zonaHoraria': 'America/Mexico_City',
      'activa':      true,
    };
    horario = [
      {
        'dias':     'Lunes a viernes',
        'apertura': '09:00',
        'cierre':   '18:00',
        'tipo':     'Laborable',
      },
      {
        'dias':     'Sábado',
        'apertura': '09:00',
        'cierre':   '14:00',
        'tipo':     'Laborable',
      },
      {
        'dias':     'Domingo',
        'apertura': null,
        'cierre':   null,
        'tipo':     'No laborable',
      },
    ];

    cargando = false;
    notifyListeners();
  }

  // Guarda los cambios de los datos básicos de la sucursal.
  Future<void> guardarCambios(Map<String, dynamic> datos) async {
    cargando = true;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 300));

    cargando = false;
    notifyListeners();
  }

  // Desactiva la sucursal.
  Future<void> desactivarSucursal() async {
    cargando = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 300));

    cargando = false;
    notifyListeners();
  }

  // Recarga únicamente el horario semanal.
  Future<void> cargarHorario(String sucursalId) async {
    cargando = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 200));

    cargando = false;
    notifyListeners();
  }

  // Actualiza el horario semanal de la sucursal.
  Future<void> editarHorario(List<Map<String, dynamic>> dias) async {
    cargando = true;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 300));
    horario  = dias;
    cargando = false;
    notifyListeners();
  }
}
