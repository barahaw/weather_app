import 'package:flutter/foundation.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';
import '../services/forecast_service.dart';

class WeatherProvider with ChangeNotifier {
  final WeatherService _weatherService = WeatherService();
  final ForecastService _forecastService = ForecastService();

  String _city = 'Jerusalem';
  Weather? _weather;
  WeatherForecast? _forecast;
  bool _loading = false;
  String? _error;
  DateTime? _lastUpdated;

  WeatherProvider() {
    Future.microtask(refresh);
  }

  String get city => _city;
  Weather? get weather => _weather;
  WeatherForecast? get forecast => _forecast;
  bool get isLoading => _loading;
  String? get error => _error;
  DateTime? get lastUpdated => _lastUpdated;

  void setCity(String city) {
    if (city == _city) return;
    _city = city;
    notifyListeners();
    refresh();
  }

  Future<void> refresh() async {
    _setLoading(true);
    _error = null;
    try {
      final current = await _weatherService.fetchWeather(_city);
      final fc = await _forecastService.fetchForecast(_city, days: 3);
      _weather = current;
      _forecast = fc;
      _lastUpdated = DateTime.now();
      _setLoading(false);
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
    }
  }

  Future<void> refreshWeatherOnly() async {
    _setLoading(true);
    _error = null;
    try {
      _weather = await _weatherService.fetchWeather(_city);
      _lastUpdated = DateTime.now();
      _setLoading(false);
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
    }
  }

  Future<void> refreshForecastOnly({int days = 3}) async {
    _setLoading(true);
    _error = null;
    try {
      _forecast = await _forecastService.fetchForecast(_city, days: days);
      _lastUpdated = DateTime.now();
      _setLoading(false);
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }
}
