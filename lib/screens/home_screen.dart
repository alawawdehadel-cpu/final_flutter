import 'package:flutter/material.dart';

import '../data/destinations.dart';
import '../logic/recommendation_engine.dart';
import '../models/destination.dart';
import '../models/trip.dart';
import '../models/weather.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/common.dart';
import '../widgets/destination_image.dart';
import '../widgets/weather_widgets.dart';
import 'budget_screen.dart';
import 'create_trip_screen.dart';
import 'destination_details_screen.dart';
import 'trip_planner_screen.dart';

class HomeScreen extends StatefulWidget {
  final void Function(int tab) onSelectTab; // switches the bottom tab

  const HomeScreen({super.key, required this.onSelectTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Map<String, WeatherData> weather = {};
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    loadWeather(false);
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

  void openDestination(Destination d) {
    openScreen(context, DestinationDetailsScreen(destination: d));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, child) {
        return RefreshIndicator(
          onRefresh: () => loadWeather(true), // pull down to refresh
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text('Marhaba, traveler', style: TextStyle(color: Colors.grey)),
              const Text(
                'Where to next in Jordan?',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              // Smart pick
              if (loading) const Center(child: CircularProgressIndicator()),
              if (!loading) buildSmartPick(),

              // Upcoming trip
              SectionTitle(title: 'Upcoming trip', buttonText: 'All trips', onPressed: () => widget.onSelectTab(2)),
              buildUpcomingTrip(),

              // Quick actions
              const SectionTitle(title: 'Quick actions'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ActionChip(
                    avatar: const Icon(Icons.route_outlined),
                    label: const Text('Plan trip'),
                    onPressed: () => openScreen(context, const CreateTripScreen()),
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.explore_outlined),
                    label: const Text('Explore'),
                    onPressed: () => widget.onSelectTab(1),
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.account_balance_wallet_outlined),
                    label: const Text('Budget'),
                    onPressed: () => openScreen(context, const BudgetScreen()),
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.favorite_border),
                    label: const Text('Favorites'),
                    onPressed: () => widget.onSelectTab(3),
                  ),
                ],
              ),

              // Weather today
              const SectionTitle(title: 'Weather today'),
              buildWeatherRow(),

              // All destinations
              SectionTitle(title: 'Destinations', buttonText: 'See all', onPressed: () => widget.onSelectTab(1)),
              for (Destination d in destinations)
                Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: SizedBox(
                      width: 56,
                      height: 56,
                      child: DestinationImage(destination: d, height: 56, radius: 10),
                    ),
                    title: Text(d.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(d.categories.join(' · ')),
                    trailing: weather[d.id] == null ? null : Text(formatTemp(weather[d.id]!.temperature)),
                    onTap: () => openDestination(d),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  // The "smart pick" card: the best destination for the next days.
  Widget buildSmartPick() {
    SmartPick? pick = findSmartPick(weather);
    if (pick == null) {
      return const InfoBox(
        icon: Icons.cloud_off_outlined,
        text: 'We couldn’t load the forecast, so there is no smart pick right now. Pull down to try again.',
        color: Colors.grey,
      );
    }

    return Card(
      color: AppColors.primary,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Smart pick', style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 6),
            Text(
              '${pick.destination.name} looks good this week',
              style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              '${pick.goodDays} of the next 4 days are favorable, with highs around '
              '${formatTemp(pick.averageHigh)} and at most ${pick.maxRain}% chance of rain.',
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 12),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppColors.primary),
              onPressed: () => openDestination(pick.destination),
              child: const Text('View details'),
            ),
          ],
        ),
      ),
    );
  }

  // The next trip, or a message if there is none.
  Widget buildUpcomingTrip() {
    if (appState.upcomingTrips.isEmpty) {
      return Card(
        child: ListTile(
          leading: const Icon(Icons.event_outlined),
          title: const Text('No upcoming trips'),
          subtitle: const Text('Plan one in under a minute.'),
          trailing: FilledButton(
            onPressed: () => openScreen(context, const CreateTripScreen()),
            child: const Text('Create'),
          ),
        ),
      );
    }

    Trip trip = appState.upcomingTrips[0];
    int days = daysBetween(DateTime.now(), trip.startDate);
    String when = 'In progress';
    if (days == 1) when = 'Starts tomorrow';
    if (days > 1) when = 'Starts in $days days';

    return Card(
      child: ListTile(
        leading: const Icon(Icons.luggage_outlined),
        title: Text(trip.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('$when\n${formatMoney(trip.remaining)} left'),
        isThreeLine: true,
        trailing: const Icon(Icons.chevron_right),
        onTap: () => openScreen(context, TripPlannerScreen(trip: trip)),
      ),
    );
  }

  // A row of small weather cards.
  Widget buildWeatherRow() {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (error != null) {
      return InfoBox(
        icon: Icons.cloud_off_outlined,
        text: 'Weather couldn’t be loaded: $error',
        color: AppColors.red,
        button: TextButton(onPressed: () => loadWeather(true), child: const Text('Retry')),
      );
    }

    List<Widget> cards = [];
    for (Destination d in destinations) {
      if (weather[d.id] != null) {
        cards.add(SmallWeatherCard(
          name: d.name,
          weather: weather[d.id]!,
          onTap: () => openDestination(d),
        ));
      }
    }
    return SizedBox(
      height: 130,
      child: ListView(scrollDirection: Axis.horizontal, children: cards),
    );
  }
}
