import 'package:material_ui/material_ui.dart';

import '../../domain/entities/mensaje_chat.dart';
import '../../domain/entities/rol_usuario.dart';
import '../providers/chat_provider.dart';

class ChatWidget extends StatefulWidget {
  const ChatWidget({
    super.key,
    required this.chatProvider,
    required this.rolActual,
  });

  final ChatProvider chatProvider;
  final RolUsuario rolActual;

  @override
  State<ChatWidget> createState() => _ChatWidgetState();
}

class _ChatWidgetState extends State<ChatWidget> {
  final TextEditingController _controladorTexto = TextEditingController();
  final ScrollController _controladorDesplazamiento = ScrollController();
  int _cantidadMensajesAnterior = 0;

  @override
  void dispose() {
    _controladorTexto.dispose();
    _controladorDesplazamiento.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    final texto = _controladorTexto.text;
    if (texto.trim().isEmpty) return;
    _controladorTexto.clear();
    await widget.chatProvider.enviar(widget.rolActual, texto);
  }

  void _desplazarAlFinal(int cantidadMensajes) {
    if (cantidadMensajes == _cantidadMensajesAnterior) return;
    _cantidadMensajesAnterior = cantidadMensajes;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_controladorDesplazamiento.hasClients) {
        _controladorDesplazamiento.animateTo(
          _controladorDesplazamiento.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.chatProvider,
      builder: (context, _) {
        final mensajes = widget.chatProvider.mensajes;
        _desplazarAlFinal(mensajes.length);
        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF4F6F9),
            borderRadius: BorderRadius.circular(18),
          ),
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Expanded(
                child: ListView.separated(
                  controller: _controladorDesplazamiento,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: mensajes.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, indice) => _BurbujaMensaje(
                    mensaje: mensajes[indice],
                    esPropio:
                        mensajes[indice].remitente ==
                        (widget.rolActual == RolUsuario.conductor
                            ? 'conductor'
                            : 'supervisor'),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controladorTexto,
                      decoration: InputDecoration(
                        hintText: 'Escribe un mensaje',
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onSubmitted: (_) => _enviar(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: _enviar,
                    icon: const Icon(Icons.send),
                    label: const Text('Enviar'),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF315F89),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BurbujaMensaje extends StatelessWidget {
  const _BurbujaMensaje({required this.mensaje, required this.esPropio});

  final MensajeChat mensaje;
  final bool esPropio;

  @override
  Widget build(BuildContext context) {
    if (mensaje.esDelSistema) {
      return Center(
        child: Card(
          color: const Color(0xFFFFF3D6),
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.warning_amber),
                const SizedBox(width: 8),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Sistema',
                        style: TextStyle(
                          color: Color(0xFF68420B),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        mensaje.contenido,
                        style: const TextStyle(color: Color(0xFF68420B)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final remitente = mensaje.remitente == 'conductor'
        ? 'Conductor'
        : 'Supervisor';
    return Align(
      alignment: esPropio ? Alignment.centerRight : Alignment.centerLeft,
      child: Card(
        elevation: 1,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: esPropio ? const Color(0xFFD8E5F0) : const Color(0xFFE7EBF0),
          ),
        ),
        color: esPropio ? const Color(0xFFEAF2F9) : Colors.white,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!esPropio)
                Text(
                  remitente,
                  style: const TextStyle(
                    color: Color(0xFF315F89),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              Text(mensaje.contenido),
            ],
          ),
        ),
      ),
    );
  }
}
