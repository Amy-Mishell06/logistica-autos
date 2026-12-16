import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/rol_usuario.dart';
import '../providers/chat_provider.dart';
import '../providers/eta_provider.dart';
import '../providers/rol_provider.dart';
import '../providers/sensor_provider.dart';
import '../providers/ubicacion_provider.dart';
import 'conductor_screen.dart';
import 'supervisor_screen.dart';

class InicioScreen extends StatelessWidget {
  const InicioScreen({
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

  void _abrirConductor(BuildContext context) {
    rolProvider.seleccionarRol(RolUsuario.conductor);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ConductorScreen(
          rolProvider: rolProvider,
          ubicacionProvider: ubicacionProvider,
          sensorProvider: sensorProvider,
          etaProvider: etaProvider,
          chatProvider: chatProvider,
        ),
      ),
    );
  }

  void _abrirSupervisor(BuildContext context) {
    rolProvider.seleccionarRol(RolUsuario.supervisor);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SupervisorScreen(
          rolProvider: rolProvider,
          ubicacionProvider: ubicacionProvider,
          sensorProvider: sensorProvider,
          etaProvider: etaProvider,
          chatProvider: chatProvider,
        ),
      ),
    );
  }

  Widget _crearTarjeta({
    required Widget imagen,
    required String textoBoton,
    required VoidCallback alPresionar,
  }) {
    return Card(
      margin: EdgeInsets.zero,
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
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 190,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: imagen,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: alPresionar,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF315F89),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(textoBoton),
              ),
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
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final pantallaAncha = constraints.maxWidth >= 760;
            final tarjetaConductor = _crearTarjeta(
              imagen: Image.asset(
                'assets/images/conductor.png',
                fit: BoxFit.contain,
              ),
              textoBoton: 'Entrar como conductor',
              alPresionar: () => _abrirConductor(context),
            );
            final tarjetaSupervisor = _crearTarjeta(
              imagen: SvgPicture.asset(
                'assets/images/supervisor.svg',
                fit: BoxFit.contain,
              ),
              textoBoton: 'Entrar como supervisor',
              alPresionar: () => _abrirSupervisor(context),
            );

            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 32,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1040),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Control de Traslado de Vehículos',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineMedium
                                ?.copyWith(
                                  color: const Color(0xFF183B5B),
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: 36),
                          if (pantallaAncha)
                            Row(
                              children: [
                                Expanded(child: tarjetaConductor),
                                const SizedBox(width: 24),
                                Expanded(child: tarjetaSupervisor),
                              ],
                            )
                          else
                            Column(
                              children: [
                                tarjetaConductor,
                                const SizedBox(height: 20),
                                tarjetaSupervisor,
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
