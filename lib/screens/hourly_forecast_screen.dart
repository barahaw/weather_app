import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/weather.dart';

class HourlyForecastScreen extends StatelessWidget {
  final String cityName;
  final ForecastDay forecastDay;

  const HourlyForecastScreen({
    super.key,
    required this.cityName,
    required this.forecastDay,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('EEEE, MMMM d, yyyy');
    final timeFormat = DateFormat('h:mm a');

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(cityName),
            Text(
              dateFormat.format(forecastDay.date),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildDaySummary(),
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Hourly Forecast',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: forecastDay.hourlyForecasts.length,
              itemBuilder: (context, index) {
                final hourly = forecastDay.hourlyForecasts[index];
                final isNow =
                    DateTime.now().hour == hourly.time.hour &&
                    DateTime.now().day == hourly.time.day;

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  color: isNow ? Colors.blue.shade50 : null,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 70,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                timeFormat.format(hourly.time),
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: isNow
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                              if (isNow)
                                Text(
                                  'Now',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.blue[700],
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Image.network(hourly.iconUrl, width: 50, height: 50),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                hourly.conditionText,
                                style: const TextStyle(fontSize: 14),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(
                                    Icons.water_drop,
                                    size: 14,
                                    color: Colors.blue[700],
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${hourly.chanceOfRain.toStringAsFixed(0)}%',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  const SizedBox(width: 12),
                                  Icon(
                                    Icons.air,
                                    size: 14,
                                    color: Colors.grey[600],
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${hourly.windSpeed.toStringAsFixed(0)} km/h',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${hourly.temperature.toStringAsFixed(1)}°C',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDaySummary() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade300, Colors.blue.shade600],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: const EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Column(
            children: [
              Image.network(forecastDay.iconUrl, width: 80, height: 80),
              Text(
                forecastDay.conditionText,
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSummaryItem(
                'High',
                '${forecastDay.maxTemp.toStringAsFixed(1)}°C',
                Icons.arrow_upward,
                Colors.red.shade200,
              ),
              const SizedBox(height: 8),
              _buildSummaryItem(
                'Low',
                '${forecastDay.minTemp.toStringAsFixed(1)}°C',
                Icons.arrow_downward,
                Colors.blue.shade200,
              ),
              const SizedBox(height: 8),
              _buildSummaryItem(
                'Rain',
                '${forecastDay.chanceOfRain.toStringAsFixed(0)}%',
                Icons.water_drop,
                Colors.lightBlue.shade200,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(color: Colors.white, fontSize: 14),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
