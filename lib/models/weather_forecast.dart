import 'weather.dart';

class WeatherForecast {
  final String cityName;
  final Weather currentWeather;
  final List<ForecastDay> forecastDays;

  const WeatherForecast({
    required this.cityName,
    required this.currentWeather,
    required this.forecastDays,
  });

  factory WeatherForecast.fromJson(Map<String, dynamic> json) {
    try {
      final forecastList = (json['forecast']?['forecastday'] as List?) ?? [];

      return WeatherForecast(
        cityName: json['location']?['name'] as String? ?? 'Unknown',
        currentWeather: Weather.fromJson(json),
        forecastDays: forecastList
            .map((day) => ForecastDay.fromJson(day as Map<String, dynamic>))
            .toList(),
      );
    } catch (e) {
      throw Exception('Failed to parse WeatherForecast from JSON: $e');
    }
  }

  @override
  String toString() =>
      'WeatherForecast(city: $cityName, current: $currentWeather, days: ${forecastDays.length})';
}
