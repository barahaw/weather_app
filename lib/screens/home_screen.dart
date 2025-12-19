import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/app_drawer.dart';
import '../providers/weather_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WeatherProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text("Weather App"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: provider.isLoading ? null : () => provider.refresh(),
            tooltip: 'Refresh',
          ),
        ],
      ),
      drawer: AppDrawer(
        onCitySelected: (city) {
          provider.setCity(city);
        },
      ),
      body: RefreshIndicator(
        onRefresh: provider.refresh,
        child: _buildWeatherContent(context, provider),
      ),
    );
  }

  Widget _buildWeatherContent(BuildContext context, WeatherProvider provider) {
    if (provider.isLoading && provider.weather == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.error != null && provider.weather == null) {
      return _buildErrorWidget(provider.error!);
    }
    final weather = provider.weather;
    if (weather == null) {
      return const Center(child: Text('No data'));
    }
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: Column(
            children: [
              Text(
                weather.cityName,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 10),
              Image.network(weather.iconUrl),
              const SizedBox(height: 10),
              Text(
                '${weather.temperature}°C',
                style: Theme.of(context).textTheme.displayMedium,
              ),
              Text(
                weather.conditionText,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ],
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
