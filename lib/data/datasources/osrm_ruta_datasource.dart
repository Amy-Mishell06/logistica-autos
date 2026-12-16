import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/ruta_estimada_model.dart';

class OsrmRutaDataSource {
  OsrmRutaDataSource({http.Client? cliente})
    : _cliente = cliente ?? http.Client();

  final http.Client _cliente;

  Future<RutaEstimadaModel> calcular({
    required double origenLat,
    required double origenLng,
    required double destinoLat,
    required double destinoLng,
  }) async {
    final url = Uri.parse(
      'https://router.project-osrm.org/route/v1/driving/'
      '$origenLng,$origenLat;$destinoLng,$destinoLat?overview=false',
    );

    try {
      final respuesta = await _cliente
          .get(url)
          .timeout(const Duration(seconds: 10));
      if (respuesta.statusCode != 200) {
        throw const RutaException();
      }
      final json = jsonDecode(respuesta.body) as Map<String, dynamic>;
      return RutaEstimadaModel.fromJson(json);
    } on TimeoutException {
      throw const RutaException();
    } on RutaException {
      rethrow;
    } catch (_) {
      throw const RutaException();
    }
  }
}
