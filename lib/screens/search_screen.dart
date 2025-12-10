import 'package:flutter/material.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';
import 'forecast_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final List<String> cities = [
    'Jerusalem',
    'Gaza',
    'Ramallah',
    'Nablus',
    'Hebron',
    'Bethlehem',
    'Jenin',
    'Jericho',
    'Tulkarm',
    'Qalqilya',
    'Cairo',
    'Dubai',
    'Amman',
    'Beirut',
    'Riyadh',
    'Baghdad',
    'Damascus',
    'London',
    'New York',
    'Tokyo',
  ];

  List<String> filteredCities = [];
  final TextEditingController _searchController = TextEditingController();
  final WeatherService weatherService = WeatherService();

  @override
  void initState() {
    super.initState();
    filteredCities = cities;
    _searchController.addListener(_filterCities);
  }

  void _filterCities() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      filteredCities = cities.where((city) {
        return city.toLowerCase().contains(query);
      }).toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select City')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: 'Search',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: filteredCities.length,
              itemBuilder: (context, index) {
                final city = filteredCities[index];
                return FutureBuilder<Weather>(
                  future: weatherService.fetchWeather(city),
                  builder: (context, snapshot) {
                    if (snapshot.hasData) {
                      return Card(
                        child: ListTile(
                          leading: Image.network(snapshot.data!.iconUrl),
                          title: Text(city),
                          subtitle: Text(
                            '${snapshot.data!.temperature}°C - ${snapshot.data!.conditionText}',
                          ),
                          trailing: ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      ForecastScreen(cityName: city),
                                ),
                              );
                            },
                            child: const Text('View Forecast'),
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    ForecastScreen(cityName: city),
                              ),
                            );
                          },
                        ),
                      );
                    } else if (snapshot.hasError) {
                      return ListTile(
                        title: Text(city),
                        subtitle: const Text('Failed to load weather'),
                      );
                    }
                    return ListTile(
                      title: Text(city),
                      trailing: const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
