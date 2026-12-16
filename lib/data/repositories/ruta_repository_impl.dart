import '../../domain/entities/ruta_estimada.dart';
import '../../domain/repositories/ruta_repository.dart';
import '../datasources/osrm_ruta_datasource.dart';

class RutaRepositoryImpl implements RutaRepository {
  RutaRepositoryImpl({OsrmRutaDataSource? dataSource})
    : _dataSource = dataSource ?? OsrmRutaDataSource();

  final OsrmRutaDataSource _dataSource;

  @override
  Future<RutaEstimada> calcularRuta({
    required double origenLat,
    required double origenLng,
    required double destinoLat,
    required double destinoLng,
  }) {
    return _dataSource.calcular(
      origenLat: origenLat,
      origenLng: origenLng,
      destinoLat: destinoLat,
      destinoLng: destinoLng,
    );
  }
}
