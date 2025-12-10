import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';

class DailyForecastListScreen extends StatefulWidget {
  const DailyForecastListScreen({super.key});

  @override
  State<DailyForecastListScreen> createState() =>
      _DailyForecastListScreenState();
}

class _DailyForecastListScreenState extends State<DailyForecastListScreen> {
  final WeatherService weatherService = WeatherService();
  final String defaultCity = 'Jerusalem';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daily Forecast')),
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
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Image.network(day.iconUrl, width: 64, height: 64),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _formatDate(day.date),
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    day.conditionText,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildInfoItem(
                              'High',
                              '${day.maxTemp.toStringAsFixed(1)}°C',
                              Icons.arrow_upward,
                              Colors.red,
                            ),
                            _buildInfoItem(
                              'Low',
                              '${day.minTemp.toStringAsFixed(1)}°C',
                              Icons.arrow_downward,
                              Colors.blue,
                            ),
                            _buildInfoItem(
                              'Rain',
                              '${day.chanceOfRain.toStringAsFixed(0)}%',
                              Icons.water_drop,
                              Colors.lightBlue,
                            ),
                          ],
                        ),
                      ],
                    ),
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
      return 'Today - ${DateFormat('MMM d').format(date)}';
    } else if (date.day == now.day + 1 && date.month == now.month) {
      return 'Tomorrow - ${DateFormat('MMM d').format(date)}';
    } else {
      return DateFormat('EEEE, MMM d').format(date);
    }
  }

  Widget _buildInfoItem(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
        Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
