import 'package:flutter/material.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';
import 'hourly_forecast_screen.dart';

class HourlyForecastListScreen extends StatefulWidget {
  const HourlyForecastListScreen({super.key});

  @override
  State<HourlyForecastListScreen> createState() =>
      _HourlyForecastListScreenState();
}

class _HourlyForecastListScreenState extends State<HourlyForecastListScreen> {
  final WeatherService weatherService = WeatherService();
  final String defaultCity = 'Jerusalem';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hourly Forecast')),
      body: FutureBuilder<WeatherForecast>(
        future: weatherService.fetchForecast(defaultCity),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            final forecast = snapshot.data!;
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: forecast.forecastDays.length,
              itemBuilder: (context, index) {
                final day = forecast.forecastDays[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: Image.network(day.iconUrl, width: 50, height: 50),
                    title: Text(
                      _formatDate(day.date),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Text(day.conditionText),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => HourlyForecastScreen(
                            cityName: defaultCity,
                            forecastDay: day,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: ${snapshot.error}'),
                ],
              ),
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    if (date.day == now.day && date.month == now.month) {
      return 'Today';
    } else if (date.day == now.day + 1 && date.month == now.month) {
      return 'Tomorrow';
    } else {
      final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return days[date.weekday - 1];
    }
  }
}
