import '../../domain/entities/mensaje_chat.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_supabase_datasource.dart';

class ChatRepositoryImpl implements ChatRepository {
  ChatRepositoryImpl({ChatSupabaseDataSource? dataSource})
    : _dataSource = dataSource ?? ChatSupabaseDataSource();

  final ChatSupabaseDataSource _dataSource;

  @override
  Stream<List<MensajeChat>> observarMensajes() {
    return _dataSource.observarMensajes();
  }

  @override
  Future<void> enviarMensaje({
    required String remitente,
    required String contenido,
  }) {
    return _dataSource.enviarMensaje(
      remitente: remitente,
      contenido: contenido,
    );
  }
}
