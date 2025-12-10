import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather.dart';

class WeatherService {
  final String apiKey = '5bf85b4b2c414950bd375539251211';
  final String baseUrl = 'http://api.weatherapi.com/v1/current.json';
  final String forecastUrl = 'http://api.weatherapi.com/v1/forecast.json';

  Future<Weather> fetchWeather(String cityName) async {
    final response = await http.get(
      Uri.parse('$baseUrl?key=$apiKey&q=$cityName'),
    );

    if (response.statusCode == 200) {
      return Weather.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load weather');
    }
  }

  Future<WeatherForecast> fetchForecast(String cityName, {int days = 3}) async {
    final response = await http.get(
      Uri.parse(
        '$forecastUrl?key=$apiKey&q=$cityName&days=$days&aqi=no&alerts=no',
      ),
    );

    if (response.statusCode == 200) {
      return WeatherForecast.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load forecast');
    }
  }
}
