import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/ubicacion.dart';
import '../models/ubicacion_model.dart';

class UbicacionSupabaseDataSource {
  Future<void> guardar(Ubicacion ubicacion) async {
    final modelo = UbicacionModel(
      latitud: ubicacion.latitud,
      longitud: ubicacion.longitud,
      timestamp: ubicacion.timestamp,
    );

    await Supabase.instance.client
        .from('posiciones')
        .upsert(
          modelo.toJson(AppConstants.vehiculoId),
          onConflict: 'vehiculo_id',
        );
  }

  Stream<Ubicacion> observar() {
    return Supabase.instance.client
        .from('posiciones')
        .stream(primaryKey: ['id'])
        .eq('vehiculo_id', AppConstants.vehiculoId)
        .order('actualizado_en', ascending: false)
        .limit(1)
        .expand((filas) {
          if (filas.isEmpty) return <Ubicacion>[];
          return <Ubicacion>[UbicacionModel.fromJson(filas.first)];
        });
  }
}
