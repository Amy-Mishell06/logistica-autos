# Requisito 1.7.2: Detección de Frenazos y Simulador Obligatorio

## Criterios de Aceptación (Gherkin)

### Escenario 1: Lectura del sensor
- **Dado** que el conductor tiene abierta su pantalla
- **Cuando** el teléfono se mueve
- **Entonces** se ve la lectura del acelerómetro actualizándose y la indicación de si es real o simulada

### Escenario 2: Frenazo aislado
- **Dado** que el conductor tiene abierta su pantalla
- **Cuando** se detecta un frenazo, con el sensor real o con el botón "Simular frenazo", y no hubo otro en el último minuto
- **Entonces** el frenazo se guarda con la posición, pero no se avisa al supervisor

### Escenario 3: Conducción brusca
- **Dado** que ya se registró un frenazo
- **Cuando** se detecta otro antes de que pase un minuto
- **Entonces** el supervisor ve un aviso en su pantalla y en el chat aparece un mensaje del sistema con la alerta

### Escenario 4: Frenazos separados
- **Dado** que ya se registró un frenazo
- **Cuando** el siguiente ocurre después de más de un minuto
- **Entonces** no se avisa al supervisor

---

## Especificación Técnica (Clean Architecture)

### Restricción Crítica del Simulador (Contrato)
- Debe existir un interruptor visible para pasar del sensor real al modo simulado, un control deslizante (Slider) para variar la lectura y un botón `"Simular frenazo"` que produzca el evento completo.
- En pantalla siempre debe verse si la lectura es **Real** o **Simulada**.
- **La pantalla del conductor NO debe cambiar de diseño ni tener ramas `if (esSimulado)` en la UI:** el cambio de fuente entre sensor real y simulador ocurre exclusivamente en la capa `Data` (`SensorRepositoryImpl`).

### Tablas Supabase Requeridas
- `frenazos`: `id` (PK), `vehiculo_id` (text), `latitud` (float8), `longitud` (float8), `magnitud` (float8), `es_simulado` (bool), `creado_en` (timestamptz).
- `mensajes_chat`: `id` (PK), `vehiculo_id` (text), `remitente` (text: `'conductor'`, `'supervisor'`, `'sistema'`), `contenido` (text), `creado_en` (timestamptz).
- `alertas`: `id` (PK), `vehiculo_id` (text), `mensaje` (text), `creado_en` (timestamptz).

### 1. Capa Domain (`lib/domain/`)
- **`entities/lectura_sensor.dart`**:
  - `double magnitudDesaceleracion` (en reposo sobre la mesa ronda `0.0`, usando aceleración lineal sin gravedad).
  - `bool esSimulado`.
- **`entities/frenazo.dart`**:
  - `double latitud`, `double longitud`, `double magnitud`, `bool esSimulado`, `DateTime fechaHora`.
- **`repositories/sensor_repository.dart`**:
  - `Stream<LecturaSensor> obtenerFlujoSensor();`
  - `bool get esModoSimulado;`
  - `void cambiarModoSimulado(bool activo);`
  - `void actualizarValorSimulado(double valor);`
  - `void dispararFrenazoSimulado();`
  - `Future<void> registrarFrenazo(Frenazo frenazo);`
  - `Future<void> emitirAlertaConduccionBrusca(Frenazo frenazo);` (guarda alerta para el supervisor e inserta mensaje de `'sistema'` en `mensajes_chat`).
  - `Stream<String> observarAlertasSupervisor();`
- **`usecases/evaluar_frenazo_usecase.dart`**:
  - Regla de negocio pura:
    1. Recibe el nuevo `Frenazo` (con la posición actual del vehículo).
    2. Siempre guarda el frenazo (`registrarFrenazo`).
    3. Compara `fechaHora` con el `ultimoFrenazoRegistrado`.
    4. Si existe un frenazo previo y `nuevo.fechaHora.difference(ultimo.fechaHora).inSeconds < 60`: ejecuta `emitirAlertaConduccionBrusca(nuevo)`.
    5. Si pasaron 60 segundos o más (`>= 60`), NO emite alerta.
    6. Actualiza `ultimoFrenazoRegistrado = nuevo`.

### 2. Capa Data (`lib/data/`)
- **`datasources/sensor_real_datasource.dart`**:
  - Importa `sensors_plus` y usa `userAccelerometerEventStream()` (descuenta gravedad, por lo que quieto en la mesa ronda `0.0`). Calcula la magnitud y detecta picos bruscos que duren una fracción de segundo (ej. umbral > 12.0 m/s²).
- **`datasources/sensor_simulado_datasource.dart`**:
  - Mantiene un `StreamController<double>.broadcast()`, el valor actual del slider y un método `simularFrenazo()` que emite un pico brusco y vuelve al valor del slider tras una fracción de segundo.
- **`datasources/frenazo_supabase_datasource.dart`**:
  - Guarda en `frenazos`. Al emitir alerta, inserta en `alertas` y también inserta en `mensajes_chat` con `remitente: 'sistema'` y `contenido: 'ALERTA: Conducción peligrosa detectada (2 frenazos bruscos en menos de 1 minuto).'`. Expone stream de `alertas` para el supervisor.
- **`repositories/sensor_repository_impl.dart`**:
  - Unifica `SensorRealDataSource` y `SensorSimuladoDataSource` en un único `Stream<LecturaSensor>` según el interruptor activo, de modo que la capa de presentación consume siempre el mismo flujo sin saber de dónde viene.

### 3. Capa Presentation (`lib/presentation/`)
- **`providers/sensor_provider.dart`**:
  - Escucha `obtenerFlujoSensor()`. Expone `lecturaActual` (`double`), `esSimulado` (`bool`), `cambiarModoSimulado(bool)`, `cambiarSlider(double)` y `presionarSimularFrenazo()`. Cuando detecta evento de frenazo, toma la ubicación actual y llama a `EvaluarFrenazoUseCase`.
  - Para el supervisor: escucha `observarAlertasSupervisor()` y expone `alertaActiva` (`String?`).
- **`widgets/panel_simulador_widget.dart`**:
  - Contiene el interruptor (Switch) Real / Simulado, el Slider para variar la lectura y el botón `"Simular frenazo"`.
- **`screens/conductor_screen.dart`**:
  - Muestra la lectura numérica del acelerómetro actualizándose en vivo y una etiqueta visible indicando `"Fuente: Real"` o `"Fuente: Simulada"` (misma interfaz para ambos modos) + `PanelSimuladorWidget`.
- **`screens/supervisor_screen.dart`**:
  - Muestra un aviso visual destacado en pantalla cuando `alertaActiva` recibe la alerta de conducción brusca.
