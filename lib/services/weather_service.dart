import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather.dart';

class WeatherService {
  final String apiKey = '5bf85b4b2c414950bd375539251211';
  final String forecastUrl = 'http://api.weatherapi.com/v1/forecast.json';

  /// Unified method: fetches current + 3-day + hourly forecast in one call
  /// [query] can be city name (e.g., "London") or coords (e.g., "51.5,-0.1")
  Future<WeatherForecast> getFullForecast(String query, {int days = 3}) async {
    final response = await http.get(
      Uri.parse('$forecastUrl?key=$apiKey&q=$query&days=$days&aqi=no&alerts=no'),
    );

    if (response.statusCode == 200) {
      return WeatherForecast.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load weather for "$query"');
    }
  }
}
