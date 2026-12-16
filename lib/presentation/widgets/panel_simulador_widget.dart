import 'package:material_ui/material_ui.dart';

import '../providers/sensor_provider.dart';

class PanelSimuladorWidget extends StatelessWidget {
  const PanelSimuladorWidget({super.key, required this.sensorProvider});

  final SensorProvider sensorProvider;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: sensorProvider,
      builder: (context, _) {
        final lectura = sensorProvider.lecturaActual;
        return Card(
          color: Colors.white,
          elevation: 3,
          shadowColor: const Color(0x1A19324A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: const BorderSide(color: Color(0xFFE7EBF0)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(Icons.sensors, color: Color(0xFF315F89)),
                    const SizedBox(width: 10),
                    Text(
                      'Control de sensor',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: const Color(0xFF1E2D3D),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Real'),
                    Switch(
                      value: sensorProvider.esSimulado,
                      onChanged: sensorProvider.cambiarModoSimulado,
                    ),
                    const Text('Simulado'),
                  ],
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text('${lectura.toStringAsFixed(2)} m/s²'),
                ),
                Slider(
                  value: lectura.clamp(0, 20).toDouble(),
                  min: 0,
                  max: 20,
                  label: lectura.clamp(0, 20).toStringAsFixed(2),
                  onChanged: sensorProvider.cambiarSlider,
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: sensorProvider.presionarSimularFrenazo,
                    icon: const Icon(Icons.warning_amber_rounded),
                    label: const Text('Simular frenazo'),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFB54708),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
