import 'package:flutter/material.dart';

import '../data/destinations.dart';
import '../models/destination.dart';
import '../models/trip.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'destination_image.dart';

// The card of a saved trip in "My Trips".
class TripCard extends StatelessWidget {
  final Trip trip;
  final VoidCallback onView;
  final VoidCallback onBudget;
  final VoidCallback onDelete;

  const TripCard({
    super.key,
    required this.trip,
    required this.onView,
    required this.onBudget,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    Destination destination = findDestination(trip.destinationId)!;

    // How much of the budget is used (0.0 to 1.0).
    double budgetUsed = trip.totalSpent / trip.budget;
    if (budgetUsed > 1) budgetUsed = 1;

    // How many activities are done (0.0 to 1.0).
    double progress = 0;
    if (trip.totalActivities > 0) {
      progress = trip.doneActivities / trip.totalActivities;
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DestinationImage(destination: destination, height: 110),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(trip.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text('${destination.name} · ${dateRange(trip.startDate, trip.endDate)} · ${trip.travelers} travelers'),
                const SizedBox(height: 12),
                Text('Budget: ${formatMoney(trip.totalSpent)} of ${formatMoney(trip.budget)}'),
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: budgetUsed,
                  color: trip.isOverBudget ? AppColors.red : null,
                ),
                const SizedBox(height: 10),
                Text('Progress: ${trip.doneActivities} of ${trip.totalActivities} activities'),
                const SizedBox(height: 4),
                LinearProgressIndicator(value: progress),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(onPressed: onView, child: const Text('View trip')),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(onPressed: onBudget, child: const Text('Budget')),
                    IconButton(
                      tooltip: 'Delete trip',
                      onPressed: onDelete,
                      icon: const Icon(Icons.delete_outline, color: AppColors.red),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
