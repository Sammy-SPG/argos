class OperadorService {
  const OperadorService({required this.token});

  // Token Bearer de la sesión activa del gerente.
  final String token;

  // Consultas 

  // Devuelve la lista de operadores de la sucursal del gerente.
  Future<List<dynamic>> listarOperadores() async {
    throw UnimplementedError('listarOperadores no implementado');
  }

  // Devuelve la ficha completa del operador con [idUsuario].
  Future<dynamic> obtenerOperador(String idUsuario) async {
    throw UnimplementedError('obtenerOperador no implementado');
  }

  // Acciones 

  /// Actualiza nombre, apellido, identificador y/o rol del operador.
  Future<void> actualizarDatos(String idUsuario, Map<String, dynamic> datos) async {
    throw UnimplementedError('actualizarDatos no implementado');
  }

  // Desactiva la cuenta del operador con [idUsuario].
  Future<void> desactivarCuenta(String idUsuario) async {
    throw UnimplementedError('desactivarCuenta no implementado');
  }

  // Reactiva la cuenta del operador con [idUsuario].
  Future<void> reactivarCuenta(String idUsuario) async {
    throw UnimplementedError('reactivarCuenta no implementado');
  }

  // Desbloquea el acceso del operador con [idUsuario].
  Future<void> desbloquearCuenta(String idUsuario, String motivo) async {
    throw UnimplementedError('desbloquearCuenta no implementado');
  }
}
