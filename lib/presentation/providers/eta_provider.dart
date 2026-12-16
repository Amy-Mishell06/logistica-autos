import 'package:flutter/foundation.dart';

import '../../domain/entities/ruta_estimada.dart';
import '../../domain/entities/ubicacion.dart';
import '../../domain/usecases/obtener_eta_usecase.dart';

class EtaProvider extends ChangeNotifier {
  EtaProvider(this.obtenerEtaUseCase);

  final ObtenerEtaUseCase obtenerEtaUseCase;

  bool cargando = false;
  RutaEstimada? rutaEstimada;
  String? errorMensaje;

  Future<void> actualizarEta(Ubicacion? ubicacionVehiculo) async {
    if (ubicacionVehiculo == null) return;

    cargando = true;
    errorMensaje = null;
    notifyListeners();

    try {
      rutaEstimada = await obtenerEtaUseCase.ejecutar(ubicacionVehiculo);
      errorMensaje = null;
    } catch (_) {
      rutaEstimada = null;
      errorMensaje = 'No se pudo calcular el tiempo de llegada';
    } finally {
      cargando = false;
      notifyListeners();
    }
  }
}
