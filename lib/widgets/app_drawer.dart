import 'package:flutter/material.dart';
import '../screens/search_screen.dart';

class AppDrawer extends StatelessWidget {
  final Function(String) onCitySelected;

  const AppDrawer({super.key, required this.onCitySelected});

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
                  Icon(
                    Icons.cloud,
                    color: Colors.white,
                    size: 64,
                  ),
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
            leading: const Icon(Icons.location_city, color: Colors.blue),
            title: const Text(
              'Places',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
            onTap: () async {
              Navigator.pop(context); // Close the drawer
              final selectedCity = await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SearchScreen()),
              );
              if (selectedCity != null) {
                onCitySelected(selectedCity);
              }
            },
          ),
          const Divider(),
        ],
      ),
    );
  }
}
