import 'package:finalab_app/screens/create_trip_screen.dart';
import 'package:finalab_app/screens/settings_screen.dart';
import 'package:finalab_app/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({}); // a fake, empty phone storage

    // A tall test screen so the whole form fits.
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(1080, 3600);
    view.devicePixelRatio = 1.5;
  });

  tearDown(() {
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.resetPhysicalSize();
    view.resetDevicePixelRatio();
  });

  testWidgets('Create Trip shows errors for an empty form', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CreateTripScreen()));

    await tester.tap(find.text('Generate Trip Plan'));
    await tester.pump();

    expect(find.text('Enter a trip name.'), findsOneWidget);
    expect(find.text('Choose a destination.'), findsOneWidget);
    expect(find.text('Choose a start date.'), findsOneWidget);
    expect(find.text('Choose an end date.'), findsOneWidget);
    expect(find.text('Enter a total budget.'), findsOneWidget);
  });

  testWidgets('Settings switches the temperature unit', (tester) async {
    appState.fahrenheit = false;
    await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));

    await tester.tap(find.text('Use Fahrenheit (°F)'));
    await tester.pump();

    expect(appState.fahrenheit, isTrue);
    appState.fahrenheit = false;
  });
}
