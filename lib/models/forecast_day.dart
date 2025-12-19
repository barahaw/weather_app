import 'hourly_forecast.dart';

class ForecastDay {
  final DateTime date;
  final double maxTemp;
  final double minTemp;
  final double avgTemp;
  final String conditionText;
  final String iconUrl;
  final double chanceOfRain;
  final List<HourlyForecast> hourlyForecasts;

  const ForecastDay({
    required this.date,
    required this.maxTemp,
    required this.minTemp,
    required this.avgTemp,
    required this.conditionText,
    required this.iconUrl,
    required this.chanceOfRain,
    required this.hourlyForecasts,
  });

  /// Creates a ForecastDay instance from JSON API response
  factory ForecastDay.fromJson(Map<String, dynamic> json) {
    try {
      final day = json['day'] as Map<String, dynamic>? ?? {};
      final hourList = (json['hour'] as List?) ?? [];

      return ForecastDay(
        date: DateTime.parse(
          json['date'] as String? ?? DateTime.now().toString(),
        ),
        maxTemp: (day['maxtemp_c'] as num?)?.toDouble() ?? 0.0,
        minTemp: (day['mintemp_c'] as num?)?.toDouble() ?? 0.0,
        avgTemp: (day['avgtemp_c'] as num?)?.toDouble() ?? 0.0,
        conditionText: day['condition']?['text'] as String? ?? 'Unknown',
        iconUrl: 'https:${day['condition']?['icon'] as String? ?? ''}',
        chanceOfRain: (day['daily_chance_of_rain'] as num?)?.toDouble() ?? 0.0,
        hourlyForecasts: hourList
            .map(
              (hour) => HourlyForecast.fromJson(hour as Map<String, dynamic>),
            )
            .toList(),
      );
    } catch (e) {
      throw Exception('Failed to parse ForecastDay from JSON: $e');
    }
  }

  @override
  String toString() =>
      'ForecastDay(date: $date, high: $maxTemp°C, low: $minTemp°C, condition: $conditionText)';
}
