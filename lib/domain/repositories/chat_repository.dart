import '../entities/mensaje_chat.dart';

abstract class ChatRepository {
  Stream<List<MensajeChat>> observarMensajes();

  Future<void> enviarMensaje({
    required String remitente,
    required String contenido,
  });
}
