// ignore_for_file: unused_field, prefer_initializing_formals

import 'package:frontend/services/auth_service.dart';

// Servicio HTTP para la pantalla de decisión y cierre de evento.
// Implementar cuando el backend esté listo.
class DecisionEventoService {
  const DecisionEventoService({required Sesion sesion}) : _sesion = sesion;
  final Sesion _sesion;

  // Implementar posteriormente:
  // registrarDecision(int id, String decision, String observacion)
  // liberarAtencion(int id)
}
