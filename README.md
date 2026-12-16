# Logística de Autos - Control de Traslado de Vehículos

Aplicación Flutter para el seguimiento de un vehículo durante su traslado. Permite seleccionar el rol de conductor o supervisor, registrar frenazos, consultar la ubicación y ruta estimada, y comunicarse mediante un chat asociado al vehículo.

[![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white)](https://dart.dev/)
[![Supabase](https://img.shields.io/badge/Supabase-3ECF8E?logo=supabase&logoColor=white)](https://supabase.com/)
[![OpenStreetMap](https://img.shields.io/badge/OpenStreetMap-7EBC6F?logo=openstreetmap&logoColor=white)](https://www.openstreetmap.org/)
[![OSRM](https://img.shields.io/badge/Rutas-OSRM-5E8C31)](https://project-osrm.org/)

## Contenido

- [Roles y funcionalidades](#roles-y-funcionalidades)
- [Vista de la aplicación y capturas](#vista-de-la-aplicacion-capturas)
- [Arquitectura limpia](#arquitectura-limpia)
- [Requisitos previos](#requisitos-previos)
- [Configuración de Supabase](#configuración-de-supabase)
- [Ejecución](#ejecución)
- [Verificación y evidencias](#verificación-y-evidencias)

## Roles y funcionalidades

La selección de rol se realiza directamente en la aplicación, sin autenticación. El flujo contempla dos roles:

| Rol | Funcionalidad |
|---|---|
| **Conductor** | Consulta la lectura del acelerómetro real o activa el simulador; los frenazos detectados se registran con la ubicación disponible. |
| **Supervisor** | Observa la posición del vehículo en el mapa, recibe las alertas de conducción brusca y consulta la ruta estimada. |

Funcionalidades compartidas:

- **Detección de frenazos bruscos:** se procesan lecturas del acelerómetro real o del simulador. El caso de uso registra cada frenazo detectado y genera una alerta cuando ocurren dos en menos de un minuto.
- **Seguimiento de ubicación:** la ubicación se envía a Supabase cada 15 segundos y se observa en el mapa de [OpenStreetMap](https://www.openstreetmap.org/) mediante `flutter_map`. El mapa muestra el marcador del vehículo cuando hay una posición disponible y un marcador para el destino fijo configurado en la aplicación.
- **Tiempo estimado de llegada (ETA):** la aplicación solicita a la API pública de [OSRM](https://project-osrm.org/) la distancia y duración de la ruta por carretera. Si falla el cálculo, muestra un mensaje de error y permite reintentar.
- **Chat en tiempo real:** conductor y supervisor comparten mensajes asociados al vehículo mediante Supabase Realtime. Los mensajes automáticos del sistema también se muestran en el chat.

<a id="vista-de-la-aplicacion-capturas"></a>
## Vista de la Aplicación / Capturas

Las siguientes capturas corresponden a archivos existentes en `evidencias/`. Son vistas estáticas; consulta [VERIFICACION.md](VERIFICACION.md) para conocer qué escenarios están validados y cuáles siguen pendientes.

| Inicio | Sensor real | Sensor simulado |
|---|---|---|
| ![Inicio con las opciones de conductor y supervisor](evidencias/1_7_1_escenario_1_entrar_rol.jpeg) | ![Pantalla del conductor con fuente real](evidencias/1_7_2_escenario_1_lectura_sensor_real.jpeg) | ![Pantalla del conductor con fuente simulada](evidencias/1_7_2_escenario_2_sensor_simulado.jpeg) |
| Muestra las dos opciones de rol. | Lectura del acelerómetro y etiqueta «Fuente: Real». | Control del sensor y etiqueta «Fuente: Simulada». |

| Mapa del supervisor | Solicitud de ubicación | Chat del supervisor |
|---|---|---|
| ![Vista del mapa del supervisor](evidencias/1_7_3_escenario_1_mapa_supervisor.jpeg) | ![Diálogo del sistema que solicita permiso de ubicación](evidencias/1_7_3_escenario_2_permiso_ubicacion.jpeg) | ![Chat abierto en la pantalla del supervisor](evidencias/1_7_5_escenario_1_chat_supervisor.jpeg) |
| Vista estática del mapa. | Diálogo de solicitud; no representa la denegación del permiso. | Conversación visible desde el rol supervisor. |

### Ilustraciones e icono

| Conductor | Supervisor | Icono de la aplicación |
|---|---|---|
| ![Ilustración del conductor](assets/images/conductor.png) | ![Ilustración del supervisor](assets/images/supervisor.svg) | ![Icono de launcher](assets/images/icono.png) |

## Arquitectura limpia

La lógica se organiza por responsabilidades dentro de `lib/`. Las integraciones con sensores, GPS, Supabase y servicios HTTP se mantienen en `data/`; `domain/` contiene entidades, contratos y casos de uso; y `presentation/` contiene las pantallas, widgets y estado.

```text
lib/
├── core/
│   └── constants/
│       └── app_constants.dart
├── domain/
│   ├── entities/
│   ├── repositories/
│   └── usecases/
├── data/
│   ├── datasources/       # GPS, sensores, Supabase y OSRM
│   ├── models/
│   └── repositories/     # Implementaciones de contratos del dominio
├── presentation/
│   ├── providers/
│   ├── screens/
│   └── widgets/
└── main.dart              # Inicialización e inyección de dependencias
```

## Requisitos previos

- Flutter instalado con una versión de Dart compatible con la restricción `^3.14.0` de `pubspec.yaml`.
- Un dispositivo o emulador para ejecutar la aplicación; para validar el GPS y el acelerómetro se requiere un dispositivo con esos sensores.
- Un proyecto Supabase configurado con las tablas descritas a continuación.
- Conexión a Internet para Supabase, los mosaicos del mapa y el servicio OSRM.

## Configuración de Supabase

La aplicación inicializa Supabase en `main.dart`. La URL del proyecto y la clave publicable se leen desde `lib/core/constants/app_constants.dart`; actualiza esos valores para el proyecto Supabase que vayas a utilizar. La aplicación no usa `supabase.auth`.

Crea las siguientes tablas en el esquema `public`. Estas columnas corresponden a las que lee o escribe el código:

```sql
create table if not exists public.posiciones (
  id bigint generated by default as identity primary key,
  vehiculo_id text not null unique,
  latitud double precision not null,
  longitud double precision not null,
  actualizado_en timestamptz not null default now()
);

create table if not exists public.frenazos (
  id bigint generated by default as identity primary key,
  vehiculo_id text not null,
  latitud double precision not null,
  longitud double precision not null,
  magnitud double precision not null,
  es_simulado boolean not null,
  creado_en timestamptz not null default now()
);

create table if not exists public.alertas (
  id bigint generated by default as identity primary key,
  vehiculo_id text not null,
  mensaje text not null,
  creado_en timestamptz not null default now()
);

create table if not exists public.mensajes_chat (
  id bigint generated by default as identity primary key,
  vehiculo_id text not null,
  remitente text not null,
  contenido text not null,
  creado_en timestamptz not null default now()
);
```

La aplicación usa el identificador de vehículo `vehiculo_demo_1`. `posiciones.vehiculo_id` debe ser único porque la posición se guarda mediante `upsert`. Para recibir actualizaciones de ubicación, alertas y chat, habilita las tablas `posiciones`, `alertas` y `mensajes_chat` en la publicación Realtime de Supabase.

Configura las políticas de Row Level Security de acuerdo con el entorno y las operaciones que utiliza la app. Como no hay inicio de sesión, no se puede asociar el acceso a un usuario autenticado. Para pruebas, utiliza un proyecto de desarrollo y políticas limitadas a las operaciones necesarias; no expongas una clave `service_role` en la aplicación ni habilites escritura pública en un proyecto de producción.

## Ejecución

Desde la raíz del proyecto:

```bash
flutter pub get
flutter run
```

Para generar el APK release:

```bash
flutter build apk --release
```

## Verificación y evidencias

Consulta la [matriz de verificación Gherkin](VERIFICACION.md) para ver el estado de cada escenario y el tipo de prueba realizado. La carpeta [evidencias/](evidencias/) contiene las instrucciones y los nombres previstos para las capturas. Los escenarios pendientes de validación real están identificados como no validados en la matriz.

Los recursos visuales de los roles y del icono de la aplicación están en `assets/images/`.
