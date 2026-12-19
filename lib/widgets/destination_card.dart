import 'package:flutter/material.dart';

import '../models/destination.dart';
import '../models/weather.dart';
import '../utils/formatters.dart';
import 'destination_image.dart';
import 'favorite_button.dart';

// The card of a destination in the Explore list.
class DestinationCard extends StatelessWidget {
  final Destination destination;
  final WeatherData? weather; // null = no weather loaded
  final VoidCallback onTap;

  const DestinationCard({super.key, required this.destination, required this.weather, required this.onTap});

  @override
  Widget build(BuildContext context) {
    // The weather line under the name.
    String weatherText = 'Weather unavailable';
    if (weather != null) {
      weatherText = '${formatTemp(weather!.temperature)} · ${weatherLabel(weather!.code)} · '
          'Wind ${weather!.windSpeed.round()} km/h';
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DestinationImage(destination: destination, height: 150),
            ListTile(
              title: Text(destination.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              subtitle: Text('${destination.region}\n$weatherText'),
              isThreeLine: true,
              trailing: FavoriteButton(destinationId: destination.id),
            ),
          ],
        ),
      ),
    );
  }
}
