import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/weather_provider.dart';
import '../screens/list_city_screen.dart';
import '../screens/home_screen.dart';
import '../screens/hourly_forecast_list_screen.dart';
import '../screens/daily_forecast_list_screen.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue, Colors.lightBlueAccent],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: SizedBox(
              width: double.infinity,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.cloud, color: Colors.white, size: 64),
                  SizedBox(height: 10),
                  Text(
                    'Weather App',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home, color: Colors.black54),
            title: const Text(
              'Home',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
            ),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const HomeScreen()),
                (route) => false,
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.access_time, color: Colors.black54),
            title: const Text(
              'Hourly Forecast',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
            ),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const HourlyForecastListScreen(),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.calendar_today, color: Colors.black54),
            title: const Text(
              'Daily Forecast',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
            ),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const DailyForecastListScreen(),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.location_on, color: Colors.black54),
            title: const Text(
              'Places',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
            ),
            onTap: () async {
              // Capture the provider reference before the drawer is popped.
              final weatherProvider = Provider.of<WeatherProvider>(
                context,
                listen: false,
              );

              Navigator.pop(context);
              final selectedCity = await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ListCityScreen()),
              );
              if (selectedCity != null) {
                weatherProvider.setCity(selectedCity);
              }
            },
          ),
          const Spacer(),
        ],
      ),
    );
  }
}
