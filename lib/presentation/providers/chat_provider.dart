import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/entities/mensaje_chat.dart';
import '../../domain/entities/rol_usuario.dart';
import '../../domain/usecases/enviar_mensaje_usecase.dart';
import '../../domain/usecases/observar_chat_usecase.dart';

class ChatProvider extends ChangeNotifier {
  ChatProvider({
    required this.observarChatUseCase,
    required this.enviarMensajeUseCase,
  }) {
    iniciar();
  }

  final ObservarChatUseCase observarChatUseCase;
  final EnviarMensajeUseCase enviarMensajeUseCase;

  List<MensajeChat> mensajes = const [];
  StreamSubscription<List<MensajeChat>>? _suscripcion;

  void iniciar() {
    if (_suscripcion != null) return;
    _suscripcion = observarChatUseCase.ejecutar().listen(
      (nuevosMensajes) {
        mensajes = nuevosMensajes;
        notifyListeners();
      },
      onError: (Object error, StackTrace stackTrace) {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stackTrace,
            library: 'chat',
            context: ErrorDescription('al observar mensajes en tiempo real'),
          ),
        );
      },
    );
  }

  Future<void> enviar(RolUsuario rolActual, String texto) async {
    await enviarMensajeUseCase.ejecutar(
      remitente: switch (rolActual) {
        RolUsuario.conductor => 'conductor',
        RolUsuario.supervisor => 'supervisor',
      },
      contenido: texto,
    );
    notifyListeners();
  }

  @override
  void dispose() {
    _suscripcion?.cancel();
    super.dispose();
  }
}
