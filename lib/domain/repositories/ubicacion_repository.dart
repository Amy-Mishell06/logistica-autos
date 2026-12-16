import '../entities/ubicacion.dart';

abstract class UbicacionRepository {
  Future<bool> solicitarPermisoUbicacion();
  Future<Ubicacion?> obtenerUbicacionActual();
  Future<void> guardarUbicacion(Ubicacion ubicacion);
  Stream<Ubicacion> observarUbicacionTiempoReal();
  Future<void> detenerEnvioPosiciones();
}
