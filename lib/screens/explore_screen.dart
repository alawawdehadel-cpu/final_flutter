import 'package:flutter/material.dart';

import '../data/destinations.dart';
import '../models/destination.dart';
import '../models/weather.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/destination_card.dart';
import 'destination_details_screen.dart';

// Search and filter the destinations. Shows live weather from the API.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final searchController = TextEditingController();
  String category = 'All';

  Map<String, WeatherData> weather = {};
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    loadWeather(false);
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // Downloads the weather of all destinations.
  Future<void> loadWeather(bool refresh) async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      Map<String, WeatherData> result = await appState.getAllWeather(refresh: refresh);
      if (!mounted) return;
      setState(() {
        weather = result;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  // The destinations that match the search text and the category.
  List<Destination> filteredDestinations() {
    String search = searchController.text.trim().toLowerCase();
    List<Destination> result = [];

    for (Destination d in destinations) {
      bool categoryOk = category == 'All' || d.categories.contains(category);
      bool searchOk = d.name.toLowerCase().contains(search) || d.region.toLowerCase().contains(search);
      if (categoryOk && searchOk) {
        result.add(d);
      }
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Search box
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: TextField(
            controller: searchController,
            decoration: const InputDecoration(
              hintText: 'Search by name or region',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
            onChanged: (text) {
              setState(() {}); // rebuild the list with the new text
            },
          ),
        ),

        // Category chips
        SizedBox(
          height: 56,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            children: [
              for (String c in ['All', ...destinationCategories])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(c),
                    selected: category == c,
                    onSelected: (selected) {
                      setState(() {
                        category = c;
                      });
                    },
                  ),
                ),
            ],
          ),
        ),

        Expanded(child: buildBody()),
      ],
    );
  }

  Widget buildBody() {
    // 1) Still loading
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    // 2) Error (for example no internet)
    if (error != null) {
      return SingleChildScrollView(
        child: EmptyView(
          icon: Icons.wifi_off,
          title: 'Could not load the weather',
          message: '$error Check your connection and try again.',
          buttonText: 'Retry',
          onPressed: () => loadWeather(true),
        ),
      );
    }

    // 3) Nothing matches the search
    List<Destination> list = filteredDestinations();
    if (list.isEmpty) {
      return SingleChildScrollView(
        child: EmptyView(
          icon: Icons.search_off,
          title: 'No destinations found',
          message: 'Try another name or category.',
          buttonText: 'Clear search',
          onPressed: () {
            searchController.clear();
            setState(() {
              category = 'All';
            });
          },
        ),
      );
    }

    // 4) The list
    return RefreshIndicator(
      onRefresh: () => loadWeather(true),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: list.length,
        itemBuilder: (context, index) {
          Destination d = list[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: DestinationCard(
              destination: d,
              weather: weather[d.id],
              onTap: () => openScreen(context, DestinationDetailsScreen(destination: d)),
            ),
          );
        },
      ),
    );
  }
}
