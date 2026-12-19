import 'package:flutter/material.dart';

import '../data/destinations.dart';
import '../logic/recommendation_engine.dart';
import '../models/destination.dart';
import '../models/trip.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/common.dart';
import '../widgets/destination_image.dart';
import '../widgets/form_sheets.dart';
import 'budget_screen.dart';
import 'create_trip_screen.dart';

// The trip plan: budget, recommendations and the day-by-day activities.
class TripPlannerScreen extends StatefulWidget {
  final Trip trip;

  const TripPlannerScreen({super.key, required this.trip});

  @override
  State<TripPlannerScreen> createState() => _TripPlannerScreenState();
}

class _TripPlannerScreenState extends State<TripPlannerScreen> {
  int selectedDay = 0; // the day shown in the itinerary

  Trip get trip => widget.trip;

  // Call this after every change: it rebuilds the screen,
  // and saves the trip if it was already saved.
  void tripChanged() {
    setState(() {});
    if (appState.isSaved(trip.id)) {
      appState.saveTrip(trip);
    }
  }

  // "Save trip" button
  Future<void> saveTrip() async {
    if (appState.isSaved(trip.id)) {
      showMessage(context, 'All changes are saved.');
      return;
    }
    appState.saveTrip(trip);
    setState(() {});

    // Ask what to do next.
    String? choice = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          icon: const Icon(Icons.check_circle, color: AppColors.green, size: 48),
          title: const Text('Trip saved'),
          content: Text('“${trip.name}” is saved on this device.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, 'ok'), child: const Text('OK')),
            FilledButton(onPressed: () => Navigator.pop(context, 'budget'), child: const Text('Track budget')),
          ],
        );
      },
    );
    if (!mounted) return;
    if (choice == 'budget') {
      openScreen(context, BudgetScreen(tripId: trip.id));
    }
  }

  void openBudget() {
    if (!appState.isSaved(trip.id)) {
      appState.saveTrip(trip);
      showMessage(context, 'Trip saved so you can track its budget.');
    }
    openScreen(context, BudgetScreen(tripId: trip.id));
  }

  Future<void> addActivity(TripDay day, String slot) async {
    PlannedActivity? activity = await showActivityForm(context, slot, null);
    if (activity == null) return; // the user closed the form
    day.activities.add(activity);
    tripChanged();
  }

  Future<void> editActivity(TripDay day, PlannedActivity oldActivity) async {
    PlannedActivity? newActivity = await showActivityForm(context, oldActivity.slot, oldActivity);
    if (newActivity == null) return;
    int index = day.activities.indexOf(oldActivity);
    day.activities[index] = newActivity;
    tripChanged();
  }

  void removeActivity(TripDay day, PlannedActivity activity) {
    day.activities.remove(activity);
    tripChanged();
    showMessage(context, 'Removed “${activity.name}”.');
  }

  @override
  Widget build(BuildContext context) {
    Destination destination = findDestination(trip.destinationId)!;
    CostEstimate cost = estimateCost(trip, destination);
    double remaining = trip.budget - cost.total;
    List<Recommendation> recommendations = recommendationsFor(trip, destination);
    TripDay day = trip.days[selectedDay];
    bool saved = appState.isSaved(trip.id);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Trip plan'),
        actions: [
          if (saved)
            IconButton(
              tooltip: 'Edit trip details',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => CreateTripScreen(oldTrip: trip)),
                );
              },
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Header
          DestinationImage(destination: destination, height: 140, radius: 16),
          const SizedBox(height: 12),
          Text(trip.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          Text(
            '${destination.name} · ${dateRange(trip.startDate, trip.endDate)} · ${trip.travelers} travelers',
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 12),

          // Budget numbers
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Budget: ${formatMoney(trip.budget)}'),
                  Text('Estimated cost: ${formatMoney(cost.total)}'),
                  Text(
                    'Remaining: ${formatMoney(remaining)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: remaining < 0 ? AppColors.red : AppColors.green,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Stay ${formatMoney(cost.accommodation)} · Food ${formatMoney(cost.food)} · '
                    'Transport ${formatMoney(cost.transport)} · Activities ${formatMoney(cost.activities)}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),

          // Recommendations
          const SectionTitle(title: 'Smart recommendations'),
          for (Recommendation r in recommendations)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: RecommendationCard(recommendation: r),
            ),

          // Day buttons: Day 1, Day 2, ...
          const SectionTitle(title: 'Daily itinerary'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (int i = 0; i < trip.days.length; i++)
                ChoiceChip(
                  label: Text('Day ${i + 1}'),
                  selected: selectedDay == i,
                  onSelected: (selected) {
                    setState(() {
                      selectedDay = i;
                    });
                  },
                ),
            ],
          ),
          const SizedBox(height: 16),

          // The selected day
          Text(
            'Day ${selectedDay + 1} · ${dayDate(day.date)}',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          InfoBox(
            icon: statusIcon(day.status),
            text: '${day.status}. ${explainDay(day)}',
            color: statusColor(day.status),
          ),
          for (String slot in daySlots) buildSlot(day, slot),

          // Notes
          if (trip.notes.isNotEmpty) const SectionTitle(title: 'Your notes'),
          if (trip.notes.isNotEmpty) Text(trip.notes),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              OutlinedButton.icon(
                onPressed: openBudget,
                icon: const Icon(Icons.account_balance_wallet_outlined),
                label: const Text('Budget'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: saveTrip,
                  icon: Icon(saved ? Icons.check_circle : Icons.save_outlined),
                  label: Text(saved ? 'Saved' : 'Save trip'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // One part of the day (Morning, Afternoon or Evening) with its activities.
  Widget buildSlot(TripDay day, String slot) {
    List<PlannedActivity> activities = day.activitiesIn(slot);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Text(slot, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        if (activities.isEmpty) const Text('Nothing planned yet.', style: TextStyle(color: Colors.grey)),
        for (PlannedActivity a in activities)
          Card(
            margin: const EdgeInsets.only(top: 8),
            child: ListTile(
              // Checkbox = activity done / not done
              leading: Checkbox(
                value: a.done,
                onChanged: (value) {
                  a.done = value!;
                  tripChanged();
                },
              ),
              title: Text(
                a.name,
                style: TextStyle(decoration: a.done ? TextDecoration.lineThrough : null),
              ),
              subtitle: Text(
                '${a.outdoor ? 'Outdoor' : 'Indoor'} · '
                '${a.cost == 0 ? 'Free' : '${formatMoney(a.cost * trip.travelers)} for ${trip.travelers}'}\n'
                '${a.reason}',
              ),
              isThreeLine: true,
              // Menu with Edit and Remove
              trailing: PopupMenuButton<String>(
                onSelected: (choice) {
                  if (choice == 'edit') {
                    editActivity(day, a);
                  } else {
                    removeActivity(day, a);
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'edit', child: Text('Edit')),
                  PopupMenuItem(value: 'remove', child: Text('Remove')),
                ],
              ),
            ),
          ),
        TextButton.icon(
          onPressed: () => addActivity(day, slot),
          icon: const Icon(Icons.add),
          label: Text('Add ${slot.toLowerCase()} activity'),
        ),
      ],
    );
  }
}
