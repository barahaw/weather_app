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

  Future<void> refresh({
    bool weather = true,
    bool forecast = true,
    int days = 3,
  }) async {
    if (!weather && !forecast) return;

    await _executeAsyncOperation(
      operation: () async {
        if (weather && forecast) {
          final results = await Future.wait([
            _weatherService.fetchWeather(_city),
            _forecastService.fetchForecast(_city, days: days),
          ]);

          _weather = results[0] as Weather;
          _forecast = results[1] as WeatherForecast;
        } else if (weather) {
          _weather = await _weatherService.fetchWeather(_city);
        } else if (forecast) {
          _forecast = await _forecastService.fetchForecast(_city, days: days);
        }
      },
      errorMessage: 'Failed to refresh weather data for $_city',
    );
  }

  Future<void> useCurrentLocation({int days = 3}) async {
    await _executeAsyncOperation(
      operation: () async {
        final position = await _getCurrentPosition();
        await _fetchByCoords(position.latitude, position.longitude, days: days);
        _city = _weather?.cityName ?? 'Current Location';
      },
      errorMessage: 'Failed to load weather for current location',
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
    notifyListeners();
  }

  void _setError(String message) {
    _error = message;
    notifyListeners();
  }

  Future<void> _fetchByCoords(
    double latitude,
    double longitude, {
    int days = 3,
  }) async {
    final results = await Future.wait([
      _weatherService.fetchWeatherByCoords(latitude, longitude),
      _forecastService.fetchForecastByCoords(latitude, longitude, days: days),
    ]);

    _weather = results[0] as Weather;
    _forecast = results[1] as WeatherForecast;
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
