import 'package:flutter/material.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';
import '../widgets/app_drawer.dart';

/// Home screen displaying current weather for a selected city
class HomeScreen extends StatefulWidget {
  final String? city;

  const HomeScreen({super.key, this.city});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const String _defaultCity = 'Jerusalem';
  static const String _appTitle = 'Weather App';

  late Future<Weather> futureWeather;
  final WeatherService _weatherService = WeatherService();

  @override
  void initState() {
    super.initState();
    _initializeWeather();
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.city != oldWidget.city) {
      _initializeWeather();
    }
  }

  void _initializeWeather() {
    futureWeather = _weatherService.fetchWeather(widget.city ?? _defaultCity);
  }

  void _onCitySelected(String city) {
    setState(() {
      futureWeather = _weatherService.fetchWeather(city);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(_appTitle)),
      drawer: AppDrawer(onCitySelected: _onCitySelected),
      body: _buildWeatherContent(),
    );
  }

  Widget _buildWeatherContent() {
    return Center(
      child: FutureBuilder<Weather>(
        future: futureWeather,
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return _buildWeatherDisplay(snapshot.data!);
          } else if (snapshot.hasError) {
            return _buildErrorWidget(snapshot.error.toString());
          }
          return const CircularProgressIndicator();
        },
      ),
    );
  }

  Widget _buildWeatherDisplay(Weather weather) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          weather.cityName,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 10),
        Image.network(weather.iconUrl),
        const SizedBox(height: 10),
        Text(
          '${weather.temperature}°C',
          style: Theme.of(context).textTheme.displayMedium,
        ),
        Text(
          weather.conditionText,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ],
    );
  }

  Widget _buildErrorWidget(String error) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.error_outline, size: 64, color: Colors.red),
        const SizedBox(height: 16),
        Text('Error: $error'),
      ],
    );
  }
}
