import 'package:flutter/material.dart';

import '../data/destinations.dart';
import '../models/destination.dart';
import '../models/weather.dart';
import '../state/app_state.dart';
import '../utils/formatters.dart';
import '../widgets/common.dart';
import '../widgets/destination_image.dart';
import '../widgets/favorite_button.dart';
import 'create_trip_screen.dart';
import 'destination_details_screen.dart';

// The destinations the user saved with the heart button.
class FavoritesScreen extends StatelessWidget {
  final void Function(int tab) onSelectTab;

  const FavoritesScreen({super.key, required this.onSelectTab});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, child) {
        // Find the favorite destinations.
        List<Destination> favorites = [];
        for (Destination d in destinations) {
          if (appState.isFavorite(d.id)) {
            favorites.add(d);
          }
        }

        if (favorites.isEmpty) {
          return SingleChildScrollView(
            child: EmptyView(
              icon: Icons.favorite_border,
              title: 'No favorites yet',
              message: 'Tap the heart on any destination to save it here.',
              buttonText: 'Explore destinations',
              onPressed: () => onSelectTab(1),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: favorites.length,
          itemBuilder: (context, index) {
            Destination d = favorites[index];

            // Only show weather that was already downloaded.
            String weatherText = 'Open to load the forecast';
            WeatherData? weather = appState.weatherCache[d.id];
            if (weather != null) {
              weatherText = '${formatTemp(weather.temperature)} · ${weatherLabel(weather.code)}';
            }

            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  DestinationImage(destination: d, height: 120),
                  ListTile(
                    title: Text(d.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${d.region}\n$weatherText'),
                    isThreeLine: true,
                    trailing: FavoriteButton(destinationId: d.id),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => openScreen(context, DestinationDetailsScreen(destination: d)),
                            child: const Text('View'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: FilledButton(
                            onPressed: () => openScreen(context, CreateTripScreen(destination: d)),
                            child: const Text('Plan trip'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
