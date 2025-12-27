import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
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
    return Scaffold(
      appBar: AppBar(title: const Text('Daily Forecast')),
      body: Consumer<WeatherProvider>(
        builder: (context, provider, _) {
          final forecast = provider.forecast;
          if (provider.isLoading && forecast == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (forecast == null) {
            return const Center(child: Text('No forecast data'));
          }
          return RefreshIndicator(
            onRefresh: provider.refresh,
            child: ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: forecast.forecastDays.length,
              itemBuilder: (context, index) {
                final day = forecast.forecastDays[index];
                return ListTile(
                  leading: Image.network(day.iconUrl, width: 48, height: 48),
                  title: Text(_getDayName(day.date)),
                  subtitle: Text(
                    'High: ${day.maxTemp.toStringAsFixed(0)}°C  Low: ${day.minTemp.toStringAsFixed(0)}°C',
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
