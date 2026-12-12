// ignore_for_file: unused_field, prefer_initializing_formals

import 'package:frontend/services/auth_service.dart';

// Servicio HTTP para la pantalla de atención de evento.
// Implementar todos los métodos cuando el backend esté listo.
class AtencionEventoService {
  const AtencionEventoService({required Sesion sesion}) : _sesion = sesion;

  final Sesion _sesion;

  // Implementar posteriormente:
  // obtenerDetalleEvento(int id)
  // tomarAtencion(int id)
  // obtenerContactos(int id)
  // obtenerVideoStream(int id)
  // obtenerActividad(int id)
  // cambiarCamara(int eventoId, int camaraId)
}
