import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';
import '../services/forecast_service.dart';

class WeatherProvider extends ChangeNotifier {
  final WeatherService _weatherService;
  final ForecastService _forecastService;

  String _city = 'Jerusalem';
  Weather? _weather;
  WeatherForecast? _forecast;
  bool _loading = false;
  String? _error;
  DateTime? _lastUpdated;

  WeatherProvider({
    WeatherService? weatherService,
    ForecastService? forecastService,
  }) : _weatherService = weatherService ?? WeatherService(),
       _forecastService = forecastService ?? ForecastService() {
    Future.microtask(_bootstrapWithLocation);
  }

  String get city => _city;
  Weather? get weather => _weather;
  WeatherForecast? get forecast => _forecast;
  bool get isLoading => _loading;
  String? get error => _error;
  DateTime? get lastUpdated => _lastUpdated;

  void setCity(String city) {
    if (city.trim().isEmpty) {
      _setError('City name cannot be empty');
      return;
    }

    if (city == _city) return;

    _city = city;
    notifyListeners();
    refresh();
  }

  Future<void> refresh() async {
    await _executeAsyncOperation(
      operation: () async {
        final results = await Future.wait([
          _weatherService.fetchWeather(_city),
          _forecastService.fetchForecast(_city, days: 3),
        ]);

        _weather = results[0] as Weather;
        _forecast = results[1] as WeatherForecast;
      },
      errorMessage: 'Failed to refresh weather data for $_city',
    );
  }

  Future<void> refreshWeatherOnly() async {
    await _executeAsyncOperation(
      operation: () async {
        _weather = await _weatherService.fetchWeather(_city);
      },
      errorMessage: 'Failed to refresh current weather for $_city',
    );
  }

  Future<void> useCurrentLocation() async {
    await _executeAsyncOperation(
      operation: () async {
        final position = await _getCurrentPosition();

        final results = await Future.wait([
          _weatherService.fetchWeatherByCoords(
            position.latitude,
            position.longitude,
          ),
          _forecastService.fetchForecastByCoords(
            position.latitude,
            position.longitude,
            days: 3,
          ),
        ]);

        _weather = results[0] as Weather;
        _forecast = results[1] as WeatherForecast;
        _city = _weather?.cityName ?? 'Current Location';
      },
      errorMessage: 'Failed to load weather for current location',
    );
  }

  Future<void> refreshForecastOnly({int days = 3}) async {
    await _executeAsyncOperation(
      operation: () async {
        _forecast = await _forecastService.fetchForecast(_city, days: days);
      },
      errorMessage: 'Failed to refresh forecast for $_city',
    );
  }

  void clearError() {
    if (_error != null) {
      _error = null;
      notifyListeners();
    }
  }

  Future<void> _executeAsyncOperation({
    required Future<void> Function() operation,
    required String errorMessage,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      await operation();
      _lastUpdated = DateTime.now();
    } catch (e) {
      _setError('$errorMessage: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
  }

  void _setError(String message) {
    _error = message;
  }

  Future<void> _bootstrapWithLocation() async {
    await useCurrentLocation();

    if (_weather == null || _forecast == null) {
      await refresh();
    }
  }

  Future<Position> _getCurrentPosition() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled');
    }

    var permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permission denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        'Location permissions are permanently denied. Enable them from settings.',
      );
    }

    return Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }
}
