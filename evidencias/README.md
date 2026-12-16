# Evidencias

Esta carpeta contiene seis capturas recibidas en formato JPEG. Muestran pantallas de la aplicación, pero no demuestran por sí solas flujos en tiempo real ni secuencias de acciones; consulta [VERIFICACION.md](../VERIFICACION.md) para el estado y alcance de cada escenario.

## Capturas disponibles

| Archivo | Contenido visible |
|---|---|
| `1_7_1_escenario_1_entrar_rol.jpeg` | Inicio con las opciones para entrar como conductor o supervisor. |
| `1_7_2_escenario_1_lectura_sensor_real.jpeg` | Pantalla del conductor con la fuente real y la lectura del sensor. |
| `1_7_2_escenario_2_sensor_simulado.jpeg` | Pantalla del conductor con la fuente simulada y el control del sensor. |
| `1_7_3_escenario_1_mapa_supervisor.jpeg` | Vista del mapa en la pantalla del supervisor; una captura no acredita el movimiento del marcador durante 15 segundos. |
| `1_7_3_escenario_2_permiso_ubicacion.jpeg` | Diálogo del sistema que solicita permiso de ubicación; no acredita que se haya denegado ni el mensaje posterior en la app. |
| `1_7_5_escenario_1_chat_supervisor.jpeg` | Chat abierto en la pantalla del supervisor; no acredita la recepción inmediata en otro dispositivo. |

## Capturas PNG pendientes

Guarda cada captura con el nombre exacto de la tabla. Para verificar acciones consecutivas o la actualización entre dispositivos, captura cada estado indicado durante la misma prueba.

| Archivo | Captura que debe realizarse |
|---|---|
| `1_7_1_escenario_2_salir_rol.png` | Inicio después de salir del rol, mostrando que se regresó a la pantalla de selección. |
| `1_7_2_escenario_2_frenazo_guardado.png` | Registro del frenazo aislado en Supabase con posición y magnitud visibles. |
| `1_7_2_escenario_2_sin_aviso.png` | Pantalla del supervisor después del frenazo aislado, sin aviso de conducción brusca. |
| `1_7_2_escenario_3_aviso_supervisor.png` | Aviso del supervisor después del segundo frenazo ocurrido antes de un minuto. |
| `1_7_2_escenario_3_mensaje_sistema.png` | Chat mostrando la alerta con remitente «Sistema». |
| `1_7_2_escenario_4_tiempos_frenazos.png` | Registros de Supabase que muestran los dos frenazos separados por más de 60 segundos. |
| `1_7_2_escenario_4_sin_aviso.png` | Pantalla del supervisor después del segundo frenazo separado, sin aviso. |
| `1_7_3_escenario_2_permiso_negado.png` | Pantalla del conductor tras negar el permiso, con el mensaje visible y la aplicación abierta. |
| `1_7_4_escenario_1_eta_calculada.png` | Supervisor mostrando distancia y duración por carretera. |
| `1_7_4_escenario_2_error_reintentar.png` | Error de ETA y botón «Reintentar» después de provocar un fallo de red o API. |
| `1_7_5_escenario_2_historial_chat.png` | Historial ordenado en el chat y un mensaje del sistema visualmente diferenciado. |
