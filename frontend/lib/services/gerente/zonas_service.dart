class ZonasService {
  ZonasService();

  // Particiones 
  Future<List<Map<String, dynamic>>> obtenerParticiones(
    String sucursalId,
  ) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return [
      {'id': '1', 'nombre': 'Partición 01', 'numeroCuenta': '0001', 'activa': true},
      {'id': '2', 'nombre': 'Partición 02', 'numeroCuenta': '0002', 'activa': true},
    ];
  }

  //  Zonas 
  Future<List<Map<String, dynamic>>> obtenerZonas(
    String sucursalId, {
    String? particionId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return [
      {
        'id':          '3',
        'numero':      '03',
        'nombre':      'Acceso principal',
        'activa':      true,
        'sensores':    1,
        'camaras':     2,
        'particionId': '1',
      },
      {
        'id':          '4',
        'numero':      '04',
        'nombre':      'Almacén',
        'activa':      true,
        'sensores':    1,
        'camaras':     0,
        'particionId': '1',
      },
    ];
  }

  // Sensores 
  Future<List<Map<String, dynamic>>> obtenerSensores(
    String sucursalId,
    String zonaId,
  ) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return [
      {
        'id':            '1',
        'etiqueta':      'Sensor de movimiento',
        'tipo':          'Movimiento',
        'identificador': '5-04',
        'estado':        'Activo',
      },
    ];
  }

  // Crea un nuevo sensor en la zona indicada.
  Future<void> crearSensor(
    String sucursalId,
    String zonaId,
    Map<String, dynamic> datos,
  ) async {
    await Future.delayed(const Duration(milliseconds: 300));
  }

  // Edita un sensor existente.
  Future<void> editarSensor(
    String sucursalId,
    String zonaId,
    String sensorId,
    Map<String, dynamic> datos,
  ) async {
    await Future.delayed(const Duration(milliseconds: 300));
  }

  //  Cámaras 
Future<void> crearCamara(
    String sucursalId,
    String zonaId,
    Map<String, dynamic> datos,
  ) async {
    await Future.delayed(const Duration(milliseconds: 300));
  }

  // Edita una cámara existente.
  Future<void> editarCamara(
    String sucursalId,
    String zonaId,
    String camaraId,
    Map<String, dynamic> datos,
  ) async {
    await Future.delayed(const Duration(milliseconds: 300));
  }
}
