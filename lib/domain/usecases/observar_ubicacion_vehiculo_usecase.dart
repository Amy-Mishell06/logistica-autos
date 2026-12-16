import '../entities/ubicacion.dart';
import '../repositories/ubicacion_repository.dart';

class ObservarUbicacionVehiculoUseCase {
  const ObservarUbicacionVehiculoUseCase(this.repositorio);

  final UbicacionRepository repositorio;

  Stream<Ubicacion> ejecutar() {
    return repositorio.observarUbicacionTiempoReal();
  }
}
