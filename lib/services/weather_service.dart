import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather.dart';

class WeatherService {
  final String apiKey = '5bf85b4b2c414950bd375539251211';
  final String baseUrl = 'http://api.weatherapi.com/v1/current.json';

  Future<Weather> fetchWeatherByCoords(
    double latitude,
    double longitude,
  ) async {
    final response = await http.get(
      Uri.parse('$baseUrl?key=$apiKey&q=$latitude,$longitude'),
    );

    if (response.statusCode == 200) {
      return Weather.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load weather by coordinates');
    }
  }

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
}
