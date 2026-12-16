import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/entities/frenazo.dart';
import '../../domain/entities/lectura_sensor.dart';
import '../../domain/repositories/sensor_repository.dart';
import '../../domain/usecases/evaluar_frenazo_usecase.dart';
import 'ubicacion_provider.dart';

class SensorProvider extends ChangeNotifier {
  SensorProvider({
    required this.repositorio,
    required this.evaluarFrenazoUseCase,
    required this.ubicacionProvider,
  });

  final SensorRepository repositorio;
  final EvaluarFrenazoUseCase evaluarFrenazoUseCase;
  final UbicacionProvider ubicacionProvider;

  double lecturaActual = 0;
  bool esSimulado = false;
  String? alertaActiva;
  String get fuenteLectura => esSimulado ? 'Fuente: Simulada' : 'Fuente: Real';

  StreamSubscription<LecturaSensor>? _suscripcionSensor;
  StreamSubscription<String>? _suscripcionAlertas;
  bool _procesandoFrenazo = false;

  void iniciar() {
    esSimulado = repositorio.esModoSimulado;
    _suscripcionSensor?.cancel();
    _suscripcionSensor = repositorio.obtenerFlujoSensor().listen(
      _procesarLectura,
    );
  }

  void iniciarObservacionAlertas() {
    _suscripcionAlertas?.cancel();
    _suscripcionAlertas = repositorio.observarAlertasSupervisor().listen((
      alerta,
    ) {
      alertaActiva = alerta.isEmpty ? null : alerta;
      notifyListeners();
    });
  }

  void cambiarModoSimulado(bool activo) {
    repositorio.cambiarModoSimulado(activo);
    esSimulado = activo;
    _suscripcionSensor?.cancel();
    _suscripcionSensor = repositorio.obtenerFlujoSensor().listen(
      _procesarLectura,
    );
    notifyListeners();
  }

  void cambiarSlider(double valor) {
    repositorio.actualizarValorSimulado(valor);
  }

  void presionarSimularFrenazo() {
    repositorio.dispararFrenazoSimulado();
  }

  void _procesarLectura(LecturaSensor lectura) {
    lecturaActual = lectura.magnitudDesaceleracion;
    esSimulado = lectura.esSimulado;
    notifyListeners();

    if (lectura.magnitudDesaceleracion > 12 && !_procesandoFrenazo) {
      _procesandoFrenazo = true;
      _registrarFrenazo(lectura).whenComplete(() {
        _procesandoFrenazo = false;
      });
    }
  }

  Future<void> _registrarFrenazo(LecturaSensor lectura) async {
    try {
      final ubicacion = ubicacionProvider.ubicacionActual;
      if (ubicacion == null) return;

      await evaluarFrenazoUseCase.ejecutar(
        Frenazo(
          latitud: ubicacion.latitud,
          longitud: ubicacion.longitud,
          magnitud: lectura.magnitudDesaceleracion,
          esSimulado: lectura.esSimulado,
          fechaHora: DateTime.now(),
        ),
      );
    } catch (_) {}
  }

  void detener() {
    _suscripcionSensor?.cancel();
    _suscripcionSensor = null;
  }

  @override
  void dispose() {
    detener();
    _suscripcionAlertas?.cancel();
    super.dispose();
  }
}
