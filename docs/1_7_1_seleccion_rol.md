# Requisito 1.7.1: Selección de Rol

## Criterios de Aceptación (Gherkin)

### Escenario 1: Entrar con un rol
- **Dado** que la aplicación muestra la pantalla de inicio con los botones "Entrar como conductor" y "Entrar como supervisor"
- **Cuando** el usuario presiona uno de los botones
- **Entonces** se abre la pantalla de ese rol

### Escenario 2: Salir de rol
- **Dado** que el usuario está en la pantalla de su rol
- **Cuando** presiona salir
- **Entonces** vuelve a la pantalla de inicio y la aplicación deja de enviar posiciones

---

## Especificación Técnica (Clean Architecture)

Implementar únicamente los siguientes archivos sin agregar lógica de mapas, chat ni sensores aún (solo dejar preparado el contrato/método para detener el envío de posiciones al salir):

1. **`lib/domain/entities/rol_usuario.dart`**
   - Enum `RolUsuario { conductor, supervisor }`.

2. **`lib/domain/repositories/ubicacion_repository.dart`**
   - Clase abstracta `UbicacionRepository` con el método `Future<void> detenerEnvioPosiciones();` (contrato necesario para cumplir el Escenario 2 sin acoplar la UI).

3. **`lib/data/repositories/ubicacion_repository_impl.dart`**
   - Implementación temporal de `UbicacionRepository` que implementa `detenerEnvioPosiciones()` (por ahora detiene cualquier suscripción/envío activo).

4. **`lib/domain/usecases/cerrar_sesion_rol_usecase.dart`**
   - Caso de uso `CerrarSesionRolUseCase` que recibe `UbicacionRepository` y ejecuta `detenerEnvioPosiciones()`.

5. **`lib/presentation/providers/rol_provider.dart`**
   - `ChangeNotifier` que gestiona el `RolUsuario?` activo.
   - Métodos: `seleccionarRol(RolUsuario rol)` y `Future<void> salirDeRol()` (este último ejecuta `CerrarSesionRolUseCase` y limpia el rol activo).

6. **`lib/presentation/screens/inicio_screen.dart`**
   - Pantalla de inicio con exactamente dos botones visibles:
     - `"Entrar como conductor"`
     - `"Entrar como supervisor"`
   - Al presionar cualquiera, actualiza el estado en `RolProvider` y navega a la pantalla correspondiente (`ConductorScreen` o `SupervisorScreen`).

7. **`lib/presentation/screens/conductor_screen.dart` y `lib/presentation/screens/supervisor_screen.dart`**
   - Pantallas base para cada rol.
   - Ambas deben incluir un botón visible `"Salir"` (por ejemplo en el `AppBar`).
   - Al presionar `"Salir"`, llama a `rolProvider.salirDeRol()` y regresa a `InicioScreen` (limpiando la pila de navegación con `pushAndRemoveUntil` o manejo de estado raíz para que no pueda volver atrás con el botón físico del teléfono).

8. **`lib/main.dart`**
   - Configurar `InicioScreen` como pantalla inicial inyectando `UbicacionRepositoryImpl`, `CerrarSesionRolUseCase` y `RolProvider` (usar `provider` o `ListenableBuilder` nativo de Flutter sin agregar paquetes extra innecesarios).
