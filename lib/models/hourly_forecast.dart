class HourlyForecast {
  final DateTime time;
  final double temperature;
  final String conditionText;
  final String iconUrl;
  final double chanceOfRain;
  final double windSpeed;
  final int humidity;

  const HourlyForecast({
    required this.time,
    required this.temperature,
    required this.conditionText,
    required this.iconUrl,
    required this.chanceOfRain,
    required this.windSpeed,
    required this.humidity,
  });

  factory HourlyForecast.fromJson(Map<String, dynamic> json) {
    try {
      return HourlyForecast(
        time: DateTime.parse(
          json['time'] as String? ?? DateTime.now().toString(),
        ),
        temperature: (json['temp_c'] as num?)?.toDouble() ?? 0.0,
        conditionText: json['condition']['text'] as String? ?? 'Unknown',
        iconUrl: 'https:${json['condition']['icon'] as String? ?? ''}',
        chanceOfRain: (json['chance_of_rain'] as num?)?.toDouble() ?? 0.0,
        windSpeed: (json['wind_kph'] as num?)?.toDouble() ?? 0.0,
        humidity: (json['humidity'] as num?)?.toInt() ?? 0,
      ); 
    } catch (e) {
      throw Exception('Failed to parse HourlyForecast from JSON: $e');
    }
  }

  @override
  String toString() =>
      'HourlyForecast(time: $time, temp: $temperature°C, condition: $conditionText)';
}
