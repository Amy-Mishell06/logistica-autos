import '../repositories/ubicacion_repository.dart';

class CerrarSesionRolUseCase {
  const CerrarSesionRolUseCase(this.repositorio);

  final UbicacionRepository repositorio;

  Future<void> ejecutar() {
    return repositorio.detenerEnvioPosiciones();
  }
}
