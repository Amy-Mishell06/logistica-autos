import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/frenazo.dart';

class FrenazoSupabaseDataSource {
  Future<void> guardarFrenazo(Frenazo frenazo) async {
    await Supabase.instance.client.from('frenazos').insert({
      'vehiculo_id': AppConstants.vehiculoId,
      'latitud': frenazo.latitud,
      'longitud': frenazo.longitud,
      'magnitud': frenazo.magnitud,
      'es_simulado': frenazo.esSimulado,
      'creado_en': frenazo.fechaHora.toIso8601String(),
    });
  }

  Future<void> emitirAlerta(Frenazo frenazo) async {
    await Supabase.instance.client.from('alertas').insert({
      'vehiculo_id': AppConstants.vehiculoId,
      'mensaje': 'ALERTA: Conducción peligrosa detectada (2 frenazos bruscos en menos de 1 minuto).',
      'creado_en': frenazo.fechaHora.toIso8601String(),
    });
    await Supabase.instance.client.from('mensajes_chat').insert({
      'vehiculo_id': AppConstants.vehiculoId,
      'remitente': 'sistema',
      'contenido': 'ALERTA: Conducción peligrosa detectada (2 frenazos bruscos en menos de 1 minuto).',
      'creado_en': frenazo.fechaHora.toIso8601String(),
    });
  }

  Stream<String> observarAlertas() {
    return Supabase.instance.client
        .from('alertas')
        .stream(primaryKey: ['id'])
        .eq('vehiculo_id', AppConstants.vehiculoId)
        .order('creado_en', ascending: false)
        .limit(1)
        .map((filas) {
          if (filas.isEmpty) return '';
          return filas.first['mensaje'] as String? ?? '';
        });
  }
}
