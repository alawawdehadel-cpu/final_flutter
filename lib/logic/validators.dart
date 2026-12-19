import 'package:flutter/material.dart';

// Form checks. Each function returns an error message,
// or null when the value is OK (this is what Flutter forms expect).

String? validateTripName(String? value) {
  String text = (value ?? '').trim();
  if (text.isEmpty) return 'Enter a trip name.';
  if (text.length < 3) return 'Use at least 3 characters.';
  if (text.length > 40) return 'Keep it under 40 characters.';
  return null;
}

String? validateDestination(String? id) {
  if (id == null) return 'Choose a destination.';
  return null;
}

String? validateStartDate(DateTime? start) {
  if (start == null) return 'Choose a start date.';
  DateTime today = DateUtils.dateOnly(DateTime.now());
  if (start.isBefore(today)) return 'Start date can’t be in the past.';
  return null;
}

String? validateEndDate(DateTime? start, DateTime? end) {
  if (end == null) return 'Choose an end date.';
  if (start == null) return null; // the start field shows its own error
  if (end.isBefore(start)) return 'End date must be on or after the start date.';
  if (end.difference(start).inDays > 13) return 'Trips can be up to 14 days long.';
  return null;
}

String? validateTravelers(String? value) {
  String text = (value ?? '').trim();
  if (text.isEmpty) return 'Enter the number of travelers.';
  int? number = int.tryParse(text);
  if (number == null || number < 1 || number > 20) return 'Enter a whole number from 1 to 20.';
  return null;
}

String? validateBudget(String? value) {
  String text = (value ?? '').trim();
  if (text.isEmpty) return 'Enter a total budget.';
  double? number = double.tryParse(text);
  if (number == null || number <= 0) return 'Budget must be a number greater than 0.';
  if (number > 100000) return 'Budget can’t be more than 100,000 JOD.';
  return null;
}

String? validatePreferences(List<String> selected) {
  if (selected.isEmpty) return 'Pick at least one activity preference.';
  return null;
}

String? validateName(String? value) {
  String text = (value ?? '').trim();
  if (text.isEmpty) return 'Enter a name.';
  if (text.length > 60) return 'Keep it under 60 characters.';
  return null;
}

String? validateAmount(String? value) {
  String text = (value ?? '').trim();
  if (text.isEmpty) return 'Enter an amount.';
  double? number = double.tryParse(text);
  if (number == null || number <= 0) return 'Amount must be greater than 0.';
  if (number > 100000) return 'Amount can’t be more than 100,000 JOD.';
  return null;
}

String? validateCost(String? value) {
  String text = (value ?? '').trim();
  if (text.isEmpty) return 'Enter a cost (0 if free).';
  double? number = double.tryParse(text);
  if (number == null || number < 0) return 'Cost must be 0 or more.';
  if (number > 1000) return 'That looks too high (max 1,000 JOD).';
  return null;
}
