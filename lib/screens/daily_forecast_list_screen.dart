import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/weather.dart';
import '../services/forecast_service.dart';

/// Screen displaying daily weather forecasts
class DailyForecastListScreen extends StatefulWidget {
  const DailyForecastListScreen({super.key});

  @override
  State<DailyForecastListScreen> createState() =>
      _DailyForecastListScreenState();
}

class _DailyForecastListScreenState extends State<DailyForecastListScreen> {
  static const String _defaultCity = 'Jerusalem';
  static const String _screenTitle = 'Daily Forecast';
  static const double _iconSize = 32;
  static const double _verticalPadding = 8;
  static const double _horizontalPadding = 12;

  late final ForecastService _weatherService = ForecastService();

  String _getDayName(DateTime date) {
    final now = DateTime.now();
    final isToday =
        date.day == now.day && date.month == now.month && date.year == now.year;
    final isTomorrow =
        date.day == now.day + 1 &&
        date.month == now.month &&
        date.year == now.year;

    if (isToday) {
      return 'Today';
    } else if (isTomorrow) {
      return 'Tomorrow';
    } else {
      return DateFormat('EEEE').format(date);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(_screenTitle)),
      body: FutureBuilder<WeatherForecast>(
        future: _weatherService.fetchForecast(_defaultCity),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return _buildForecastList(snapshot.data!.forecastDays);
          } else if (snapshot.hasError) {
            return _buildErrorWidget(snapshot.error.toString());
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }

  Widget _buildForecastList(List<ForecastDay> forecastDays) {
    return ListView.builder(
      padding: const EdgeInsets.all(_verticalPadding),
      itemCount: forecastDays.length,
      itemBuilder: (context, index) => _buildForecastCard(forecastDays[index]),
    );
  }

  Widget _buildForecastCard(ForecastDay day) {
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
                _getDayName(day.date),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 4),
              Image.network(day.iconUrl, width: _iconSize, height: _iconSize),
              const SizedBox(height: 4),
              Text(
                'High: ${day.maxTemp.toStringAsFixed(0)}°C',
                style: const TextStyle(fontSize: 13),
              ),
              Text(
                'Low: ${day.minTemp.toStringAsFixed(0)}°C',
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
