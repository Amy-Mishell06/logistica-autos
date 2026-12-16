import 'dart:async';
import 'dart:developer' as developer;

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/mensaje_chat.dart';
import '../models/mensaje_chat_model.dart';

class ChatSupabaseDataSource {
  ChatSupabaseDataSource({SupabaseClient? cliente})
    : _client = cliente ?? Supabase.instance.client;

  final SupabaseClient _client;
  final StreamController<List<MensajeChat>> _controladorMensajes =
      StreamController<List<MensajeChat>>.broadcast();
  bool _suscripcionIniciada = false;
  int _versionRecarga = 0;

  Stream<List<MensajeChat>> observarMensajes() {
    if (!_suscripcionIniciada) {
      _suscripcionIniciada = true;
      _client
          .channel('chat_${AppConstants.vehiculoId}')
          .onPostgresChanges(
            event: PostgresChangeEvent.insert,
            schema: 'public',
            table: 'mensajes_chat',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'vehiculo_id',
              value: AppConstants.vehiculoId,
            ),
            callback: (_) {
              unawaited(recargarMensajes());
            },
          )
          .subscribe();
      unawaited(recargarMensajes());
    }

    return _controladorMensajes.stream;
  }

  Future<void> recargarMensajes() async {
    final version = ++_versionRecarga;
    try {
      final filas = await _client
          .from('mensajes_chat')
          .select()
          .eq('vehiculo_id', AppConstants.vehiculoId)
          .order('creado_en', ascending: true);
      if (version != _versionRecarga) return;

      final mensajes = filas
          .map<MensajeChat>((fila) => MensajeChatModel.fromJson(fila))
          .toList(growable: false);
      _controladorMensajes.add(mensajes);
    } catch (error, stackTrace) {
      developer.log(
        'Error al cargar los mensajes del chat',
        name: 'ChatSupabaseDataSource',
        error: error,
        stackTrace: stackTrace,
      );
      _controladorMensajes.addError(error, stackTrace);
    }
  }

  Future<void> enviarMensaje({
    required String remitente,
    required String contenido,
  }) async {
    try {
      await _client.from('mensajes_chat').insert({
        'vehiculo_id': AppConstants.vehiculoId,
        'remitente': remitente,
        'contenido': contenido,
      });
      await recargarMensajes();
    } catch (error, stackTrace) {
      developer.log(
        'Error al enviar mensaje',
        name: 'ChatSupabaseDataSource',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }
}
