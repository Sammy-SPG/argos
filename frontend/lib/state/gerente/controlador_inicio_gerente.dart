import 'package:flutter/foundation.dart';

// Estados posibles de la carga de datos.
enum EstadoCarga { inicial, cargando, cargado, error }

// Controlador del dashboard del gerente.
//  recibir GerenteEventoService por inyección.
class ControladorInicioGerente extends ChangeNotifier {
  // Fase actual de la carga.
  EstadoCarga estado = EstadoCarga.inicial;

  // Eventos pendientes sin encargado.
  //  GET /gerente/eventos?estado=pendiente&sinEncargado=true
  int pendientesSinEncargado = 0;

  // Eventos confirmados sin encargado.
  //  GET /gerente/eventos?estado=confirmado&sinEncargado=true
  int confirmadosSinEncargado = 0;

  // Lista de eventos recientes para la tabla del dashboard.
  //  GET /gerente/eventos/recientes
  List<dynamic> eventosRecientes = [];

  // Mensaje de error; null si no hay error.
  String? mensajeError;

  // Carga las métricas y los eventos recientes.
  //  usar GerenteEventoService para peticiones reales.
  Future<void> cargarDatos() async {
    estado = EstadoCarga.cargando;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 200));

    pendientesSinEncargado  = 2;
    confirmadosSinEncargado = 1;
    eventosRecientes        = [];

    estado = EstadoCarga.cargado;
    notifyListeners();
  }
}
