import 'package:flutter/material.dart';

import '../state/app_state.dart';

const List<String> monthNames = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const List<String> weekdayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

// "Dec 19"
String shortDate(DateTime d) {
  return '${monthNames[d.month - 1]} ${d.day}';
}

// "Sat, Dec 19"
String dayDate(DateTime d) {
  return '${weekdayNames[d.weekday - 1]}, ${shortDate(d)}';
}

// "Sat"
String weekdayName(DateTime d) {
  return weekdayNames[d.weekday - 1];
}

// "Dec 19 – Dec 21, 2026"
String dateRange(DateTime start, DateTime end) {
  if (DateUtils.isSameDay(start, end)) {
    return '${shortDate(start)}, ${start.year}';
  }
  return '${shortDate(start)} – ${shortDate(end)}, ${end.year}';
}

// Number of days from one date to another.
int daysBetween(DateTime from, DateTime to) {
  Duration difference = DateUtils.dateOnly(to).difference(DateUtils.dateOnly(from));
  // We round the hours, because some days have 23 or 25 hours (clock changes).
  return (difference.inHours / 24).round();
}

// Makes a new unique id for trips, activities and expenses.
int _idCounter = 0;
String newId() {
  _idCounter++;
  return '${DateTime.now().millisecondsSinceEpoch}_$_idCounter';
}

// Shows a temperature in °C or °F (from the settings). 20.4 -> "20°"
String formatTemp(double celsius) {
  double value = celsius;
  if (appState.fahrenheit) {
    value = celsius * 9 / 5 + 32;
  }
  return '${value.round()}°';
}

// Shows money in the currency style from the settings. 25 -> "JOD 25"
String formatMoney(double amount) {
  String number;
  if (amount == amount.roundToDouble()) {
    number = amount.round().toString(); // 25.0 -> "25"
  } else {
    number = amount.toStringAsFixed(2); // 12.5 -> "12.50"
  }

  if (appState.currency == 'JD') {
    return '$number JD';
  }
  if (appState.currency == 'د.أ') {
    return '$number د.أ';
  }
  return 'JOD $number';
}
