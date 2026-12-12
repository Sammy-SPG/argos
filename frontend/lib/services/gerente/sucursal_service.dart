class SucursalService {
  SucursalService();

  // Datos básicos 

  // Obtiene los datos básicos de la sucursal.
  Future<Map<String, dynamic>> obtenerDatosSucursal(String sucursalId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return {
      'id':          sucursalId,
      'nombre':      'Centro',
      'direccion':   'Calle de ejemplo, #100',
      'ciudad':      'Ciudad de México',
      'zonaHoraria': 'America/Mexico_City',
    };
  }

  // Actualiza los datos básicos de la sucursal (nombre, dirección, ciudad).
  Future<void> actualizarDatos(
    String sucursalId,
    Map<String, dynamic> datos,
  ) async {
    await Future.delayed(const Duration(milliseconds: 300));
  }

  // Desactiva la sucursal (cambia su estado a inactivo).
  Future<void> desactivarSucursal(String sucursalId) async {
    await Future.delayed(const Duration(milliseconds: 300));
  }

  // Horario semanal 
  // Obtiene el horario semanal de la sucursal.
  Future<List<Map<String, dynamic>>> obtenerHorario(String sucursalId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return [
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
  }

  // Actualiza el horario semanal completo de la sucursal.
  Future<void> actualizarHorario(
    String sucursalId,
    List<Map<String, dynamic>> dias,
  ) async {
    await Future.delayed(const Duration(milliseconds: 300));
  }

  // Descansos (días no laborables) 
  Future<List<String>> obtenerDescansos(String sucursalId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return [];
  }

  // Actualiza la lista de descansos de la sucursal.
  Future<void> actualizarDescansos(
    String sucursalId,
    List<String> fechas,
  ) async {
    await Future.delayed(const Duration(milliseconds: 300));
  }
}
