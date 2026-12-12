import 'package:flutter/foundation.dart';

// Resumen de un operador para mostrar en la tabla.
// reemplazar por un DTO real del API.
class ResumenOperador {
  const ResumenOperador({
    required this.id,
    required this.nombre,
    required this.apellido,
    required this.identificador,
    required this.rol,
    required this.sucursal,
    required this.estado,
  });

  final String id;
  final String nombre;
  final String apellido;
  final String identificador;
  final String rol;
  final String sucursal;

  // 'Activo' | 'Inactivo' | 'Bloqueado'
  final String estado;
}

// Controlador del listado de operadores del gerente.
//  recibir OperadorService por inyección.
class ControladorOperadores extends ChangeNotifier {
  // true mientras se realiza una operación asíncrona.
  bool cargando = false;

  // Lista completa sin filtros, cargada una sola vez.
  List<ResumenOperador> _todos = [];

  // Lista filtrada que muestra la tabla.
  List<ResumenOperador> operadoresFiltrados = [];

  // Operador seleccionado para abrir su ficha; null si ninguno.
  ResumenOperador? seleccionado;

  // Mensaje de error; null si no hay error.
  String? mensajeError;

  // Carga la lista completa de operadores de la sucursal.
  //  usar OperadorService para petición real.
  Future<void> cargarOperadores() async {
    cargando = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 200));

    _todos = const [
      ResumenOperador(
        id: '1', nombre: 'Ana', apellido: 'Pérez',
        identificador: 'OP-001', rol: 'Operador',
        sucursal: 'Centro', estado: 'Activo',
      ),
      ResumenOperador(
        id: '2', nombre: 'Luis', apellido: 'Ramírez',
        identificador: 'OP-002', rol: 'Operador',
        sucursal: 'Centro', estado: 'Activo',
      ),
    ];

    operadoresFiltrados = [..._todos];
    cargando            = false;
    notifyListeners();
  }

  // Filtra la lista en memoria por nombre/identificador y por estado.
  // Si estado es 'Todos' o vacío, no filtra por estado.
  void filtrar(String nombre, String estado) {
    final n = nombre.trim().toLowerCase();
    final e = estado.trim();

    operadoresFiltrados = _todos.where((op) {
      final coincideNombre = n.isEmpty ||
          op.nombre.toLowerCase().contains(n) ||
          op.apellido.toLowerCase().contains(n) ||
          op.identificador.toLowerCase().contains(n);
      final coincideEstado = e.isEmpty || e == 'Todos' || op.estado == e;
      return coincideNombre && coincideEstado;
    }).toList();

    notifyListeners();
  }

  // Marca un operador como seleccionado para navegar a su ficha.
  void seleccionar(ResumenOperador operador) {
    seleccionado = operador;
    notifyListeners();
  }
}
