import 'package:flutter/material.dart';

// Expense categories in the budget tracker.
const List<String> expenseCategories = [
  'Transportation',
  'Accommodation',
  'Food',
  'Activities',
  'Shopping',
  'Other',
];

// Picks an icon for an expense category.
IconData expenseIcon(String category) {
  if (category == 'Transportation') return Icons.directions_car_outlined;
  if (category == 'Accommodation') return Icons.bed_outlined;
  if (category == 'Food') return Icons.restaurant_outlined;
  if (category == 'Activities') return Icons.explore_outlined;
  if (category == 'Shopping') return Icons.shopping_bag_outlined;
  return Icons.more_horiz;
}

// One activity inside a day of the trip.
class PlannedActivity {
  String id;
  String name;
  String slot; // 'Morning', 'Afternoon' or 'Evening'
  bool outdoor;
  double cost; // per person, JOD
  bool done;
  String reason; // why the app picked this activity

  PlannedActivity({
    required this.id,
    required this.name,
    required this.slot,
    required this.outdoor,
    required this.cost,
    this.done = false,
    this.reason = '',
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slot': slot,
      'outdoor': outdoor,
      'cost': cost,
      'done': done,
      'reason': reason,
    };
  }

  factory PlannedActivity.fromJson(Map<String, dynamic> json) {
    return PlannedActivity(
      id: json['id'],
      name: json['name'],
      slot: json['slot'],
      outdoor: json['outdoor'],
      cost: (json['cost'] as num).toDouble(),
      done: json['done'],
      reason: json['reason'],
    );
  }
}

// One day of a trip, with the weather that was used to plan it.
class TripDay {
  DateTime date;
  String status; // see the status names in recommendation_engine.dart
  List<PlannedActivity> activities;
  double? maxTemp; // null = no forecast for this day
  double? minTemp;
  int? rainChance;
  int? weatherCode;

  TripDay({
    required this.date,
    required this.status,
    required this.activities,
    this.maxTemp,
    this.minTemp,
    this.rainChance,
    this.weatherCode,
  });

  // The activities of one part of the day (for example 'Morning').
  List<PlannedActivity> activitiesIn(String slot) {
    List<PlannedActivity> result = [];
    for (PlannedActivity a in activities) {
      if (a.slot == slot) {
        result.add(a);
      }
    }
    return result;
  }

  Map<String, dynamic> toJson() {
    List<Map<String, dynamic>> activityList = [];
    for (PlannedActivity a in activities) {
      activityList.add(a.toJson());
    }
    return {
      'date': date.toIso8601String(),
      'status': status,
      'activities': activityList,
      'maxTemp': maxTemp,
      'minTemp': minTemp,
      'rainChance': rainChance,
      'weatherCode': weatherCode,
    };
  }

  factory TripDay.fromJson(Map<String, dynamic> json) {
    List<PlannedActivity> activityList = [];
    for (var a in json['activities']) {
      activityList.add(PlannedActivity.fromJson(a));
    }
    return TripDay(
      date: DateTime.parse(json['date']),
      status: json['status'],
      activities: activityList,
      maxTemp: json['maxTemp'] == null ? null : (json['maxTemp'] as num).toDouble(),
      minTemp: json['minTemp'] == null ? null : (json['minTemp'] as num).toDouble(),
      rainChance: json['rainChance'],
      weatherCode: json['weatherCode'],
    );
  }
}

// Money spent during a trip.
class Expense {
  String id;
  String name;
  double amount;
  String category; // one of expenseCategories
  DateTime date;
  String notes;

  Expense({
    required this.id,
    required this.name,
    required this.amount,
    required this.category,
    required this.date,
    this.notes = '',
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'amount': amount,
      'category': category,
      'date': date.toIso8601String(),
      'notes': notes,
    };
  }

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'],
      name: json['name'],
      amount: (json['amount'] as num).toDouble(),
      category: json['category'],
      date: DateTime.parse(json['date']),
      notes: json['notes'],
    );
  }
}

// A trip saved on the phone.
class Trip {
  String id;
  String name;
  String destinationId;
  DateTime startDate;
  DateTime endDate;
  int travelers;
  double budget; // JOD
  String travelType;
  String transport;
  List<String> preferences;
  String notes;
  List<TripDay> days;
  List<Expense> expenses;

  Trip({
    required this.id,
    required this.name,
    required this.destinationId,
    required this.startDate,
    required this.endDate,
    required this.travelers,
    required this.budget,
    required this.travelType,
    required this.transport,
    required this.preferences,
    required this.days,
    required this.expenses,
    this.notes = '',
  });

  // Total money spent so far.
  double get totalSpent {
    double total = 0;
    for (Expense e in expenses) {
      total = total + e.amount;
    }
    return total;
  }

  double get remaining => budget - totalSpent;

  bool get isOverBudget => totalSpent > budget;

  // A trip is completed when its end date is before today.
  bool get isCompleted {
    DateTime today = DateUtils.dateOnly(DateTime.now());
    return endDate.isBefore(today);
  }

  int get totalActivities {
    int count = 0;
    for (TripDay day in days) {
      count = count + day.activities.length;
    }
    return count;
  }

  int get doneActivities {
    int count = 0;
    for (TripDay day in days) {
      for (PlannedActivity a in day.activities) {
        if (a.done) {
          count++;
        }
      }
    }
    return count;
  }

  Map<String, dynamic> toJson() {
    List<Map<String, dynamic>> dayList = [];
    for (TripDay d in days) {
      dayList.add(d.toJson());
    }
    List<Map<String, dynamic>> expenseList = [];
    for (Expense e in expenses) {
      expenseList.add(e.toJson());
    }
    return {
      'id': id,
      'name': name,
      'destinationId': destinationId,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'travelers': travelers,
      'budget': budget,
      'travelType': travelType,
      'transport': transport,
      'preferences': preferences,
      'notes': notes,
      'days': dayList,
      'expenses': expenseList,
    };
  }

  factory Trip.fromJson(Map<String, dynamic> json) {
    List<TripDay> dayList = [];
    for (var d in json['days']) {
      dayList.add(TripDay.fromJson(d));
    }
    List<Expense> expenseList = [];
    for (var e in json['expenses']) {
      expenseList.add(Expense.fromJson(e));
    }
    return Trip(
      id: json['id'],
      name: json['name'],
      destinationId: json['destinationId'],
      startDate: DateTime.parse(json['startDate']),
      endDate: DateTime.parse(json['endDate']),
      travelers: json['travelers'],
      budget: (json['budget'] as num).toDouble(),
      travelType: json['travelType'],
      transport: json['transport'],
      preferences: List<String>.from(json['preferences']),
      notes: json['notes'],
      days: dayList,
      expenses: expenseList,
    );
  }
}
