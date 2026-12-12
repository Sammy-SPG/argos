// ignore_for_file: unused_field, prefer_initializing_formals
import 'package:frontend/services/auth_service.dart';

// Modelo de un evento recibido del API.
// Completar campos según la respuesta real del backend.
class EventoResumen {
  const EventoResumen({
    required this.id,
    required this.sucursal,
    required this.zona,
    required this.anomalia,
    required this.estado,
    required this.fecha,
  });

  final int    id;
  final String sucursal;
  final String zona;

  // Tipo de anomalía: "intrusión", "incendio", "falla_sistema".
  final String anomalia;

  // Estado: "pendiente", "en_atencion", "confirmado", "resuelto", "descartado".
  final String estado;

  final DateTime fecha;
}

// Servicio HTTP de eventos para el rol operador.
// Implementar todos los métodos cuando el backend esté listo.
class EventoService {
  const EventoService({required Sesion sesion}) : _sesion = sesion;
  final Sesion _sesion;
  // Implementar posteriormente:
  // obtenerEventosPendientes()
  // abrirEvento(int id)
  // confirmarEvento(int id)
  // resolverEvento(int id, String comentarios)
  // descartarEvento(int id, String comentarios)
}
