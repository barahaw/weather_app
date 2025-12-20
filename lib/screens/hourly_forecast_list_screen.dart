import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/weather.dart';
import '../providers/weather_provider.dart';

class HourlyForecastListScreen extends StatelessWidget {
  const HourlyForecastListScreen({super.key});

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
    final provider = context.watch<WeatherProvider>();
    final forecast = provider.forecast;

    return Scaffold(
      appBar: AppBar(title: const Text('Hourly Forecast')),
      body: RefreshIndicator(
        onRefresh: provider.refresh,
        child: _buildBody(provider, forecast),
      ),
    );
  }

  Widget _buildBody(WeatherProvider provider, WeatherForecast? forecast) {
    if (provider.isLoading && forecast == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (forecast == null) {
      return const Center(child: Text('No forecast data'));
    }

    final hourlyList = _extractHourlyForecasts(forecast.forecastDays);

    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: hourlyList.length,
      itemBuilder: (context, index) => _buildHourlyCard(hourlyList[index]),
    );
  }

  Widget _buildHourlyCard(HourlyForecast hourly) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Image.network(hourly.iconUrl, width: 48, height: 48),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _formatTime(hourly.time),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${hourly.temperature.toStringAsFixed(0)}°C',
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
