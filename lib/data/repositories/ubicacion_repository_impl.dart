import '../../domain/entities/ubicacion.dart';
import '../../domain/repositories/ubicacion_repository.dart';
import '../datasources/gps_datasource.dart';
import '../datasources/ubicacion_supabase_datasource.dart';

class UbicacionRepositoryImpl implements UbicacionRepository {
  UbicacionRepositoryImpl({
    GpsDataSource? gpsDataSource,
    UbicacionSupabaseDataSource? ubicacionSupabaseDataSource,
  }) : _gpsDataSource = gpsDataSource ?? GpsDataSource(),
       _ubicacionSupabaseDataSource =
           ubicacionSupabaseDataSource ?? UbicacionSupabaseDataSource();

  final GpsDataSource _gpsDataSource;
  final UbicacionSupabaseDataSource _ubicacionSupabaseDataSource;

  @override
  Future<bool> solicitarPermisoUbicacion() {
    return _gpsDataSource.solicitarPermiso();
  }

  @override
  Future<Ubicacion?> obtenerUbicacionActual() {
    return _gpsDataSource.obtenerUbicacionActual();
  }

  @override
  Future<void> guardarUbicacion(Ubicacion ubicacion) {
    return _ubicacionSupabaseDataSource.guardar(ubicacion);
  }

  @override
  Stream<Ubicacion> observarUbicacionTiempoReal() {
    return _ubicacionSupabaseDataSource.observar();
  }

  @override
  Future<void> detenerEnvioPosiciones() async {}
}
