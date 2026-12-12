import 'package:flutter/foundation.dart';
import 'package:frontend/services/gerente/historial_service.dart';

// Resumen de un evento para la tabla del historial.
// TODO: reemplazar por DTO del API.
class ResumenEvento {
  const ResumenEvento({
    required this.id,
    required this.fecha,
    required this.sucursal,
    required this.anomalia,
    required this.estado,
  });

  final String id;
  final String fecha;
  final String sucursal;
  final String anomalia;

  // 'Pendiente' | 'En atención' | 'Confirmado' | 'Resuelto' | 'Descartado'
  final String estado;
}

// Entrada del registro de auditoría de eventos.
// TODO: reemplazar por DTO del API.
class EntradaActividad {
  const EntradaActividad({
    required this.fecha,
    required this.usuario,
    required this.accion,
    required this.idEvento,
  });

  final String fecha;
  final String usuario;
  final String accion;
  final String idEvento;
}

// Controlador del historial de eventos y la actividad de auditoría.
// TODO: recibir HistorialService por inyección.
class ControladorHistorial extends ChangeNotifier {
  // true mientras se realiza una carga asíncrona.
  bool cargando = false;

  // Eventos filtrados para mostrar en la tabla.
  List<ResumenEvento> eventos = [];

  // Entradas de auditoría.
  List<EntradaActividad> actividad = [];

  // Mensaje de error; null si no hay error.
  String? mensajeError;

  // Carga los eventos del historial aplicando los filtros dados.
  Future<void> cargarEventos(FiltrosHistorial filtros) async {
    cargando = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 200));

    eventos = const [
      ResumenEvento(id: '1042', fecha: '31 octubre 2026, 18:42 h', sucursal: 'Centro', anomalia: 'Intrusión',       estado: 'Pendiente'),
      ResumenEvento(id: '1041', fecha: '31 octubre 2026, 10:45 h', sucursal: 'Centro', anomalia: 'Falla del sistema', estado: 'Resuelto'),
    ];

    cargando = false;
    notifyListeners();
  }

  // Carga el registro de actividad/auditoría de la sucursal.
  Future<void> cargarActividad(String sucursalId) async {
    cargando = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 200));

    actividad = const [
      EntradaActividad(fecha: '31/10/2026 · 18:42 h', usuario: 'Sistema',           accion: 'Evento registrado', idEvento: '1042'),
      EntradaActividad(fecha: '31/10/2026 · 10:46 h', usuario: 'Ana Pérez · OP-001', accion: 'Tomó la atención', idEvento: '1041'),
      EntradaActividad(fecha: '31/10/2026 · 10:55 h', usuario: 'Ana Pérez · OP-001', accion: 'Evento resuelto',  idEvento: '1041'),
    ];

    cargando = false;
    notifyListeners();
  }

  // Limpia los filtros y recarga todos los eventos.
  // TODO: resetear filtros en la pantalla y llamar cargarEventos(FiltrosHistorial())
  void limpiarFiltros() {
    notifyListeners();
  }
}
