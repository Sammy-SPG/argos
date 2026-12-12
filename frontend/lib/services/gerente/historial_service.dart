// Filtros para consultar el historial de eventos.
class FiltrosHistorial {
  const FiltrosHistorial({
    this.sucursalId,
    this.estado,
    this.tipo,
    this.desde,
    this.hasta,
    this.buscar,
  });

  // ID de la sucursal a filtrar; null = todas.
  final String? sucursalId;

  // Estado del evento: 'Pendiente' | 'En atención' | 'Confirmado' | 'Resuelto' | 'Descartado'; null = todos.
  final String? estado;

  // Tipo de evento: 'Alerta' | 'Incidente' | 'Emergencia'; null = todos.
  final String? tipo;

  // Fecha de inicio del rango en formato dd/MM/yyyy.
  final String? desde;

  // Fecha de fin del rango en formato dd/MM/yyyy.
  final String? hasta;

  // Texto libre para buscar por identificador o anomalía.
  final String? buscar;
}

// Servicio de historial de eventos para el gerente.
// TODO: usar token Bearer en cada petición.
class HistorialService {
  const HistorialService({required this.token});

  final String token;

  // Devuelve la lista de eventos aplicando filtros.
  // TODO: GET /sucursales/:id/eventos con los filtros como query params.
  Future<List<dynamic>> obtenerEventos(FiltrosHistorial filtros) async {
    throw UnimplementedError('obtenerEventos no implementado');
  }

  // Devuelve el historial de auditoría de la sucursal.
  // TODO: GET /sucursales/:id/eventos/historial
  Future<List<dynamic>> obtenerActividad(String sucursalId) async {
    throw UnimplementedError('obtenerActividad no implementado');
  }
}
