import 'package:flutter/material.dart';

import '../screens/budget_screen.dart';
import '../screens/create_trip_screen.dart';
import '../screens/settings_screen.dart';
import 'common.dart';
import 'tripmate_logo.dart';

// The side menu (opened with the ☰ button).
class AppDrawer extends StatelessWidget {
  final void Function(int tab) onSelectTab;

  const AppDrawer({super.key, required this.onSelectTab});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        children: [
          const DrawerHeader(
            child: Row(
              children: [
                TripMateLogo(size: 44),
                SizedBox(width: 12),
                Text('TripMate', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home_outlined),
            title: const Text('Home'),
            onTap: () {
              Navigator.pop(context); // close the menu
              onSelectTab(0);
            },
          ),
          ListTile(
            leading: const Icon(Icons.explore_outlined),
            title: const Text('Explore Destinations'),
            onTap: () {
              Navigator.pop(context);
              onSelectTab(1);
            },
          ),
          ListTile(
            leading: const Icon(Icons.luggage_outlined),
            title: const Text('My Trips'),
            onTap: () {
              Navigator.pop(context);
              onSelectTab(2);
            },
          ),
          ListTile(
            leading: const Icon(Icons.favorite_border),
            title: const Text('Favorites'),
            onTap: () {
              Navigator.pop(context);
              onSelectTab(3);
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.add_circle_outline),
            title: const Text('Create Trip'),
            onTap: () {
              Navigator.pop(context);
              openScreen(context, const CreateTripScreen());
            },
          ),
          ListTile(
            leading: const Icon(Icons.account_balance_wallet_outlined),
            title: const Text('Budget Tracker'),
            onTap: () {
              Navigator.pop(context);
              openScreen(context, const BudgetScreen());
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Settings'),
            onTap: () {
              Navigator.pop(context);
              openScreen(context, const SettingsScreen());
            },
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () {
              Navigator.pop(context);
              showAboutTripMate(context);
            },
          ),
        ],
      ),
    );
  }
}

// Flutter's ready-made "About" window.
void showAboutTripMate(BuildContext context) {
  showAboutDialog(
    context: context,
    applicationName: 'TripMate',
    applicationVersion: '1.0.0',
    applicationIcon: const TripMateLogo(size: 48),
    applicationLegalese: 'Weather data by Open-Meteo.com',
    children: const [
      SizedBox(height: 12),
      Text('A travel planner for trips inside Jordan. Plan around the weather, track your budget in JOD '
          'and get simple rule-based tips. Everything is saved on your phone.'),
    ],
  );
}
