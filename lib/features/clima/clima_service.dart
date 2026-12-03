import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/app_failure.dart';
import 'clima_model.dart';

class ClimaService {
  final http.Client _client;

  ClimaService({http.Client? client}) : _client = client ?? http.Client();

  Future<Clima> buscarClimaAtual({
    double latitude = -21.245, // Lavras - MG
    double longitude = -44.999,
  }) async {
    final uri = Uri.parse(
      'https://api.open-meteo.com/v1/forecast?latitude=$latitude&longitude=$longitude¤t_weather=true',
    );

    try {
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 5));

      if (response.statusCode != 200) {
        throw AppFailure(
          'Serviço meteorológico indisponível (HTTP ${response.statusCode}).',
        );
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      return Clima.fromJson(decoded);
    } on TimeoutException {
      throw const AppFailure('Tempo limite excedido ao consultar o clima.');
    } on FormatException {
      throw const AppFailure('Resposta inválida do serviço de clima.');
    } catch (e) {
      if (e is AppFailure) rethrow;
      throw const AppFailure('Sem conexão para atualizar a previsão do tempo.');
    }
  }
}
