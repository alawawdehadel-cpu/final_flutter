import 'package:flutter/material.dart';

import '../logic/recommendation_engine.dart';
import '../models/destination.dart';
import '../models/weather.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/common.dart';
import '../widgets/destination_image.dart';
import '../widgets/favorite_button.dart';
import '../widgets/weather_widgets.dart';
import 'create_trip_screen.dart';

class DestinationDetailsScreen extends StatefulWidget {
  final Destination destination;

  const DestinationDetailsScreen({super.key, required this.destination});

  @override
  State<DestinationDetailsScreen> createState() => _DestinationDetailsScreenState();
}

class _DestinationDetailsScreenState extends State<DestinationDetailsScreen> {
  WeatherData? weather;
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    loadWeather(false);
  }

  Future<void> loadWeather(bool refresh) async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      WeatherData result = await appState.getWeather(widget.destination, refresh: refresh);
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

  @override
  Widget build(BuildContext context) {
    Destination d = widget.destination;

    return Scaffold(
      appBar: AppBar(
        title: Text(d.name),
        actions: [FavoriteButton(destinationId: d.id)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          DestinationImage(destination: d, height: 220, radius: 16),
          const SizedBox(height: 16),
          Text(d.name, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          Text('${d.region}, Jordan', style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (String c in d.categories) Chip(label: Text(c)),
            ],
          ),
          const SizedBox(height: 8),
          Text(d.description, style: const TextStyle(fontSize: 15, height: 1.5)),

          const SectionTitle(title: 'Weather'),
          buildWeather(),

          const SectionTitle(title: 'Suggested activities'),
          for (ActivityIdea a in d.activities)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Icon(a.outdoor ? Icons.wb_sunny_outlined : Icons.home_outlined),
                title: Text(a.name),
                subtitle: Text(
                  '${a.slot} · ${a.outdoor ? 'Outdoor' : 'Indoor'} · '
                  '${a.cost == 0 ? 'Free' : '${formatMoney(a.cost)} per person'}',
                ),
              ),
            ),
          const SizedBox(height: 12),
          const InfoBox(
            icon: Icons.health_and_safety_outlined,
            text: 'Weather tips are not safety guarantees. Always check official warnings before you go.',
            color: AppColors.orange,
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            onPressed: () => openScreen(context, CreateTripScreen(destination: d)),
            icon: const Icon(Icons.route_outlined),
            label: Text('Plan a trip to ${d.name}'),
          ),
        ),
      ),
    );
  }

  Widget buildWeather() {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (error != null) {
      return InfoBox(
        icon: Icons.cloud_off_outlined,
        text: 'The forecast couldn’t load: $error',
        color: AppColors.red,
        button: TextButton(onPressed: () => loadWeather(true), child: const Text('Retry')),
      );
    }

    // The best days = days with favorable weather.
    List<String> bestDays = [];
    for (DayForecast day in weather!.days) {
      if (weatherStatus(day) == statusFavorable) {
        bestDays.add(dayDate(day.date));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CurrentWeatherCard(weather: weather!),
        const SizedBox(height: 16),
        Text('${weather!.days.length}-day forecast', style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ForecastList(days: weather!.days),
        const SizedBox(height: 16),
        const Text('Best days to visit', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(bestDays.isEmpty ? 'No ideal days in the forecast. Try indoor activities.' : bestDays.join('\n')),
      ],
    );
  }
}
