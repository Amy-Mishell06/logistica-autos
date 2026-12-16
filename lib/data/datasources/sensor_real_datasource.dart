import 'dart:math';

import 'package:sensors_plus/sensors_plus.dart';

import '../../domain/entities/lectura_sensor.dart';

class SensorRealDataSource {
  Stream<LecturaSensor> obtenerLecturas() {
    return userAccelerometerEventStream().map((evento) {
      final magnitud = sqrt(
        evento.x * evento.x + evento.y * evento.y + evento.z * evento.z,
      );
      return LecturaSensor(magnitudDesaceleracion: magnitud, esSimulado: false);
    });
  }
}
