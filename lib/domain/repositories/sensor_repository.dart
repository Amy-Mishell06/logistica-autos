import '../entities/frenazo.dart';
import '../entities/lectura_sensor.dart';

abstract class SensorRepository {
  Stream<LecturaSensor> obtenerFlujoSensor();
  bool get esModoSimulado;
  void cambiarModoSimulado(bool activo);
  void actualizarValorSimulado(double valor);
  void dispararFrenazoSimulado();
  Future<void> registrarFrenazo(Frenazo frenazo);
  Future<void> emitirAlertaConduccionBrusca(Frenazo frenazo);
  Stream<String> observarAlertasSupervisor();
}
