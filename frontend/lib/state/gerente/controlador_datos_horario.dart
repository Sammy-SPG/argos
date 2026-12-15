import 'package:flutter/foundation.dart';
import 'package:frontend/services/gerente/sucursal_service.dart';

// Controlador de datos, horario semanal y descansos de la sucursal asignada.
class ControladorDatosHorario extends ChangeNotifier {
  ControladorDatosHorario({required this.token, required this.sucursalId})
    : _service = SucursalService(token: token);

  final String token;
  final int sucursalId;
  final SucursalService _service;

  bool cargando = false;
  String? error;

  DatosSucursal? sucursal;
  List<DiaHorario> horario = [];
  List<FechaDescanso> descansos = [];

  // Carga la sucursal con su horario y la lista de descansos recurrentes.
  Future<void> cargar() async {
    cargando = true;
    error = null;
    notifyListeners();

    try {
      sucursal = await _service.obtener(sucursalId);
      horario = sucursal!.horario;
      descansos = await _service.obtenerDescansos(sucursalId);
    } on ApiException catch (e) {
      error = e.mensaje;
    } catch (_) {
      error = 'Ocurrió un error inesperado.';
    }

    cargando = false;
    notifyListeners();
  }

  // Guarda los datos locales editables de la sucursal.
  Future<String?> guardarDatos({
    required String nombre,
    required String calle,
    required String numero,
    required String colonia,
    required String cp,
  }) async {
    try {
      await _service.actualizarDatos(
        sucursalId,
        nombre: nombre.trim(),
        calle: calle.trim(),
        numero: numero.trim(),
        colonia: colonia.trim(),
        cp: cp.trim(),
      );
      await cargar();
      return null;
    } on ApiException catch (e) {
      return e.mensaje;
    } catch (_) {
      return 'Ocurrió un error inesperado.';
    }
  }

  // Guarda el horario semanal completo (los 7 días).
  Future<String?> guardarHorario(List<DiaHorario> dias) async {
    // Copia normalizada: HH:MM estricto y sin horas en días no laborables.
    final normalizados = <DiaHorario>[];
    for (final dia in dias) {
      final entrada = _normalizarHora(dia.entrada);
      final salida = _normalizarHora(dia.salida);

      if (!dia.laborable) {
        normalizados.add(
          DiaHorario(
            dia: dia.dia,
            laborable: false,
            entrada: null,
            salida: null,
          ),
        );
        continue;
      }

      final etiqueta = _etiquetasDia[dia.dia] ?? dia.dia;
      if (entrada == null || salida == null) {
        return 'El día $etiqueta está marcado como laborable y necesita '
            'apertura y cierre en formato HH:MM (por ejemplo 09:00).';
      }
      if (entrada.compareTo(salida) >= 0) {
        return 'En $etiqueta, la hora de cierre debe ser posterior a la de '
            'apertura.';
      }
      normalizados.add(
        DiaHorario(
          dia: dia.dia,
          laborable: true,
          entrada: entrada,
          salida: salida,
        ),
      );
    }

    try {
      await _service.actualizarHorario(sucursalId, normalizados);
      horario = normalizados;
      return null;
    } on ApiException catch (e) {
      return e.mensaje;
    } catch (_) {
      return 'Ocurrió un error inesperado.';
    }
  }

  // Acepta "9", "9:5", "9:00", "9:00 h" o "09:00 hrs" y devuelve "09:00".
  static String? _normalizarHora(String? crudo) {
    final texto = crudo
        ?.trim()
        .toLowerCase()
        .replaceAll(RegExp(r'\s*h(rs)?\.?$'), '')
        .trim();
    if (texto == null || texto.isEmpty) return null;

    final coincide = RegExp(r'^(\d{1,2})(?::(\d{1,2}))?$').firstMatch(texto);
    if (coincide == null) return null;

    final hora = int.parse(coincide.group(1)!);
    final minuto = int.tryParse(coincide.group(2) ?? '0') ?? 0;
    if (hora > 23 || minuto > 59) return null;

    return '${hora.toString().padLeft(2, '0')}:'
        '${minuto.toString().padLeft(2, '0')}';
  }

  static const Map<String, String> _etiquetasDia = {
    'lunes': 'lunes',
    'martes': 'martes',
    'miércoles': 'miércoles',
    'jueves': 'jueves',
    'viernes': 'viernes',
    'sábado': 'sábado',
    'domingo': 'domingo',
  };

  // Reemplaza la lista completa de descansos recurrentes.
  Future<String?> guardarDescansos(List<FechaDescanso> fechas) async {
    try {
      await _service.actualizarDescansos(sucursalId, fechas);
      descansos = fechas;
      return null;
    } on ApiException catch (e) {
      return e.mensaje;
    } catch (_) {
      return 'Ocurrió un error inesperado.';
    }
  }
}
