import 'dart:async';

class SensorSimuladoDataSource {
  final StreamController<double> _controlador =
      StreamController<double>.broadcast();
  double valorActual = 0;
  Timer? _temporizadorPico;

  Stream<double> get flujo => _controlador.stream;

  void actualizarValor(double valor) {
    valorActual = valor;
    if (!_controlador.isClosed) {
      _controlador.add(valor);
    }
  }

  void simularFrenazo() {
    _temporizadorPico?.cancel();
    if (!_controlador.isClosed) {
      _controlador.add(14);
    }
    _temporizadorPico = Timer(const Duration(milliseconds: 300), () {
      if (!_controlador.isClosed) {
        _controlador.add(valorActual);
      }
    });
  }

  void detener() {
    _temporizadorPico?.cancel();
  }
}
