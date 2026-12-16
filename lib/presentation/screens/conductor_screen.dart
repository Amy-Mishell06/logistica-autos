import 'package:material_ui/material_ui.dart';

import '../../domain/entities/rol_usuario.dart';
import '../providers/chat_provider.dart';
import '../providers/eta_provider.dart';
import '../providers/rol_provider.dart';
import '../providers/sensor_provider.dart';
import '../providers/ubicacion_provider.dart';
import '../widgets/chat_widget.dart';
import '../widgets/panel_simulador_widget.dart';
import 'inicio_screen.dart';

class ConductorScreen extends StatefulWidget {
  const ConductorScreen({
    super.key,
    required this.rolProvider,
    required this.ubicacionProvider,
    required this.sensorProvider,
    required this.etaProvider,
    required this.chatProvider,
  });

  final RolProvider rolProvider;
  final UbicacionProvider ubicacionProvider;
  final SensorProvider sensorProvider;
  final EtaProvider etaProvider;
  final ChatProvider chatProvider;

  @override
  State<ConductorScreen> createState() => _ConductorScreenState();
}

class _ConductorScreenState extends State<ConductorScreen> {
  @override
  void initState() {
    super.initState();
    widget.ubicacionProvider.iniciarSeguimiento();
    widget.sensorProvider.iniciar();
  }

  Future<void> _salir(BuildContext context) async {
    widget.sensorProvider.detener();
    await widget.rolProvider.salirDeRol();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => InicioScreen(
          rolProvider: widget.rolProvider,
          ubicacionProvider: widget.ubicacionProvider,
          sensorProvider: widget.sensorProvider,
          etaProvider: widget.etaProvider,
          chatProvider: widget.chatProvider,
        ),
      ),
      (route) => false,
    );
  }

  Future<void> _abrirChat(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        child: SizedBox(
          width: 480,
          height: 520,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: ChatWidget(
              chatProvider: widget.chatProvider,
              rolActual: RolUsuario.conductor,
            ),
          ),
        ),
      ),
    );
  }

  Widget _crearAvisoUbicacion() {
    return Card(
      color: const Color(0xFFFFF3D6),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.location_off, color: Color(0xFF9A5B00)),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Se necesita el permiso de ubicación para reportar '
                'el traslado del vehículo al supervisor',
                style: TextStyle(color: Color(0xFF68420B)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _crearTarjetaLectura(SensorProvider sensorProvider) {
    final lectura = sensorProvider.lecturaActual;
    final progreso = (lectura / 20).clamp(0.0, 1.0).toDouble();

    return Card(
      color: Colors.white,
      elevation: 3,
      shadowColor: const Color(0x1A19324A),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: Color(0xFFE7EBF0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.speed, size: 34, color: Color(0xFF315F89)),
            const SizedBox(height: 12),
            Text(
              '${lectura.toStringAsFixed(2)} m/s²',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: const Color(0xFF1E2D3D),
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 20),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progreso,
                minHeight: 8,
                backgroundColor: const Color(0xFFE8EDF3),
                color: const Color(0xFF3977AD),
              ),
            ),
            const SizedBox(height: 18),
            Chip(
              avatar: const Icon(Icons.sensors, size: 18),
              label: Text(sensorProvider.fuenteLectura),
              backgroundColor: const Color(0xFFEAF2F9),
              side: BorderSide.none,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF4F6F9),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: Theme.of(context).textTheme.titleLarge?.copyWith(
          color: const Color(0xFF1E2D3D),
          fontWeight: FontWeight.w700,
        ),
        title: Row(
          children: [
            ClipOval(
              child: Image.asset(
                'assets/images/conductor.png',
                width: 28,
                height: 28,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),
            const Text('Conductor'),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () => _abrirChat(context),
            icon: const Icon(Icons.chat_bubble_outline),
            label: const Text('Chat'),
          ),
          TextButton.icon(
            onPressed: () => _salir(context),
            icon: const Icon(Icons.logout),
            label: const Text('Salir'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: AnimatedBuilder(
        animation: Listenable.merge([
          widget.ubicacionProvider,
          widget.sensorProvider,
        ]),
        builder: (context, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (widget.ubicacionProvider.permisoDenegado) ...[
                      _crearAvisoUbicacion(),
                      const SizedBox(height: 20),
                    ],
                    _crearTarjetaLectura(widget.sensorProvider),
                    const SizedBox(height: 20),
                    PanelSimuladorWidget(sensorProvider: widget.sensorProvider),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
