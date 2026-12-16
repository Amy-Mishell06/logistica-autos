import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:material_ui/material_ui.dart';

import 'core/constants/app_constants.dart';
import 'data/repositories/sensor_repository_impl.dart';
import 'data/repositories/ubicacion_repository_impl.dart';
import 'data/repositories/ruta_repository_impl.dart';
import 'data/repositories/chat_repository_impl.dart';
import 'domain/usecases/cerrar_sesion_rol_usecase.dart';
import 'domain/usecases/evaluar_frenazo_usecase.dart';
import 'domain/usecases/iniciar_seguimiento_ubicacion_usecase.dart';
import 'domain/usecases/observar_ubicacion_vehiculo_usecase.dart';
import 'domain/usecases/obtener_eta_usecase.dart';
import 'domain/usecases/observar_chat_usecase.dart';
import 'domain/usecases/enviar_mensaje_usecase.dart';
import 'presentation/providers/rol_provider.dart';
import 'presentation/providers/ubicacion_provider.dart';
import 'presentation/providers/sensor_provider.dart';
import 'presentation/providers/eta_provider.dart';
import 'presentation/providers/chat_provider.dart';
import 'presentation/screens/inicio_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: AppConstants.supabaseUrl,
    publishableKey: AppConstants.supabaseAnonKey,
  );

  final ubicacionRepository = UbicacionRepositoryImpl();
  final cerrarSesionRolUseCase = CerrarSesionRolUseCase(ubicacionRepository);
  final iniciarSeguimientoUseCase = IniciarSeguimientoUbicacionUseCase(
    ubicacionRepository,
  );
  final observarUbicacionUseCase = ObservarUbicacionVehiculoUseCase(
    ubicacionRepository,
  );
  final rolProvider = RolProvider(
    cerrarSesionRolUseCase,
    iniciarSeguimientoUseCase: iniciarSeguimientoUseCase,
  );
  final ubicacionProvider = UbicacionProvider(
    iniciarSeguimientoUseCase: iniciarSeguimientoUseCase,
    observarUbicacionUseCase: observarUbicacionUseCase,
  );
  final sensorRepository = SensorRepositoryImpl();
  final evaluarFrenazoUseCase = EvaluarFrenazoUseCase(sensorRepository);
  final sensorProvider = SensorProvider(
    repositorio: sensorRepository,
    evaluarFrenazoUseCase: evaluarFrenazoUseCase,
    ubicacionProvider: ubicacionProvider,
  );
  final rutaRepository = RutaRepositoryImpl();
  final obtenerEtaUseCase = ObtenerEtaUseCase(rutaRepository);
  final etaProvider = EtaProvider(obtenerEtaUseCase);
  final chatRepository = ChatRepositoryImpl();
  final observarChatUseCase = ObservarChatUseCase(chatRepository);
  final enviarMensajeUseCase = EnviarMensajeUseCase(chatRepository);
  final chatProvider = ChatProvider(
    observarChatUseCase: observarChatUseCase,
    enviarMensajeUseCase: enviarMensajeUseCase,
  );

  runApp(
    MyApp(
      rolProvider: rolProvider,
      ubicacionProvider: ubicacionProvider,
      sensorProvider: sensorProvider,
      etaProvider: etaProvider,
      chatProvider: chatProvider,
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({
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
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: InicioScreen(
        rolProvider: rolProvider,
        ubicacionProvider: ubicacionProvider,
        sensorProvider: sensorProvider,
        etaProvider: etaProvider,
        chatProvider: chatProvider,
      ),
    );
  }
}
