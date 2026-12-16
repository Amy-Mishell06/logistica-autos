import '../../domain/entities/ruta_estimada.dart';

class RutaEstimadaModel extends RutaEstimada {
  const RutaEstimadaModel({
    required super.distanciaKm,
    required super.duracionMinutos,
  });

  factory RutaEstimadaModel.fromJson(Map<String, dynamic> json) {
    final rutas = json['routes'] as List<dynamic>? ?? const [];
    if (rutas.isEmpty) {
      throw const RutaException();
    }

    final ruta = rutas.first as Map<String, dynamic>;
    final distanciaMetros = (ruta['distance'] as num).toDouble();
    final duracionSegundos = (ruta['duration'] as num).toDouble();

    return RutaEstimadaModel(
      distanciaKm: distanciaMetros / 1000,
      duracionMinutos: (duracionSegundos / 60).ceil(),
    );
  }
}

class RutaException implements Exception {
  const RutaException();
}
