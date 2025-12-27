import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/app_drawer.dart';
import '../providers/weather_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather App'),
        actions: [
          Consumer<WeatherProvider>(
            builder: (context, provider, _) => IconButton(
              icon: const Icon(Icons.my_location),
              onPressed: provider.isLoading
                  ? null
                  : () async {
                      await provider.useCurrentLocation();
                      if (!context.mounted) return;
                      if (provider.error != null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(provider.error!)),
                        );
                      }
                    },
            ),
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: Consumer<WeatherProvider>(
        builder: (context, provider, _) => RefreshIndicator(
          onRefresh: provider.refresh,
          child: _buildBody(context, provider),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, WeatherProvider provider) {
    if (provider.isLoading && provider.weather == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.error != null && provider.weather == null) {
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

    if (provider.weather == null) {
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
                provider.weather!.cityName,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 10),
              Image.network(provider.weather!.iconUrl),
              const SizedBox(height: 10),
              Text(
                '${provider.weather!.temperature}°C',
                style: Theme.of(context).textTheme.displayMedium,
              ),
              Text(
                provider.weather!.conditionText,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
