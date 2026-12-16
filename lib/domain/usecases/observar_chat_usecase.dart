import '../entities/mensaje_chat.dart';
import '../repositories/chat_repository.dart';

class ObservarChatUseCase {
  const ObservarChatUseCase(this.repositorio);

  final ChatRepository repositorio;

  Stream<List<MensajeChat>> ejecutar() {
    return repositorio.observarMensajes().map((mensajes) {
      final ordenados = List<MensajeChat>.of(mensajes)
        ..sort((a, b) => a.creadoEn.compareTo(b.creadoEn));
      return ordenados;
    });
  }
}
