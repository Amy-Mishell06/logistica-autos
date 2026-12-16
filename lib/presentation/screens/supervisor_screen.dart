import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../providers/rol_provider.dart';
import '../providers/ubicacion_provider.dart';
import '../providers/sensor_provider.dart';
import '../providers/eta_provider.dart';
import '../widgets/tarjeta_eta_widget.dart';
import '../providers/chat_provider.dart';
import '../../domain/entities/rol_usuario.dart';
import '../widgets/chat_widget.dart';
import 'inicio_screen.dart';

class SupervisorScreen extends StatefulWidget {
  const SupervisorScreen({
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
  State<SupervisorScreen> createState() => _SupervisorScreenState();
}

class _SupervisorScreenState extends State<SupervisorScreen> {
  @override
  void initState() {
    super.initState();
    widget.ubicacionProvider.iniciarObservacion();
    widget.sensorProvider.iniciarObservacionAlertas();
    widget.etaProvider.actualizarEta(widget.ubicacionProvider.ubicacionActual);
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
              rolActual: RolUsuario.supervisor,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = widget.ubicacionProvider;
    final sensorProvider = widget.sensorProvider;
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF4F6F9),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text('Supervisor'),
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
          provider,
          sensorProvider,
          widget.etaProvider,
        ]),
        builder: (context, _) {
          final ubicacion = provider.ubicacionActual;
          final alerta = sensorProvider.alertaActiva;
          final centro = ubicacion == null
              ? const LatLng(AppConstants.destinoLat, AppConstants.destinoLng)
              : LatLng(ubicacion.latitud, ubicacion.longitud);

          return Stack(
            children: [
              FlutterMap(
                options: MapOptions(initialCenter: centro, initialZoom: 15),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.logistica_autos',
                  ),
                  MarkerLayer(
                    markers: [
                      const Marker(
                        point: LatLng(
                          AppConstants.destinoLat,
                          AppConstants.destinoLng,
                        ),
                        width: 40,
                        height: 40,
                        child: Icon(Icons.location_on),
                      ),
                      if (ubicacion != null)
                        Marker(
                          point: LatLng(ubicacion.latitud, ubicacion.longitud),
                          width: 40,
                          height: 40,
                          child: const Icon(Icons.directions_car),
                        ),
                    ],
                  ),
                ],
              ),
              if (alerta != null)
                Positioned(
                  top: 16,
                  left: 16,
                  right: 16,
                  child: Card(
                    color: const Color(0xFFFFF3D6),
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.warning_amber_rounded,
                            color: Color(0xFF9A5B00),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              alerta,
                              style: const TextStyle(
                                color: Color(0xFF68420B),
                                fontWeight: FontWeight.w600,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 20,
                child: TarjetaEtaWidget(
                  etaProvider: widget.etaProvider,
                  onActualizar: () {
                    widget.etaProvider.actualizarEta(
                      widget.ubicacionProvider.ubicacionActual,
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
