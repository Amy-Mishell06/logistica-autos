import '../../domain/entities/mensaje_chat.dart';
import '../../core/constants/app_constants.dart';

class MensajeChatModel extends MensajeChat {
  const MensajeChatModel({
    required super.id,
    required super.remitente,
    required super.contenido,
    required super.creadoEn,
  });

  factory MensajeChatModel.fromJson(Map<String, dynamic> json) {
    return MensajeChatModel(
      id: json['id'].toString(),
      remitente: json['remitente'] as String,
      contenido: json['contenido'] as String,
      creadoEn: DateTime.parse(json['creado_en'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'vehiculo_id': AppConstants.vehiculoId,
      'remitente': remitente,
      'contenido': contenido,
      'creado_en': creadoEn.toIso8601String(),
    };
  }
}
