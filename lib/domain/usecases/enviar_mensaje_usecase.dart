import '../repositories/chat_repository.dart';

class EnviarMensajeUseCase {
  const EnviarMensajeUseCase(this.repositorio);

  final ChatRepository repositorio;

  Future<void> ejecutar({
    required String remitente,
    required String contenido,
  }) {
    final contenidoValidado = contenido.trim();
    if (contenidoValidado.isEmpty) {
      throw ArgumentError.value(contenido, 'contenido');
    }

    return repositorio.enviarMensaje(
      remitente: remitente,
      contenido: contenidoValidado,
    );
  }
}
