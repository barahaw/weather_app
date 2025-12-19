// Re-export all models for backward compatibility
export 'hourly_forecast.dart';
export 'forecast_day.dart';
export 'weather_forecast.dart';

/// Represents current weather information for a location
class Weather {
  final String cityName;
  final double temperature;
  final String conditionText;
  final String iconUrl;

  const Weather({
    required this.cityName,
    required this.temperature,
    required this.conditionText,
    required this.iconUrl,
  });

  /// Creates a Weather instance from JSON API response
  factory Weather.fromJson(Map<String, dynamic> json) {
    try {
      return Weather(
        cityName: json['location']['name'] as String? ?? 'Unknown',
        temperature: (json['current']['temp_c'] as num?)?.toDouble() ?? 0.0,
        conditionText:
            json['current']['condition']['text'] as String? ?? 'Unknown',
        iconUrl:
            'https:${json['current']['condition']['icon'] as String? ?? ''}',
      );
    } catch (e) {
      throw Exception('Failed to parse Weather from JSON: $e');
    }
  }

  @override
  String toString() =>
      'Weather(city: $cityName, temp: $temperature°C, condition: $conditionText)';
}
