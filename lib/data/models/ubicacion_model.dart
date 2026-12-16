import '../../domain/entities/ubicacion.dart';

class UbicacionModel extends Ubicacion {
  const UbicacionModel({
    required super.latitud,
    required super.longitud,
    required super.timestamp,
  });

  factory UbicacionModel.fromJson(Map<String, dynamic> json) {
    final actualizadoEn = json['actualizado_en'] as String?;
    return UbicacionModel(
      latitud: (json['latitud'] as num).toDouble(),
      longitud: (json['longitud'] as num).toDouble(),
      timestamp: actualizadoEn == null
          ? DateTime.now()
          : DateTime.parse(actualizadoEn),
    );
  }

  Map<String, dynamic> toJson(String vehiculoId) {
    return {
      'vehiculo_id': vehiculoId,
      'latitud': latitud,
      'longitud': longitud,
      'actualizado_en': timestamp.toIso8601String(),
    };
  }
}
