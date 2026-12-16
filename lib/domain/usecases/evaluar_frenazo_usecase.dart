import '../entities/frenazo.dart';
import '../repositories/sensor_repository.dart';

class EvaluarFrenazoUseCase {
  EvaluarFrenazoUseCase(this.repositorio);

  final SensorRepository repositorio;
  Frenazo? ultimoFrenazoRegistrado;

  Future<void> ejecutar(Frenazo nuevo) async {
    await repositorio.registrarFrenazo(nuevo);

    final anterior = ultimoFrenazoRegistrado;
    if (anterior != null &&
        nuevo.fechaHora.difference(anterior.fechaHora).inSeconds < 60) {
      await repositorio.emitirAlertaConduccionBrusca(nuevo);
    }

    ultimoFrenazoRegistrado = nuevo;
  }
}
