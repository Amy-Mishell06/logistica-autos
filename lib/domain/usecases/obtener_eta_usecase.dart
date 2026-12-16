import '../../core/constants/app_constants.dart';
import '../entities/ruta_estimada.dart';
import '../entities/ubicacion.dart';
import '../repositories/ruta_repository.dart';

class ObtenerEtaUseCase {
  const ObtenerEtaUseCase(this.repositorio);

  final RutaRepository repositorio;

  Future<RutaEstimada> ejecutar(Ubicacion ubicacionVehiculo) {
    return repositorio.calcularRuta(
      origenLat: ubicacionVehiculo.latitud,
      origenLng: ubicacionVehiculo.longitud,
      destinoLat: AppConstants.destinoLat,
      destinoLng: AppConstants.destinoLng,
    );
  }
}
