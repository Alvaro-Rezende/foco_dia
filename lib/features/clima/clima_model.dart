class Clima {
  final double temperatura;
  final double velocidadeVento;
  final int codigoClima;

  const Clima({
    required this.temperatura,
    required this.velocidadeVento,
    required this.codigoClima,
  });

  factory Clima.fromJson(Map<String, dynamic> json) {
    final current = json['current_weather'] as Map<String, dynamic>?;
    if (current == null) {
      throw const FormatException('Dados de clima ausentes na resposta.');
    }
    return Clima(
      temperatura: (current['temperature'] as num).toDouble(),
      velocidadeVento: (current['windspeed'] as num).toDouble(),
      codigoClima: (current['weathercode'] as num).toInt(),
    );
  }

  String get descricao {
    if (codigoClima == 0) return 'Céu limpo';
    if (codigoClima <= 3) return 'Parcialmente nublado';
    if (codigoClima <= 67) return 'Chuva leve/moderada';
    return 'Instável / Tempestade';
  }
}
