class Frenazo {
  const Frenazo({
    required this.latitud,
    required this.longitud,
    required this.magnitud,
    required this.esSimulado,
    required this.fechaHora,
  });

  final double latitud;
  final double longitud;
  final double magnitud;
  final bool esSimulado;
  final DateTime fechaHora;
}
