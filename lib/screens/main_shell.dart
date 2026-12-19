import 'package:flutter/material.dart';

import '../widgets/app_drawer.dart';
import '../widgets/common.dart';
import 'create_trip_screen.dart';
import 'explore_screen.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';
import 'my_trips_screen.dart';
import 'settings_screen.dart';

// The main screen: top bar + side menu + bottom tabs.
// Tabs: 0 Home, 1 Explore, 2 My Trips, 3 Favorites.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int currentTab = 0;

  void selectTab(int tab) {
    setState(() {
      currentTab = tab;
    });
  }

  @override
  Widget build(BuildContext context) {
    List<String> titles = ['TripMate', 'Explore', 'My Trips', 'Favorites'];

    // The screen of each tab.
    List<Widget> tabs = [
      HomeScreen(onSelectTab: selectTab),
      const ExploreScreen(),
      const MyTripsScreen(),
      FavoritesScreen(onSelectTab: selectTab),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[currentTab]),
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => openScreen(context, const SettingsScreen()),
          ),
        ],
      ),
      drawer: AppDrawer(onSelectTab: selectTab),
      body: tabs[currentTab],
      floatingActionButton: FloatingActionButton(
        tooltip: 'Create trip',
        onPressed: () => openScreen(context, const CreateTripScreen()),
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentTab,
        onDestinationSelected: selectTab,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.explore_outlined), label: 'Explore'),
          NavigationDestination(icon: Icon(Icons.luggage_outlined), label: 'My Trips'),
          NavigationDestination(icon: Icon(Icons.favorite_border), label: 'Favorites'),
        ],
      ),
    );
  }
}
