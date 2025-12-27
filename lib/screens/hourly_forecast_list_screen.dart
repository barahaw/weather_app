import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/weather.dart';
import '../providers/weather_provider.dart';

class HourlyForecastListScreen extends StatelessWidget {
  const HourlyForecastListScreen({super.key});

  String _formatTime(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  List<HourlyForecast> _extract(List<ForecastDay> days) {
    final all = <HourlyForecast>[];
    for (final d in days) {
      all.addAll(d.hourlyForecasts);
    }
    return all;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hourly Forecast')),
      body: Consumer<WeatherProvider>(
        builder: (context, provider, _) {
          final f = provider.forecast;
          if (provider.isLoading && f == null)
            return const Center(child: CircularProgressIndicator());
          if (f == null) return const Center(child: Text('No forecast data'));
          final list = _extract(f.forecastDays);
          return RefreshIndicator(
            onRefresh: provider.refresh,
            child: ListView.builder(
              itemCount: list.length,
              itemBuilder: (context, i) {
                final h = list[i];
                return ListTile(
                  leading: Image.network(h.iconUrl, width: 48, height: 48),
                  title: Text(_formatTime(h.time)),
                  subtitle: Text('${h.temperature.toStringAsFixed(0)}°C'),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
