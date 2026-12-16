import '../../domain/entities/frenazo.dart';
import '../../domain/entities/lectura_sensor.dart';
import '../../domain/repositories/sensor_repository.dart';
import '../datasources/frenazo_supabase_datasource.dart';
import '../datasources/sensor_real_datasource.dart';
import '../datasources/sensor_simulado_datasource.dart';

class SensorRepositoryImpl implements SensorRepository {
  SensorRepositoryImpl({
    SensorRealDataSource? sensorRealDataSource,
    SensorSimuladoDataSource? sensorSimuladoDataSource,
    FrenazoSupabaseDataSource? frenazoSupabaseDataSource,
  }) : _sensorRealDataSource = sensorRealDataSource ?? SensorRealDataSource(),
       _sensorSimuladoDataSource =
           sensorSimuladoDataSource ?? SensorSimuladoDataSource(),
       _frenazoSupabaseDataSource =
           frenazoSupabaseDataSource ?? FrenazoSupabaseDataSource();

  final SensorRealDataSource _sensorRealDataSource;
  final SensorSimuladoDataSource _sensorSimuladoDataSource;
  final FrenazoSupabaseDataSource _frenazoSupabaseDataSource;
  bool _esModoSimulado = false;

  @override
  bool get esModoSimulado => _esModoSimulado;

  @override
  Stream<LecturaSensor> obtenerFlujoSensor() {
    return _esModoSimulado
        ? _sensorSimuladoDataSource.flujo.map(
            (magnitud) => LecturaSensor(
              magnitudDesaceleracion: magnitud,
              esSimulado: true,
            ),
          )
        : _sensorRealDataSource.obtenerLecturas();
  }

  @override
  void cambiarModoSimulado(bool activo) {
    _esModoSimulado = activo;
  }

  @override
  void actualizarValorSimulado(double valor) {
    _sensorSimuladoDataSource.actualizarValor(valor);
  }

  @override
  void dispararFrenazoSimulado() {
    _sensorSimuladoDataSource.simularFrenazo();
  }

  @override
  Future<void> registrarFrenazo(Frenazo frenazo) {
    return _frenazoSupabaseDataSource.guardarFrenazo(frenazo);
  }

  @override
  Future<void> emitirAlertaConduccionBrusca(Frenazo frenazo) {
    return _frenazoSupabaseDataSource.emitirAlerta(frenazo);
  }

  @override
  Stream<String> observarAlertasSupervisor() {
    return _frenazoSupabaseDataSource.observarAlertas();
  }
}
