class MensajeChat {
  const MensajeChat({
    required this.id,
    required this.remitente,
    required this.contenido,
    required this.creadoEn,
  });

  final String id;
  final String remitente;
  final String contenido;
  final DateTime creadoEn;

  bool get esDelSistema => remitente == 'sistema';
}
