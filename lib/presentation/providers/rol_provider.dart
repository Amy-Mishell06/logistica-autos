import 'package:flutter/foundation.dart';

import '../../domain/entities/rol_usuario.dart';
import '../../domain/usecases/cerrar_sesion_rol_usecase.dart';
import '../../domain/usecases/iniciar_seguimiento_ubicacion_usecase.dart';

class RolProvider extends ChangeNotifier {
  RolProvider(this._cerrarSesionRolUseCase, {this._iniciarSeguimientoUseCase});

  final CerrarSesionRolUseCase _cerrarSesionRolUseCase;
  final IniciarSeguimientoUbicacionUseCase? _iniciarSeguimientoUseCase;
  RolUsuario? _rolActivo;

  RolUsuario? get rolActivo => _rolActivo;

  void seleccionarRol(RolUsuario rol) {
    _rolActivo = rol;
    notifyListeners();
  }

  Future<void> salirDeRol() async {
    await _cerrarSesionRolUseCase.ejecutar();
    _iniciarSeguimientoUseCase?.detener();
    _rolActivo = null;
    notifyListeners();
  }
}
