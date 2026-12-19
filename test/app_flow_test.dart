import 'dart:convert';

import 'package:finalab_app/data/destinations.dart';
import 'package:finalab_app/logic/recommendation_engine.dart';
import 'package:finalab_app/models/trip.dart';
import 'package:finalab_app/screens/main_shell.dart';
import 'package:finalab_app/screens/trip_planner_screen.dart';
import 'package:finalab_app/services/weather_service.dart';
import 'package:finalab_app/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

// A fake Open-Meteo answer (7 sunny days), so the tests don't need the internet.
http.Response fakeWeather(http.Request request) {
  DateTime today = DateUtils.dateOnly(DateTime.now());
  List<String> dates = [];
  for (int i = 0; i < 7; i++) {
    dates.add(today.add(Duration(days: i)).toIso8601String().substring(0, 10));
  }
  return http.Response(
    jsonEncode({
      'current': {'temperature_2m': 22.0, 'relative_humidity_2m': 40, 'wind_speed_10m': 12.0, 'weather_code': 1},
      'daily': {
        'time': dates,
        'weather_code': List.filled(7, 1),
        'temperature_2m_max': List.filled(7, 24.0),
        'temperature_2m_min': List.filled(7, 13.0),
        'precipitation_probability_max': List.filled(7, 5),
      },
    }),
    200,
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    appState.trips = [];
    appState.favorites = [];
    appState.weatherCache = {};

    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(1170, 2532); // a phone screen
    view.devicePixelRatio = 3;
  });

  tearDown(() {
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.resetPhysicalSize();
    view.resetDevicePixelRatio();
  });

  testWidgets('Home, Explore and Destination Details load the weather', (tester) async {
    httpClient = MockClient((request) async => fakeWeather(request));
    await tester.pumpWidget(const MaterialApp(home: MainShell()));
    // The Home compass animation repeats forever, so pumpAndSettle would never finish.
    // Instead we wait 1 second for the weather to load.
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Where to next in Jordan?'), findsOneWidget);

    // Explore tab
    await tester.tap(find.text('Explore').last);
    await tester.pumpAndSettle();
    expect(find.text('Petra'), findsWidgets);

    // Open Petra
    await tester.tap(find.text('Petra').first);
    await tester.pumpAndSettle();
    expect(find.text('Plan a trip to Petra'), findsOneWidget);

    // Back, then the Favorites tab shows its empty message
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Favorites').last);
    await tester.pumpAndSettle();
    expect(find.text('No favorites yet'), findsOneWidget);
  });

  testWidgets('Explore shows an error with Retry when offline', (tester) async {
    httpClient = MockClient((request) async => throw http.ClientException('offline'));
    await tester.pumpWidget(const MaterialApp(home: MainShell()));
    // Home has a repeating animation, so we wait a fixed time instead of pumpAndSettle.
    await tester.pump(const Duration(seconds: 1));

    await tester.tap(find.text('Explore').last);
    await tester.pumpAndSettle();
    expect(find.text('Could not load the weather'), findsOneWidget);
    expect(find.text('Retry'), findsWidgets);
  });

  testWidgets('Save a trip, then add an expense over the budget', (tester) async {
    httpClient = MockClient((request) async => fakeWeather(request));
    DateTime start = DateUtils.dateOnly(DateTime.now());
    DateTime end = start.add(const Duration(days: 1));
    Trip trip = Trip(
      id: 'test-trip',
      name: 'Petra weekend',
      destinationId: 'petra',
      startDate: start,
      endDate: end,
      travelers: 2,
      budget: 50,
      travelType: 'Couple',
      transport: 'Private car',
      preferences: ['Cultural exploration'],
      days: generateDays(findDestination('petra')!, start, end, ['Cultural exploration'], null),
      expenses: [],
    );

    await tester.pumpWidget(MaterialApp(home: TripPlannerScreen(trip: trip)));
    await tester.pumpAndSettle();
    expect(find.text('Smart recommendations'), findsOneWidget);
    // 50 JOD is too little for Petra. Scroll down until the card is visible.
    await tester.scrollUntilVisible(find.text('Budget Exceeded'), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('Budget Exceeded'), findsOneWidget);

    // Save -> dialog -> Track budget
    await tester.tap(find.text('Save trip'));
    await tester.pumpAndSettle();
    expect(find.text('Trip saved'), findsOneWidget);
    expect(appState.isSaved('test-trip'), isTrue);
    await tester.tap(find.text('Track budget'));
    await tester.pumpAndSettle();
    expect(find.text('Budget tracker'), findsOneWidget);

    // Add an expense of 80 JOD (more than the 50 JOD budget)
    await tester.tap(find.text('Add expense'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Expense name *'), 'Petra tickets');
    await tester.enterText(find.widgetWithText(TextFormField, 'Amount *'), '80');
    await tester.tap(find.text('Save expense'));
    await tester.pumpAndSettle();

    expect(appState.findTrip('test-trip')!.totalSpent, 80);
    expect(find.text('Petra tickets'), findsOneWidget);
    expect(find.textContaining('Budget Exceeded'), findsWidgets);
  });
}
