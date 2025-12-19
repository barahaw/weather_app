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
            final hourlyList = _extractHourlyForecasts(forecast.forecastDays);
            return _buildHourlyList(hourlyList);
          },
        ),
      ),
    );
  }

  Widget _buildHourlyList(List<HourlyForecast> hourlyList) {
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: hourlyList.length,
      itemBuilder: (context, index) => _buildHourlyCard(hourlyList[index]),
    );
  }

  Widget _buildHourlyCard(HourlyForecast hourly) {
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
                _formatTime(hourly.time),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 4),
              Image.network(hourly.iconUrl, width: 32, height: 32),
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
