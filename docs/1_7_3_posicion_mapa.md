# Requisito 1.7.3: Posición en el Mapa

## Criterios de Aceptación (Gherkin)

### Escenario 1: Seguimiento
- **Dado** que el conductor concedió el permiso de ubicación
- **Cuando** pasan 15 segundos
- **Entonces** su posición se guarda y el marcador del vehículo se mueve en el mapa del supervisor sin recargar la pantalla, junto al marcador fijo del punto de entrega

### Escenario 2: Permiso negado
- **Dado** que el conductor abre su pantalla
- **Cuando** niega el permiso de ubicación
- **Entonces** se muestra un mensaje que explica para qué se necesita y la aplicación no se cierra

---

## Especificación Técnica (Clean Architecture)

### 0. Configuración Base (Constantes y Supabase)
- **`lib/core/constants/app_constants.dart`**:
  - `static const double destinoLat = -0.2105;`
  - `static const double destinoLng = -78.4910;`
  - `static const String vehiculoId = 'vehiculo_demo_1';` (dato quemado para el traslado actual).
  - Constantes `supabaseUrl` y `supabaseAnonKey` (dejar placeholders claros para que el desarrollador coloque sus credenciales).
- **Tabla Supabase requerida (`posiciones`):**
  - `id` (uuid/bigint PK), `vehiculo_id` (text), `latitud` (float8), `longitud` (float8), `actualizado_en` (timestamptz).

### 1. Capa Domain (`lib/domain/`)
- **`entities/ubicacion.dart`**:
  - Clase `Ubicacion` con `double latitud`, `double longitud`, `DateTime timestamp`.
- **`repositories/ubicacion_repository.dart`** (actualizar contrato existente):
  - `Future<bool> solicitarPermisoUbicacion();`
  - `Future<Ubicacion?> obtenerUbicacionActual();`
  - `Future<void> guardarUbicacion(Ubicacion ubicacion);`
  - `Stream<Ubicacion> observarUbicacionTiempoReal();` (escucha cambios en tiempo real desde Supabase para el supervisor).
  - `Future<void> detenerEnvioPosiciones();`
- **`usecases/iniciar_seguimiento_ubicacion_usecase.dart`**:
  - Solicita permiso; si es concedido, obtiene y guarda la posición inmediatamente y luego cada **15 segundos** (`Timer.periodic`) hasta que se llame a `detenerEnvioPosiciones()`.
- **`usecases/observar_ubicacion_vehiculo_usecase.dart`**:
  - Retorna el `Stream<Ubicacion>` para que el supervisor vea el movimiento en vivo sin recargar la pantalla.

### 2. Capa Data (`lib/data/`)
- **`models/ubicacion_model.dart`**:
  - Extiende `Ubicacion` con `fromJson` y `toJson` para la tabla `posiciones` de Supabase.
- **`datasources/gps_datasource.dart`**:
  - Único lugar que importa `geolocator`. Gestiona permisos (`requestPermission`) y `getCurrentPosition`. No lanza excepciones no controladas si el usuario niega el permiso.
- **`datasources/ubicacion_supabase_datasource.dart`**:
  - Único lugar que importa `supabase_flutter` para ubicaciones. Inserta/actualiza la posición del `vehiculo_id` y expone un `.stream(primaryKey: ['id'])` sobre la tabla `posiciones`.
- **`repositories/ubicacion_repository_impl.dart`**:
  - Conecta `GpsDataSource` y `UbicacionSupabaseDataSource`.

### 3. Capa Presentation (`lib/presentation/`)
- **`providers/ubicacion_provider.dart`**:
  - Para el conductor: estado `permisoDenegado` (bool) y `ubicacionActual` (`Ubicacion?`). Al iniciar en `ConductorScreen`, ejecuta el caso de uso; si se niega el permiso, marca `permisoDenegado = true` sin lanzar error ni cerrar la app.
  - Para el supervisor: expone el stream/estado de la última `Ubicacion` del vehículo.
- **`screens/conductor_screen.dart`**:
  - Al abrirse, inicia el seguimiento.
  - Si `permisoDenegado == true`, muestra en pantalla un mensaje claro explicando que se necesita el permiso de ubicación para reportar el traslado del vehículo al supervisor (sin cerrar la app).
- **`screens/supervisor_screen.dart`**:
  - Integra `FlutterMap` (de `flutter_map` con tiles gratuitos de `https://tile.openstreetmap.org/{z}/{x}/{y}.png`).
  - Muestra **dos marcadores**:
    1. Marcador fijo en el punto de entrega (`-0.2105, -78.4910`).
    2. Marcador dinámico del vehículo que se actualiza reactivamente cuando cambia la ubicación en `UbicacionProvider` sin recargar la pantalla.
