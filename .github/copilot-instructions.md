# Reglas Estrictas del Proyecto - Logística de Autos

## Principio Fundamental (Contrato)
- Los escenarios Gherkin son el contrato estricto.
- **PROHIBIDO** agregar funcionalidades, botones, pantallas o lógica que no estén explícitamente descritas en los escenarios entregados.
- Si algo no está escrito en el escenario, NO se implementa.

## Arquitectura (Clean Architecture)
El proyecto sigue estrictamente la separación de responsabilidades en `lib/`:
- `lib/core/constants/`: Constantes globales (ej. destino lat: -0.2105, lng: -78.4910).
- `lib/domain/`: Dart puro. Entidades (`entities/`), interfaces de repositorios (`repositories/`) y casos de uso (`usecases/`). **NO puede importar Flutter, Supabase, HTTP ni paquetes de sensores.**
- `lib/data/`: Implementaciones concretas (`repositories/`), fuentes de datos (`datasources/`) y modelos (`models/`). Es la única capa autorizada para acceder a sensores (`sensors_plus`), GPS (`geolocator`), `supabase_flutter` y APIs externas (`http`).
- `lib/presentation/`: Interfaz de usuario (`screens/`, `widgets/`) y gestión de estado (`providers/`). **PROHIBIDO** que la UI importe directamente `data/`, `sensors_plus`, `geolocator`, `supabase_flutter` o `http`.

## Restricciones Técnicas
- **Sin autenticación:** No usar `supabase.auth`. Los roles ("conductor" y "supervisor") se manejan por selección directa en la app con datos quemados.
- **Idioma:** Todo el código (clases, variables, métodos) y textos visibles en la interfaz deben estar en español, coincidiendo exactamente con las etiquetas de los escenarios Gherkin.
