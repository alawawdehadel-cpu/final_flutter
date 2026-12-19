import 'package:flutter/material.dart';

import '../data/destinations.dart';
import '../logic/recommendation_engine.dart';
import '../logic/validators.dart';
import '../models/destination.dart';
import '../models/trip.dart';
import '../models/weather.dart';
import '../state/app_state.dart';
import '../utils/formatters.dart';
import '../widgets/common.dart';
import '../widgets/form_sheets.dart';
import 'trip_planner_screen.dart';

// The form to create a new trip (or edit a saved one).
class CreateTripScreen extends StatefulWidget {
  final Destination? destination; // pre-selected destination (optional)
  final Trip? oldTrip; // the trip to edit (null = new trip)

  const CreateTripScreen({super.key, this.destination, this.oldTrip});

  @override
  State<CreateTripScreen> createState() => _CreateTripScreenState();
}

class _CreateTripScreenState extends State<CreateTripScreen> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final travelersController = TextEditingController(text: '2');
  final budgetController = TextEditingController();
  final notesController = TextEditingController();
  final startController = TextEditingController(); // shows the start date
  final endController = TextEditingController(); // shows the end date

  String? destinationId;
  DateTime? startDate;
  DateTime? endDate;
  String travelType = 'Couple';
  String transport = 'Private car';
  List<String> preferences = [];
  String? preferencesError;
  bool loading = false;

  @override
  void initState() {
    super.initState();
    Trip? trip = widget.oldTrip;
    if (trip != null) {
      // Editing: fill the form with the saved trip.
      nameController.text = trip.name;
      destinationId = trip.destinationId;
      startDate = trip.startDate;
      endDate = trip.endDate;
      startController.text = dayDate(trip.startDate);
      endController.text = dayDate(trip.endDate);
      travelersController.text = trip.travelers.toString();
      budgetController.text = numberText(trip.budget);
      travelType = trip.travelType;
      transport = trip.transport;
      preferences = List.from(trip.preferences);
      notesController.text = trip.notes;
    } else {
      // New trip
      if (widget.destination != null) {
        destinationId = widget.destination!.id;
      }
      preferences = List.from(appState.defaultPreferences);
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    travelersController.dispose();
    budgetController.dispose();
    notesController.dispose();
    startController.dispose();
    endController.dispose();
    super.dispose();
  }

  Future<void> pickStartDate() async {
    DateTime today = DateUtils.dateOnly(DateTime.now());
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: today,
      firstDate: today, // you can't pick a day in the past
      lastDate: today.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        startDate = picked;
        startController.text = dayDate(picked);
      });
    }
  }

  Future<void> pickEndDate() async {
    DateTime today = DateUtils.dateOnly(DateTime.now());
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: startDate ?? today,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        endDate = picked;
        endController.text = dayDate(picked);
      });
    }
  }

  Future<void> generatePlan() async {
    // 1) Check the form.
    setState(() {
      preferencesError = validatePreferences(preferences);
    });
    bool formOk = formKey.currentState!.validate();
    if (!formOk || preferencesError != null) {
      showMessage(context, 'Please fix the highlighted fields.');
      return;
    }

    setState(() {
      loading = true;
    });

    // 2) Try to get the weather. If it fails, we still make the plan
    //    and the days show "Forecast Unavailable".
    Destination destination = findDestination(destinationId!)!;
    WeatherData? weather;
    try {
      weather = await appState.getWeather(destination);
    } catch (e) {
      weather = null;
    }
    if (!mounted) return;

    // 3) Build the trip.
    Trip trip = Trip(
      id: widget.oldTrip == null ? newId() : widget.oldTrip!.id,
      name: nameController.text.trim(),
      destinationId: destination.id,
      startDate: startDate!,
      endDate: endDate!,
      travelers: int.parse(travelersController.text.trim()),
      budget: double.parse(budgetController.text.trim()),
      travelType: travelType,
      transport: transport,
      preferences: preferences,
      notes: notesController.text.trim(),
      days: generateDays(destination, startDate!, endDate!, preferences, weather),
      expenses: widget.oldTrip == null ? [] : widget.oldTrip!.expenses,
    );

    setState(() {
      loading = false;
    });

    // 4) Open the plan.
    if (widget.oldTrip != null) {
      appState.saveTrip(trip); // an edited trip is saved right away
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => TripPlannerScreen(trip: trip)));
    } else {
      openScreen(context, TripPlannerScreen(trip: trip));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.oldTrip == null ? 'Create trip' : 'Edit trip')),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text('Fields marked * are required.', style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 16),

            // Trip name
            TextFormField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Trip name *',
                hintText: 'e.g. Petra long weekend',
                border: OutlineInputBorder(),
              ),
              validator: validateTripName,
            ),
            const SizedBox(height: 16),

            // Destination
            DropdownButtonFormField<String>(
              initialValue: destinationId,
              decoration: const InputDecoration(labelText: 'Destination *', border: OutlineInputBorder()),
              items: destinations.map((d) => DropdownMenuItem(value: d.id, child: Text(d.name))).toList(),
              onChanged: (value) {
                setState(() {
                  destinationId = value;
                });
              },
              validator: validateDestination,
            ),
            const SizedBox(height: 16),

            // Start date (tap to open the calendar)
            TextFormField(
              controller: startController,
              readOnly: true,
              onTap: pickStartDate,
              decoration: const InputDecoration(
                labelText: 'Start date *',
                suffixIcon: Icon(Icons.calendar_today),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                // An old trip that is being edited may keep its start date.
                if (widget.oldTrip != null && startDate == widget.oldTrip!.startDate) {
                  return null;
                }
                return validateStartDate(startDate);
              },
            ),
            const SizedBox(height: 16),

            // End date
            TextFormField(
              controller: endController,
              readOnly: true,
              onTap: pickEndDate,
              decoration: const InputDecoration(
                labelText: 'End date *',
                suffixIcon: Icon(Icons.calendar_today),
                border: OutlineInputBorder(),
              ),
              validator: (value) => validateEndDate(startDate, endDate),
            ),
            const SizedBox(height: 4),
            const Text(
              'Forecasts cover the next 7 days. Later days are planned from your preferences.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 16),

            // Travelers
            TextFormField(
              controller: travelersController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Travelers *', border: OutlineInputBorder()),
              validator: validateTravelers,
            ),
            const SizedBox(height: 16),

            // Budget
            TextFormField(
              controller: budgetController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Total budget *',
                suffixText: 'JOD',
                border: OutlineInputBorder(),
              ),
              validator: validateBudget,
            ),
            const SizedBox(height: 16),

            // Travel type
            DropdownButtonFormField<String>(
              initialValue: travelType,
              decoration: const InputDecoration(labelText: 'Travel type', border: OutlineInputBorder()),
              items: travelTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
              onChanged: (value) {
                setState(() {
                  travelType = value!;
                });
              },
            ),
            const SizedBox(height: 16),

            // Transport
            DropdownButtonFormField<String>(
              initialValue: transport,
              decoration: const InputDecoration(labelText: 'Transportation', border: OutlineInputBorder()),
              items: transportOptions.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
              onChanged: (value) {
                setState(() {
                  transport = value!;
                });
              },
            ),
            const SizedBox(height: 16),

            // Preferences
            const Text('Activity preferences *', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (String p in travelPreferences)
                  FilterChip(
                    label: Text(p),
                    selected: preferences.contains(p),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          preferences.add(p);
                        } else {
                          preferences.remove(p);
                        }
                      });
                    },
                  ),
              ],
            ),
            if (preferencesError != null)
              Text(preferencesError!, style: const TextStyle(color: Colors.red, fontSize: 12)),
            const SizedBox(height: 16),

            // Notes
            TextFormField(
              controller: notesController,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Notes (optional)', border: OutlineInputBorder()),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: loading ? null : generatePlan,
            child: Text(loading ? 'Generating your plan…' : 'Generate Trip Plan'),
          ),
        ),
      ),
    );
  }
}
