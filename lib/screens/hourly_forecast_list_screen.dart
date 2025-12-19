import 'package:flutter/material.dart';
import '../models/weather.dart';
import '../services/forecast_service.dart';

/// Screen displaying hourly weather forecasts
class HourlyForecastListScreen extends StatefulWidget {
  const HourlyForecastListScreen({super.key});

  @override
  State<HourlyForecastListScreen> createState() =>
      _HourlyForecastListScreenState();
}

class _HourlyForecastListScreenState extends State<HourlyForecastListScreen> {
  static const String _defaultCity = 'Jerusalem';
  static const String _screenTitle = 'Hourly Forecast';
  static const double _iconSize = 32;
  static const double _verticalPadding = 8;
  static const double _horizontalPadding = 12;

  late final ForecastService _weatherService = ForecastService();

  String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  List<HourlyForecast> _extractHourlyForecasts(List<ForecastDay> forecastDays) {
    final allHourly = <HourlyForecast>[];
    for (var day in forecastDays) {
      allHourly.addAll(day.hourlyForecasts);
    }
    return allHourly;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(_screenTitle)),
      body: FutureBuilder<WeatherForecast>(
        future: _weatherService.fetchForecast(_defaultCity),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            final hourlyList = _extractHourlyForecasts(
              snapshot.data!.forecastDays,
            );
            return _buildHourlyList(hourlyList);
          } else if (snapshot.hasError) {
            return _buildErrorWidget(snapshot.error.toString());
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }

  Widget _buildHourlyList(List<HourlyForecast> hourlyList) {
    return ListView.builder(
      padding: const EdgeInsets.all(_verticalPadding),
      itemCount: hourlyList.length,
      itemBuilder: (context, index) => _buildHourlyCard(hourlyList[index]),
    );
  }

  Widget _buildHourlyCard(HourlyForecast hourly) {
    return Container(
      margin: const EdgeInsets.only(bottom: 1),
      padding: const EdgeInsets.all(_horizontalPadding),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _formatTime(hourly.time),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 4),
              Image.network(
                hourly.iconUrl,
                width: _iconSize,
                height: _iconSize,
              ),
              const SizedBox(height: 4),
              Text(
                '${hourly.temperature.toStringAsFixed(0)}°C',
                style: const TextStyle(fontSize: 13),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildErrorWidget(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text('Error: $error'),
        ],
      ),
    );
  }
}
