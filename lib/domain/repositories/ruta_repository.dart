import '../entities/ruta_estimada.dart';

abstract class RutaRepository {
  Future<RutaEstimada> calcularRuta({
    required double origenLat,
    required double origenLng,
    required double destinoLat,
    required double destinoLng,
  });
}
