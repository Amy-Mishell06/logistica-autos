import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/entities/ubicacion.dart';
import '../../domain/usecases/iniciar_seguimiento_ubicacion_usecase.dart';
import '../../domain/usecases/observar_ubicacion_vehiculo_usecase.dart';

class UbicacionProvider extends ChangeNotifier {
  UbicacionProvider({
    required this.iniciarSeguimientoUseCase,
    required this.observarUbicacionUseCase,
  });

  final IniciarSeguimientoUbicacionUseCase iniciarSeguimientoUseCase;
  final ObservarUbicacionVehiculoUseCase observarUbicacionUseCase;

  bool permisoDenegado = false;
  Ubicacion? ubicacionActual;
  StreamSubscription<Ubicacion>? _suscripcion;

  Future<void> iniciarSeguimiento() async {
    try {
      final concedido = await iniciarSeguimientoUseCase.ejecutar();
      permisoDenegado = !concedido;
      if (concedido) {
        ubicacionActual = await iniciarSeguimientoUseCase.repositorio
            .obtenerUbicacionActual();
      }
    } catch (_) {
      permisoDenegado = true;
    }
    notifyListeners();
  }

  void iniciarObservacion() {
    _suscripcion?.cancel();
    _suscripcion = observarUbicacionUseCase.ejecutar().listen((ubicacion) {
      ubicacionActual = ubicacion;
      notifyListeners();
    });
  }

  void detenerObservacion() {
    _suscripcion?.cancel();
    _suscripcion = null;
  }

  @override
  void dispose() {
    detenerObservacion();
    iniciarSeguimientoUseCase.detener();
    super.dispose();
  }
}
