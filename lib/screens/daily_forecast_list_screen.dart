import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/weather.dart';
import '../providers/weather_provider.dart';

class DailyForecastListScreen extends StatelessWidget {
  const DailyForecastListScreen({super.key});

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
    final provider = context.watch<WeatherProvider>();
    final forecast = provider.forecast;
    return Scaffold(
      appBar: AppBar(title: const Text('Daily Forecast')),
      body: RefreshIndicator(
        onRefresh: provider.refresh,
        child: Builder(
          builder: (context) {
            if (provider.isLoading && forecast == null) {
              return const Center(child: CircularProgressIndicator());
            }
            if (provider.error != null && forecast == null) {
              return _buildErrorWidget(provider.error!);
            }
            if (forecast == null) {
              return const Center(child: Text('No forecast data'));
            }
            return _buildForecastList(forecast.forecastDays);
          },
        ),
      ),
    );
  }

  Widget _buildForecastList(List<ForecastDay> forecastDays) {
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: forecastDays.length,
      itemBuilder: (context, index) => _buildForecastCard(forecastDays[index]),
    );
  }

  Widget _buildForecastCard(ForecastDay day) {
    return Container(
      margin: const EdgeInsets.only(bottom: 1),
      padding: const EdgeInsets.all(12),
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
              Image.network(day.iconUrl, width: 32, height: 32),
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
