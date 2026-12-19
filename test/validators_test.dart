import 'package:finalab_app/logic/validators.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('trip name', () {
    expect(validateTripName(''), isNotNull);
    expect(validateTripName('ab'), isNotNull);
    expect(validateTripName('Petra weekend'), isNull);
  });

  test('dates', () {
    DateTime today = DateUtils.dateOnly(DateTime.now());
    expect(validateStartDate(null), isNotNull);
    expect(validateStartDate(today.subtract(const Duration(days: 3))), isNotNull); // in the past
    expect(validateStartDate(today), isNull);
    expect(validateEndDate(today, today.subtract(const Duration(days: 1))), isNotNull); // before start
    expect(validateEndDate(today, today.add(const Duration(days: 2))), isNull);
  });

  test('travelers must be 1 to 20', () {
    expect(validateTravelers('0'), isNotNull);
    expect(validateTravelers('2.5'), isNotNull);
    expect(validateTravelers('21'), isNotNull);
    expect(validateTravelers('4'), isNull);
  });

  test('budget must be a positive number', () {
    expect(validateBudget(''), isNotNull);
    expect(validateBudget('abc'), isNotNull);
    expect(validateBudget('-5'), isNotNull);
    expect(validateBudget('300'), isNull);
  });

  test('preferences need at least one', () {
    expect(validatePreferences([]), isNotNull);
    expect(validatePreferences(['Nature']), isNull);
  });
}
