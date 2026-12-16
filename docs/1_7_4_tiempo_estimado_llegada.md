# Requisito 1.7.4: Tiempo Estimado de Llegada (ETA)

## Criterios de Aceptación (Gherkin)

### Escenario 1: Consulta de la ruta
- **Dado** que existe una posición del vehículo
- **Cuando** el supervisor abre su pantalla o presiona actualizar
- **Entonces** se muestran la distancia y el tiempo que faltan para llegar al punto de entrega por carretera

### Escenario 2: Falla de la API
- **Dado** que la consulta de la ruta falla
- **Cuando** el supervisor mira la tarjeta del tiempo de llegada
- **Entonces** se muestra "No se pudo calcular el tiempo de llegada" con un botón reintentar y la aplicación no se cierra

---

## Especificación Técnica (Clean Architecture)

### 1. Capa Domain (`lib/domain/`)
- **`entities/ruta_estimada.dart`**:
  - `double distanciaKm` (o metros formateables)
  - `int duracionMinutos` (o segundos formateables)
- **`repositories/ruta_repository.dart`**:
  - `Future<RutaEstimada> calcularRuta({required double origenLat, required double origenLng, required double destinoLat, required double destinoLng});`
- **`usecases/obtener_eta_usecase.dart`**:
  - Recibe la `Ubicacion` actual del vehículo y consulta `RutaRepository` hacia `AppConstants.destinoLat` (`-0.2105`) y `AppConstants.destinoLng` (`-78.4910`).

### 2. Capa Data (`lib/data/`)
- **`models/ruta_estimada_model.dart`**:
  - Parsea la respuesta JSON de OSRM (`routes[0].distance` en metros y `routes[0].duration` en segundos).
- **`datasources/osrm_ruta_datasource.dart`**:
  - Único lugar que importa `package:http/http.dart`.
  - Consulta la API pública gratuita de OSRM:
    `https://router.project-osrm.org/route/v1/driving/$origenLng,$origenLat;$destinoLng,$destinoLat?overview=false`
  - Nota crítica OSRM: el orden en la URL es `longitud,latitud`.
  - Si `statusCode != 200` o falla la red / timeout, lanza una excepción controlada (`RutaException`) para que nunca cierre la aplicación.
- **`repositories/ruta_repository_impl.dart`**:
  - Implementa `RutaRepository` delegando a `OsrmRutaDataSource`.

### 3. Capa Presentation (`lib/presentation/`)
- **`providers/eta_provider.dart`**:
  - Estados: `cargando` (bool), `rutaEstimada` (`RutaEstimada?`), `errorMensaje` (`String?`).
  - Método `actualizarEta(Ubicacion? ubicacionVehiculo)`:
    - Si existe una posición del vehículo, ejecuta `ObtenerEtaUseCase`.
    - Si tiene éxito, guarda `rutaEstimada` y limpia `errorMensaje`.
    - Si ocurre cualquier error (`catch`), captura la excepción sin crashear la app y asigna `errorMensaje = "No se pudo calcular el tiempo de llegada"`.
- **`widgets/tarjeta_eta_widget.dart`** (integrado en `SupervisorScreen`):
  - Si hay datos válidos: muestra distancia (ej. `4.2 km`) y tiempo estimado por carretera (ej. `12 min`) junto con un botón `"Actualizar"`.
  - Si `errorMensaje != null`: muestra el texto exacto `"No se pudo calcular el tiempo de llegada"` y un botón `"Reintentar"` que vuelve a llamar a `actualizarEta`.
- **`screens/supervisor_screen.dart`**:
  - Al abrirse (si ya existe posición del vehículo) y al presionar `"Actualizar"`, invoca `etaProvider.actualizarEta(...)`.
