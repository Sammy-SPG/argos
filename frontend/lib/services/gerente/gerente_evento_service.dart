
class GerenteEventoService {
  const GerenteEventoService({required this.token});

  // Token Bearer de la sesión activa del gerente.
  final String token;

  //  Consultas 
  // Devuelve los eventos pendientes sin encargado de la sucursal del gerente.
  Future<List<dynamic>> listarEventosPendientes() async {
    // TODO: implementar
    throw UnimplementedError('listarEventosPendientes no implementado');
  }

  // Devuelve los eventos confirmados sin encargado de la sucursal del gerente.
  Future<List<dynamic>> listarEventosConfirmados() async {
    throw UnimplementedError('listarEventosConfirmados no implementado');
  }

  // Devuelve los eventos recientes de la sucursal (para el dashboard).
  Future<List<dynamic>> listarEventosRecientes() async {
    throw UnimplementedError('listarEventosRecientes no implementado');
  }

  //  Acciones 

  // El gerente toma la atención del evento con [idEvento].
  Future<void> tomarAtencion(int idEvento) async {
    throw UnimplementedError('tomarAtencion no implementado');
  }

  // El gerente libera la atención del evento con [idEvento].
  Future<void> liberarAtencion(int idEvento) async {
    throw UnimplementedError('liberarAtencion no implementado');
  }

  // El gerente confirma el incidente del evento con [idEvento].
  Future<void> confirmarEvento(int idEvento, String motivo) async {
    throw UnimplementedError('confirmarEvento no implementado');
  }

  /// El gerente descarta el evento con [idEvento] como falsa alarma.
  
  Future<void> descartarEvento(int idEvento, String motivo) async {
    throw UnimplementedError('descartarEvento no implementado');
  }

  /// El gerente resuelve el evento con [idEvento].
 
  Future<void> resolverEvento(int idEvento, String motivo) async {
    throw UnimplementedError('resolverEvento no implementado');
  }
}
