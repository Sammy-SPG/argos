import 'dart:async';

import 'package:frontend/config/ambiente.dart';
import 'package:frontend/services/operador/evento_service.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

enum EstadoConexionEventos { conectando, conectado, sinConexion, noAutorizado }

class EventosSocketService {
  EventosSocketService({required String token})
    : _socket = io.io(
        '${kApiBaseUrl.replaceFirst(RegExp(r'/+$'), '')}/eventos',
        io.OptionBuilder()
            .setTransports(['websocket'])
            .setAuth({'token': token})
            .enableForceNew()
            .disableAutoConnect()
            .enableReconnection()
            .setTimeout(8000)
            .build(),
      ) {
    _socket.onConnect((_) {
      if (_cerrado) return;
      _cambiarEstado(EstadoConexionEventos.conectando);
      _esperaCanal?.cancel();
      _esperaCanal = Timer(const Duration(seconds: 10), desconectar);
    });
    _socket.on('eventos.conectado', (datos) {
      if (_cerrado || datos is! Map) return;
      final canal = datos['canal'];
      if (canal is! String ||
          (canal != 'eventos:general' &&
              !RegExp(r'^eventos:sucursal:[1-9]\d*$').hasMatch(canal))) {
        desconectar();
        return;
      }
      _esperaCanal?.cancel();
      _canal = canal;
      _cambiarEstado(EstadoConexionEventos.conectado);
    });
    _socket.on('evento.creado', (datos) {
      if (_cerrado || estado != EstadoConexionEventos.conectado) return;
      try {
        final evento = EventoResumen.fromJson(Map<String, dynamic>.from(datos));
        if (_canal == 'eventos:general' ||
            _canal == 'eventos:sucursal:${evento.sucursalId}') {
          _eventos.add(evento);
        }
      } catch (_) {
        _eventos.addError(
          const EventoApiException(
            'No se pudo interpretar el evento recibido.',
          ),
        );
      }
    });
    _socket.onConnectError((error) {
      final mensaje = error is Map ? error['message'] : error;
      _sinConexion(mensaje == 'Acceso a eventos no autorizado.');
    });
    _socket.onDisconnect((motivo) {
      _sinConexion(motivo == 'io server disconnect');
    });
  }

  final io.Socket _socket;
  final _eventos = StreamController<EventoResumen>.broadcast();
  final _estados = StreamController<EstadoConexionEventos>.broadcast();
  EstadoConexionEventos _estado = EstadoConexionEventos.sinConexion;
  String? _canal;
  Timer? _esperaCanal;
  bool _cerrado = false;

  Stream<EventoResumen> get eventos => _eventos.stream;
  Stream<EstadoConexionEventos> get estados => _estados.stream;
  EstadoConexionEventos get estado => _estado;
  String? get canal => _canal;

  void conectar() {
    if (_cerrado || _socket.active) return;
    _cambiarEstado(EstadoConexionEventos.conectando);
    _socket.connect();
  }

  void reintentar() {
    if (_cerrado || estado == EstadoConexionEventos.conectado) return;
    _socket.disconnect();
    conectar();
  }

  void desconectar() {
    if (_cerrado) return;
    _socket.disconnect();
    _sinConexion(false);
  }

  void _sinConexion(bool revocada) {
    if (_cerrado) return;
    _esperaCanal?.cancel();
    _canal = null;
    _cambiarEstado(
      revocada
          ? EstadoConexionEventos.noAutorizado
          : EstadoConexionEventos.sinConexion,
    );
  }

  void _cambiarEstado(EstadoConexionEventos valor) {
    if (_cerrado || estado == valor) return;
    _estado = valor;
    _estados.add(valor);
  }

  void cerrar() {
    if (_cerrado) return;
    _cerrado = true;
    _esperaCanal?.cancel();
    _socket.dispose();
    unawaited(_eventos.close());
    unawaited(_estados.close());
  }
}
