import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:frontend/services/operador/evento_service.dart';
import 'package:frontend/services/operador/eventos_socket_service.dart';

class ControladorEvento extends ChangeNotifier with WidgetsBindingObserver {
  ControladorEvento(this._servicio, this._socket);

  final EventoService _servicio;
  final EventosSocketService _socket;
  ListaEventos? listado;
  bool cargando = true;
  String? _errorConsulta;
  String? _errorConexion;
  String? get error => _errorConsulta ?? _errorConexion;

  StreamSubscription<EventoResumen>? _suscripcionEventos;
  StreamSubscription<EstadoConexionEventos>? _suscripcionEstados;
  final Map<int, EventoResumen> _recibidosDuranteConsulta = {};
  bool _consultando = false;
  bool _actualizacionPendiente = false;
  bool _accesoRevocado = false;
  bool _iniciado = false;
  bool _cerrado = false;
  int _revisionAcceso = 0;
  String? _canal;

  void iniciar() {
    if (_iniciado || _cerrado) return;
    _iniciado = true;
    WidgetsBinding.instance.addObserver(this);
    _suscripcionEstados = _socket.estados.listen(_cambiarConexion);
    _suscripcionEventos = _socket.eventos.listen(
      _recibir,
      onError: (_) => unawaited(_sincronizar()),
    );
    _socket.conectar();
  }

  void _cambiarConexion(EstadoConexionEventos estado) {
    if (_cerrado ||
        (estado != _socket.estado &&
            estado != EstadoConexionEventos.noAutorizado)) {
      return;
    }
    switch (estado) {
      case EstadoConexionEventos.conectando:
        break;
      case EstadoConexionEventos.conectado:
        if (_canal != null && _canal != _socket.canal) {
          _revisionAcceso++;
          _recibidosDuranteConsulta.clear();
          listado = null;
          cargando = true;
        }
        _canal = _socket.canal;
        _accesoRevocado = false;
        _errorConexion = null;
        unawaited(_sincronizar());
        break;
      case EstadoConexionEventos.sinConexion:
        if (!_accesoRevocado) {
          _errorConexion = 'Sin conexión en tiempo real.';
          if (listado == null && !_consultando) {
            unawaited(_sincronizar());
          }
        }
        break;
      case EstadoConexionEventos.noAutorizado:
        _revocarAcceso('El acceso al canal de eventos ya no está autorizado.');
        break;
    }
    notifyListeners();
  }

  void _revocarAcceso(String mensaje) {
    _accesoRevocado = true;
    _revisionAcceso++;
    _actualizacionPendiente = false;
    _recibidosDuranteConsulta.clear();
    listado = null;
    cargando = false;
    _errorConsulta = null;
    _errorConexion = mensaje;
  }

  bool _perteneceAlCanal(EventoResumen evento) =>
      _canal == null ||
      _canal == 'eventos:general' ||
      _canal == 'eventos:sucursal:${evento.sucursalId}';

  void _recibir(EventoResumen evento) {
    if (_cerrado ||
        _accesoRevocado ||
        _socket.estado != EstadoConexionEventos.conectado ||
        _socket.canal != _canal ||
        !_perteneceAlCanal(evento)) {
      return;
    }
    if (_consultando) _recibidosDuranteConsulta[evento.id] = evento;
    final actuales = listado?.eventos ?? [];
    // Las publicaciones de creación reiteradas conservan el estado más reciente de la consulta.
    final eventos = {
      evento.id: evento,
      for (final actual in actuales) actual.id: actual,
    };
    listado = ListaEventos(
      sucursal:
          listado?.sucursal ??
          (_canal == 'eventos:general' ? null : evento.sucursal),
      eventos: _ordenar(eventos.values),
    );
    cargando = false;
    notifyListeners();
  }

  List<EventoResumen> _ordenar(Iterable<EventoResumen> eventos) =>
      eventos.toList()..sort((a, b) => b.id.compareTo(a.id));

  Future<void> actualizar() async {
    if (_cerrado) return;
    if (_socket.estado != EstadoConexionEventos.conectado) {
      _socket.reintentar();
      return;
    }
    if (!_accesoRevocado) await _sincronizar();
  }

  Future<void> _sincronizar() async {
    if (_cerrado || _accesoRevocado) return;
    if (_consultando) {
      _actualizacionPendiente = true;
      return;
    }
    _consultando = true;
    if (listado == null) cargando = true;
    _recibidosDuranteConsulta.clear();
    final revision = _revisionAcceso;
    try {
      final datos = await _servicio.obtenerEnCurso();
      if (_cerrado || revision != _revisionAcceso) return;
      // Los eventos que llegaron mientras se descargaba la lista completan la instantánea.
      final eventos = {
        ..._recibidosDuranteConsulta,
        for (final evento in datos.eventos) evento.id: evento,
      };
      listado = ListaEventos(
        sucursal: _canal == 'eventos:general'
            ? null
            : datos.sucursal ?? listado?.sucursal,
        eventos: _ordenar(eventos.values.where(_perteneceAlCanal)),
      );
      _errorConsulta = null;
    } on EventoApiException catch (e) {
      if (_cerrado || revision != _revisionAcceso) return;
      if (e.status == 401 || e.status == 403) {
        _revocarAcceso(e.mensaje);
        _socket.desconectar();
      } else {
        _errorConsulta = e.mensaje;
      }
    } catch (_) {
      if (!_cerrado && revision == _revisionAcceso) {
        _errorConsulta = 'No se pudo cargar el listado de eventos.';
      }
    } finally {
      _consultando = false;
      _recibidosDuranteConsulta.clear();
      if (!_cerrado) {
        if (revision == _revisionAcceso) cargando = false;
        if (_actualizacionPendiente) {
          _actualizacionPendiente = false;
          unawaited(_sincronizar());
        }
        notifyListeners();
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_cerrado && state == AppLifecycleState.resumed) {
      if (_socket.estado == EstadoConexionEventos.conectado) {
        unawaited(_sincronizar());
      } else {
        _socket.conectar();
      }
    }
  }

  @override
  void dispose() {
    _cerrado = true;
    if (_iniciado) WidgetsBinding.instance.removeObserver(this);
    unawaited(_suscripcionEventos?.cancel());
    unawaited(_suscripcionEstados?.cancel());
    _socket.cerrar();
    _servicio.cerrar();
    super.dispose();
  }
}
