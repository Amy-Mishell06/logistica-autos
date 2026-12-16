# Requisito 1.7.5: Chat en Tiempo Real

## Criterios de Aceptación (Gherkin)

### Escenario 1: Mensajes en tiempo real
- **Dado** que los dos roles tienen el chat abierto en dispositivos distintos
- **Cuando** uno envía un mensaje
- **Entonces** el otro lo ve aparecer sin recargar

### Escenario 2: Historial y mensajes del sistema
- **Dado** que existen mensajes guardados
- **Cuando** el usuario abre el chat
- **Entonces** ve los mensajes anteriores en orden, y los mensajes del sistema se distinguen de los escritos por las personas

---

## Especificación Técnica (Clean Architecture)

### Tabla Supabase Utilizada (`mensajes_chat` - ya definida en 1.7.2)
- `id` (PK), `vehiculo_id` (text), `remitente` (text: `'conductor'`, `'supervisor'`, `'sistema'`), `contenido` (text), `creado_en` (timestamptz).
- **Importante:** Habilitar Realtime (Replication) en la tabla `mensajes_chat` en Supabase.

### 1. Capa Domain (`lib/domain/`)
- **`entities/mensaje_chat.dart`**:
  - `String id`
  - `String remitente` (`'conductor'`, `'supervisor'`, o `'sistema'`)
  - `String contenido`
  - `DateTime creadoEn`
  - Helper getter `bool get esDelSistema => remitente == 'sistema';`
- **`repositories/chat_repository.dart`**:
  - `Stream<List<MensajeChat>> observarMensajes();` (emite tanto el historial inicial ordenado cronológicamente como los nuevos mensajes en tiempo real sin recargar).
  - `Future<void> enviarMensaje({required String remitente, required String contenido});`
- **`usecases/observar_chat_usecase.dart`**:
  - Retorna `Stream<List<MensajeChat>>` ordenado de forma ascendente por `creadoEn` (del más antiguo al más reciente).
- **`usecases/enviar_mensaje_usecase.dart`**:
  - Valida que el contenido no esté vacío (`trim().isNotEmpty`) y llama a `chatRepository.enviarMensaje(...)`.

### 2. Capa Data (`lib/data/`)
- **`models/mensaje_chat_model.dart`**:
  - Extiende `MensajeChat` con `fromJson` y `toJson` mapeando `vehiculo_id`, `remitente`, `contenido` y `creado_en`.
- **`datasources/chat_supabase_datasource.dart`**:
  - Único lugar que importa `supabase_flutter` para el chat.
  - Implementa `observarMensajes()` usando `.from('mensajes_chat').stream(primaryKey: ['id']).eq('vehiculo_id', AppConstants.vehiculoId).order('creado_en', ascending: true)`. Esto entrega automáticamente el historial existente en orden y actualiza el flujo en vivo cuando entra un mensaje nuevo.
  - Implementa `enviarMensaje(...)` haciendo `.insert(...)` en `mensajes_chat`.
- **`repositories/chat_repository_impl.dart`**:
  - Implementa `ChatRepository` delegando en `ChatSupabaseDataSource`.

### 3. Capa Presentation (`lib/presentation/`)
- **`providers/chat_provider.dart`**:
  - Suscrito a `ObservarChatUseCase`. Expone `List<MensajeChat> mensajes` y `Future<void> enviar(RolUsuario rolActual, String texto)`.
- **`widgets/chat_widget.dart`** (o `ChatScreen` accesible desde ambas pantallas):
  - Muestra la lista de mensajes en orden cronológico (con auto-scroll al final cuando llega un mensaje nuevo).
  - **Distinción visual clara (Escenario 2):**
    - **Mensajes del sistema (`mensaje.esDelSistema`):** Centrados, con estilo de alerta/banner diferenciado (ej. fondo ámbar o rojo suave, ícono de advertencia y etiqueta `"Sistema"`), claramente distintos a las burbujas de conversación.
    - **Mensajes propios:** Alineados a la derecha con color primario.
    - **Mensajes del otro rol:** Alineados a la izquierda con color neutro y etiqueta del remitente (`"Conductor"` o `"Supervisor"`).
  - Incluye campo de texto y botón `"Enviar"`.
- **`screens/conductor_screen.dart` y `screens/supervisor_screen.dart`**:
  - Integrar acceso directo al chat (ya sea como sección/panel o botón que abre `ChatWidget` / `ChatScreen`) para que tanto el conductor como el supervisor puedan conversar en vivo y ver los mensajes del sistema generados por los frenazos bruscos.
