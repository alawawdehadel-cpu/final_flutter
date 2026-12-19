import 'package:finalab_app/data/destinations.dart';
import 'package:finalab_app/logic/recommendation_engine.dart';
import 'package:finalab_app/models/trip.dart';
import 'package:finalab_app/models/weather.dart';
import 'package:finalab_app/state/app_state.dart';
import 'package:finalab_app/utils/formatters.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// A fake forecast for one day.
DayForecast makeDay(DateTime date, {double max = 24, int rain = 0}) {
  return DayForecast(date: date, maxTemp: max, minTemp: 14, rainChance: rain, code: 1);
}

void main() {
  DateTime today = DateUtils.dateOnly(DateTime.now());

  test('weather rules', () {
    expect(weatherStatus(makeDay(today)), statusFavorable);
    expect(weatherStatus(makeDay(today, rain: 60)), statusIndoor);
    expect(weatherStatus(makeDay(today, rain: 35)), statusAlternatives);
    expect(weatherStatus(makeDay(today, max: 38)), statusAlternatives);
    expect(weatherStatus(makeDay(today, max: 7)), statusAlternatives);
    expect(weatherStatus(null), statusNoForecast);
  });

  test('generateDays makes 3 activities per day', () {
    List<TripDay> days = generateDays(
      findDestination('petra')!,
      today,
      today.add(const Duration(days: 2)),
      ['Adventure'],
      null, // no weather
    );
    expect(days.length, 3);
    for (TripDay d in days) {
      expect(d.activities.length, 3);
      expect(d.status, statusNoForecast);
    }
  });

  test('a rainy day only gets indoor activities', () {
    WeatherData weather = WeatherData(
      temperature: 15,
      windSpeed: 10,
      humidity: 60,
      code: 61,
      days: [makeDay(today, rain: 80)],
    );
    List<TripDay> days = generateDays(findDestination('petra')!, today, today, ['Nature'], weather);
    expect(days[0].status, statusIndoor);
    for (PlannedActivity a in days[0].activities) {
      expect(a.outdoor, isFalse);
    }
  });

  test('a tiny budget gives a "Budget Exceeded" card', () {
    Trip trip = Trip(
      id: 't1',
      name: 'Test',
      destinationId: 'aqaba',
      startDate: today,
      endDate: today.add(const Duration(days: 3)),
      travelers: 4,
      budget: 10,
      travelType: 'Friends',
      transport: 'Private car',
      preferences: ['Relaxation'],
      days: generateDays(findDestination('aqaba')!, today, today.add(const Duration(days: 3)), ['Relaxation'], null),
      expenses: [],
    );

    List<String> titles = [];
    for (Recommendation r in recommendationsFor(trip, findDestination('aqaba')!)) {
      titles.add(r.title);
    }
    expect(titles, contains('Budget Exceeded'));
    expect(titles, contains(statusNoForecast));
  });

  test('money and temperature format', () {
    appState.currency = 'JOD';
    expect(formatMoney(1250), 'JOD 1250');
    appState.currency = 'JD';
    expect(formatMoney(12.5), '12.50 JD');
    appState.currency = 'JOD';

    appState.fahrenheit = true;
    expect(formatTemp(20), '68°');
    appState.fahrenheit = false;
    expect(formatTemp(20), '20°');
  });
}
