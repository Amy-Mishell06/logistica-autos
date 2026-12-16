import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:logistica_autos/data/repositories/ubicacion_repository_impl.dart';
import 'package:logistica_autos/data/repositories/sensor_repository_impl.dart';
import 'package:logistica_autos/data/repositories/ruta_repository_impl.dart';
import 'package:logistica_autos/domain/entities/mensaje_chat.dart';
import 'package:logistica_autos/domain/entities/rol_usuario.dart';
import 'package:logistica_autos/domain/repositories/chat_repository.dart';
import 'package:logistica_autos/domain/usecases/cerrar_sesion_rol_usecase.dart';
import 'package:logistica_autos/domain/usecases/enviar_mensaje_usecase.dart';
import 'package:logistica_autos/domain/usecases/evaluar_frenazo_usecase.dart';
import 'package:logistica_autos/domain/usecases/iniciar_seguimiento_ubicacion_usecase.dart';
import 'package:logistica_autos/domain/usecases/observar_ubicacion_vehiculo_usecase.dart';
import 'package:logistica_autos/domain/usecases/obtener_eta_usecase.dart';
import 'package:logistica_autos/domain/usecases/observar_chat_usecase.dart';
import 'package:logistica_autos/main.dart';
import 'package:logistica_autos/presentation/providers/rol_provider.dart';
import 'package:logistica_autos/presentation/providers/ubicacion_provider.dart';
import 'package:logistica_autos/presentation/providers/sensor_provider.dart';
import 'package:logistica_autos/presentation/providers/eta_provider.dart';
import 'package:logistica_autos/presentation/providers/chat_provider.dart';

class _ChatRepositoryFalso implements ChatRepository {
  int cantidadObservaciones = 0;
  String? ultimoRemitenteEnviado;

  @override
  Stream<List<MensajeChat>> observarMensajes() {
    cantidadObservaciones++;
    return Stream.value([
      MensajeChat(
        id: 'sistema-1',
        remitente: 'sistema',
        contenido: 'ALERTA: Conducción peligrosa detectada.',
        creadoEn: DateTime.utc(2026),
      ),
    ]);
  }

  @override
  Future<void> enviarMensaje({
    required String remitente,
    required String contenido,
  }) async {
    ultimoRemitenteEnviado = remitente;
  }
}

void main() {
  UbicacionRepositoryImpl crearRepositorio() {
    return UbicacionRepositoryImpl();
  }

  RolProvider crearRolProvider(UbicacionRepositoryImpl repositorio) {
    return RolProvider(CerrarSesionRolUseCase(repositorio));
  }

  UbicacionProvider crearUbicacionProvider(
    UbicacionRepositoryImpl repositorio,
  ) {
    return UbicacionProvider(
      iniciarSeguimientoUseCase: IniciarSeguimientoUbicacionUseCase(
        repositorio,
      ),
      observarUbicacionUseCase: ObservarUbicacionVehiculoUseCase(repositorio),
    );
  }

  SensorProvider crearSensorProvider(UbicacionRepositoryImpl repositorio) {
    final ubicacionProvider = crearUbicacionProvider(repositorio);
    final sensorRepository = SensorRepositoryImpl();
    return SensorProvider(
      repositorio: sensorRepository,
      evaluarFrenazoUseCase: EvaluarFrenazoUseCase(sensorRepository),
      ubicacionProvider: ubicacionProvider,
    );
  }

  EtaProvider crearEtaProvider() {
    return EtaProvider(ObtenerEtaUseCase(RutaRepositoryImpl()));
  }

  ChatProvider crearChatProvider() {
    final repositorio = _ChatRepositoryFalso();
    return ChatProvider(
      observarChatUseCase: ObservarChatUseCase(repositorio),
      enviarMensajeUseCase: EnviarMensajeUseCase(repositorio),
    );
  }

  testWidgets('muestra los dos botones de selección de rol', (
    WidgetTester tester,
  ) async {
    final repositorio = crearRepositorio();
    await tester.pumpWidget(
      MyApp(
        rolProvider: crearRolProvider(repositorio),
        ubicacionProvider: crearUbicacionProvider(repositorio),
        sensorProvider: crearSensorProvider(repositorio),
        etaProvider: crearEtaProvider(),
        chatProvider: crearChatProvider(),
      ),
    );

    expect(find.text('Entrar como conductor'), findsOneWidget);
    expect(find.text('Entrar como supervisor'), findsOneWidget);
  });

  testWidgets('abre conductor y permite salir', (WidgetTester tester) async {
    final repositorio = crearRepositorio();
    final rolProvider = crearRolProvider(repositorio);
    await tester.pumpWidget(
      MyApp(
        rolProvider: rolProvider,
        ubicacionProvider: crearUbicacionProvider(repositorio),
        sensorProvider: crearSensorProvider(repositorio),
        etaProvider: crearEtaProvider(),
        chatProvider: crearChatProvider(),
      ),
    );

    await tester.tap(find.text('Entrar como conductor'));
    await tester.pumpAndSettle();

    expect(find.text('Conductor'), findsOneWidget);
    await tester.tap(find.text('Salir'));
    await tester.pumpAndSettle();

    expect(find.text('Entrar como conductor'), findsOneWidget);
    expect(rolProvider.rolActivo, isNull);
  });

  testWidgets('el chat muestra las alertas del sistema diferenciadas', (
    WidgetTester tester,
  ) async {
    final repositorio = crearRepositorio();
    await tester.pumpWidget(
      MyApp(
        rolProvider: crearRolProvider(repositorio),
        ubicacionProvider: crearUbicacionProvider(repositorio),
        sensorProvider: crearSensorProvider(repositorio),
        etaProvider: crearEtaProvider(),
        chatProvider: crearChatProvider(),
      ),
    );

    await tester.tap(find.text('Entrar como conductor'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chat'));
    await tester.pumpAndSettle();

    expect(find.text('Sistema'), findsOneWidget);
    expect(
      find.text('ALERTA: Conducción peligrosa detectada.'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextField), 'Mensaje de prueba');
    await tester.tap(find.text('Enviar'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '',
    );
  });

  test('el proveedor conserva una sola suscripción al flujo', () async {
    final repositorio = _ChatRepositoryFalso();
    final proveedor = ChatProvider(
      observarChatUseCase: ObservarChatUseCase(repositorio),
      enviarMensajeUseCase: EnviarMensajeUseCase(repositorio),
    );
    await Future<void>.delayed(Duration.zero);

    var notificaciones = 0;
    proveedor.addListener(() => notificaciones++);
    proveedor.iniciar();
    proveedor.iniciar();
    await proveedor.enviar(RolUsuario.conductor, 'En camino');

    expect(repositorio.cantidadObservaciones, 1);
    expect(repositorio.ultimoRemitenteEnviado, 'conductor');
    expect(notificaciones, 1);
    proveedor.dispose();
  });
}
