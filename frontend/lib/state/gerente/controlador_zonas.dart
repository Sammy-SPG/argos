import 'package:flutter/foundation.dart';

// Controlador de particiones, zonas, sensores y cámaras del gerente.
//  recibir ZonasService por inyección.
class ControladorZonas extends ChangeNotifier {
  // true mientras se realiza una operación asíncrona.
  bool cargando = false;

  // Mensaje de error; null si no hay error.
  String? mensajeError;

  // Particiones de la sucursal activa.
  //  reemplazar dynamic por ParticionDto.
  List<Map<String, dynamic>> particiones = [];

  // Zonas cargadas, opcionalmente filtradas por partición.
  //  reemplazar dynamic por ZonaDto.
  List<Map<String, dynamic>> zonas = [];

  // Sensores de la zona seleccionada.
  //  reemplazar dynamic por SensorDto.
  List<Map<String, dynamic>> sensores = [];

  // Carga las particiones de la sucursal.
  //  particiones = await _service.obtenerParticiones(sucursalId)
  Future<void> cargarParticiones(String sucursalId) async {
    cargando = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 200));

    particiones = [
      {'id': '1', 'nombre': 'Partición 01', 'numeroCuenta': '0001', 'activa': true, 'zonas': 2},
      {'id': '2', 'nombre': 'Partición 02', 'numeroCuenta': '0002', 'activa': true, 'zonas': 1},
    ];

    cargando = false;
    notifyListeners();
  }

  // Carga las zonas. Si particionId es null, devuelve todas las de la sucursal.
  //  zonas = await _service.obtenerZonas(sucursalId, particionId: particionId)
  Future<void> cargarZonas(String sucursalId, {String? particionId}) async {
    cargando = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 200));

    zonas = [
      {'id': '3', 'numero': '03', 'nombre': 'Acceso principal', 'activa': true, 'sensores': 1, 'camaras': 2},
      {'id': '4', 'numero': '04', 'nombre': 'Almacén',          'activa': true, 'sensores': 1, 'camaras': 0},
    ];

    cargando = false;
    notifyListeners();
  }

  // Carga los sensores de una zona.
  //  sensores = await _service.obtenerSensores(sucursalId, zonaId)
  Future<void> cargarSensores(String sucursalId, String zonaId) async {
    cargando = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 200));

    sensores = [
      {'id': '1', 'etiqueta': 'Sensor de movimiento', 'tipo': 'Movimiento', 'identificador': '5-04', 'estado': 'Activo'},
    ];

    cargando = false;
    notifyListeners();
  }

  // Crea un sensor en la zona y recarga la lista.
  // datos: { etiqueta, tipo, identificador, numeroSerie?, estado }
  //  await _service.crearSensor(sucursalId, zonaId, datos)
  Future<void> crearSensor(String sucursalId, String zonaId, Map<String, dynamic> datos) async {
    cargando = true;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 300));
    cargando = false;
    notifyListeners();
  }

  // Crea una cámara en la zona.
  // datos: { identificador, direccion, urlTransmision, prioridad, estado }
  //  await _service.crearCamara(sucursalId, zonaId, datos)
  Future<void> crearCamara(String sucursalId, String zonaId, Map<String, dynamic> datos) async {
    cargando = true;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 300));
    cargando = false;
    notifyListeners();
  }
}
