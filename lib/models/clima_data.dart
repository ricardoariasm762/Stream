class ClimaData {
  final double temperatura;
  final double humedad;
  final double viento;
  final String condicion;
  final DateTime timestamp;

  ClimaData({
    required this.temperatura,
    required this.humedad,
    required this.viento,
    required this.condicion,
    required this.timestamp,
  });

  @override
  String toString() {
    return 'ClimaData(temp: $temperatura, hum: $humedad, viento: $viento, condicion: $condicion, time: $timestamp)';
  }
}
