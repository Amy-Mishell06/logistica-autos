import 'package:geolocator/geolocator.dart';

import '../../domain/entities/ubicacion.dart';

class GpsDataSource {
  Future<bool> solicitarPermiso() async {
    LocationPermission permiso = await Geolocator.checkPermission();
    if (permiso == LocationPermission.denied) {
      permiso = await Geolocator.requestPermission();
    }

    return permiso == LocationPermission.always ||
        permiso == LocationPermission.whileInUse;
  }

  Future<Ubicacion?> obtenerUbicacionActual() async {
    final permiso = await Geolocator.checkPermission();
    if (permiso != LocationPermission.always &&
        permiso != LocationPermission.whileInUse) {
      return null;
    }

    final posicion = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
    return Ubicacion(
      latitud: posicion.latitude,
      longitud: posicion.longitude,
      timestamp: posicion.timestamp,
    );
  }
}
