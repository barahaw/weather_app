import 'package:flutter/material.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';
import 'search_screen.dart';
import '../widgets/app_drawer.dart';

class HomeScreen extends StatefulWidget {
  final String? city;

  const HomeScreen({super.key, this.city});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<Weather> futureWeather;
  final WeatherService weatherService = WeatherService();

  @override
  void initState() {
    super.initState();
    futureWeather = weatherService.fetchWeather(widget.city ?? 'Jerusalem');
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.city != oldWidget.city) {
      futureWeather = weatherService.fetchWeather(widget.city ?? 'Jerusalem');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather App'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () async {
              final selectedCity = await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SearchScreen()),
              );
              if (selectedCity != null) {
                setState(() {
                  futureWeather = weatherService.fetchWeather(selectedCity);
                });
              }
            },
          ),
        ],
      ),
      drawer: AppDrawer(
        onCitySelected: (city) {
          setState(() {
            futureWeather = weatherService.fetchWeather(city);
          });
        },
      ),
      body: Center(
        child: FutureBuilder<Weather>(
          future: futureWeather,
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    snapshot.data!.cityName,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 10),
                  Image.network(snapshot.data!.iconUrl),
                  const SizedBox(height: 10),
                  Text(
                    '${snapshot.data!.temperature}°C',
                    style: Theme.of(context).textTheme.displayMedium,
                  ),
                  Text(
                    snapshot.data!.conditionText,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              );
            } else if (snapshot.hasError) {
              return Text('${snapshot.error}');
            }
            return const CircularProgressIndicator();
          },
        ),
      ),
    );
  }
}
