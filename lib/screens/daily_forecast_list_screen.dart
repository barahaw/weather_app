import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/weather.dart';
import '../providers/weather_provider.dart';

class DailyForecastListScreen extends StatelessWidget {
  const DailyForecastListScreen({super.key});

  String _getDayName(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final checkDate = DateTime(date.year, date.month, date.day);
    final difference = checkDate.difference(today).inDays;

    if (difference == 0) return 'Today';
    if (difference == 1) return 'Tomorrow';
    return DateFormat('EEEE').format(date);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WeatherProvider>();
    final forecast = provider.forecast;

    return Scaffold(
      appBar: AppBar(title: const Text('Daily Forecast')),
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

    if (provider.error != null && forecast == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('Error: ${provider.error}'),
          ],
        ),
      );
    }

    if (forecast == null) {
      return const Center(child: Text('No forecast data'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: forecast.forecastDays.length,
      itemBuilder: (context, index) =>
          _buildForecastCard(forecast.forecastDays[index]),
    );
  }

  Widget _buildForecastCard(ForecastDay day) {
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
          Image.network(day.iconUrl, width: 48, height: 48),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getDayName(day.date),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'High: ${day.maxTemp.toStringAsFixed(0)}°C  Low: ${day.minTemp.toStringAsFixed(0)}°C',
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
