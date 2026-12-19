import 'package:flutter/material.dart';

import '../models/trip.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/trip_card.dart';
import 'budget_screen.dart';
import 'create_trip_screen.dart';
import 'trip_planner_screen.dart';

// The saved trips: upcoming first, then completed.
class MyTripsScreen extends StatelessWidget {
  const MyTripsScreen({super.key});

  Future<void> deleteTrip(BuildContext context, Trip trip) async {
    bool yes = await confirmDelete(context, 'Delete trip?', '“${trip.name}” and its expenses will be removed.');
    if (yes) {
      appState.deleteTrip(trip.id);
    }
  }

  // One trip card with its buttons.
  Widget buildCard(BuildContext context, Trip trip) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TripCard(
        trip: trip,
        onView: () => openScreen(context, TripPlannerScreen(trip: trip)),
        onBudget: () => openScreen(context, BudgetScreen(tripId: trip.id)),
        onDelete: () => deleteTrip(context, trip),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, child) {
        List<Trip> upcoming = appState.upcomingTrips;
        List<Trip> completed = appState.completedTrips;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Upcoming (${upcoming.length})', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            if (upcoming.isEmpty)
              EmptyView(
                icon: Icons.luggage_outlined,
                title: 'No upcoming trips',
                message: 'Plan your next trip in Jordan. Saved trips appear here.',
                buttonText: 'Create a trip',
                onPressed: () => openScreen(context, const CreateTripScreen()),
              ),
            for (Trip t in upcoming) buildCard(context, t),

            const SizedBox(height: 16),
            Text('Completed (${completed.length})', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            if (completed.isEmpty)
              const Text('Trips move here after their end date.', style: TextStyle(color: Colors.grey)),
            for (Trip t in completed) buildCard(context, t),
          ],
        );
      },
    );
  }
}
