import 'dart:async';

import '../repositories/ubicacion_repository.dart';

class IniciarSeguimientoUbicacionUseCase {
  IniciarSeguimientoUbicacionUseCase(this.repositorio);

  final UbicacionRepository repositorio;
  Timer? _temporizador;
  bool _activo = false;

  Future<bool> ejecutar() async {
    final permisoConcedido = await repositorio.solicitarPermisoUbicacion();
    if (!permisoConcedido) {
      detener();
      return false;
    }

    _activo = true;
    await _guardarPosicionActual();
    _temporizador?.cancel();
    _temporizador = Timer.periodic(
      const Duration(seconds: 15),
      (_) => _guardarPosicionActual(),
    );
    return true;
  }

  Future<void> _guardarPosicionActual() async {
    if (!_activo) return;
    final ubicacion = await repositorio.obtenerUbicacionActual();
    if (ubicacion != null) {
      await repositorio.guardarUbicacion(ubicacion);
    }
  }

  void detener() {
    _activo = false;
    _temporizador?.cancel();
    _temporizador = null;
  }
}
