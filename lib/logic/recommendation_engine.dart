import 'package:flutter/material.dart';

import '../data/destinations.dart';
import '../models/destination.dart';
import '../models/trip.dart';
import '../models/weather.dart';
import '../utils/formatters.dart';

// This file has the simple rules that plan the trip.
// No AI is used: every decision comes from the "if" rules below.

// ---------------- The rules ----------------
const int indoorRainChance = 50; // rain 50% or more  -> indoor activities
const int alternativeRainChance = 30; // rain 30% or more -> consider alternatives
const double coldTemp = 9; // high of 9°C or less  -> consider alternatives
const double hotTemp = 33; // high of 33°C or more -> consider alternatives
const double foodPerPersonPerDay = 15; // JOD
const double fuelPerKm = 0.09; // JOD

const List<String> transportOptions = ['Private car', 'Rental car', 'JETT bus', 'Taxi'];
const List<String> travelTypes = ['Solo', 'Couple', 'Family', 'Friends'];

// ---------------- Day status names ----------------
const String statusFavorable = 'Favorable Conditions';
const String statusAlternatives = 'Consider Alternatives';
const String statusIndoor = 'Indoor Activities Recommended';
const String statusNoForecast = 'Forecast Unavailable';
const String statusPast = 'Day Completed';

// Rule 1: how good is the weather for one day?
String weatherStatus(DayForecast? forecast) {
  if (forecast == null) {
    return statusNoForecast;
  }
  if (forecast.rainChance >= indoorRainChance) {
    return statusIndoor;
  }
  if (forecast.rainChance >= alternativeRainChance ||
      forecast.maxTemp <= coldTemp ||
      forecast.maxTemp >= hotTemp) {
    return statusAlternatives;
  }
  return statusFavorable;
}

// The color of a status or recommendation title.
Color statusColor(String title) {
  if (title == statusFavorable || title == 'Within Budget') return const Color(0xFF15803D); // green
  if (title == statusAlternatives) return const Color(0xFFB45309); // orange
  if (title == statusIndoor) return const Color(0xFF0369A1); // blue
  if (title == 'Budget Exceeded') return const Color(0xFFB91C1C); // red
  if (title == 'Personalised For You') return const Color(0xFF0F766E); // teal
  return const Color(0xFF475569); // grey
}

// The icon of a status or recommendation title.
IconData statusIcon(String title) {
  if (title == statusFavorable) return Icons.check_circle_outline;
  if (title == statusAlternatives) return Icons.warning_amber_rounded;
  if (title == statusIndoor) return Icons.umbrella_outlined;
  if (title == 'Budget Exceeded' || title == 'Within Budget') return Icons.account_balance_wallet_outlined;
  if (title == 'Personalised For You') return Icons.auto_awesome_outlined;
  if (title == statusPast || title == 'Trip Completed') return Icons.task_alt;
  return Icons.info_outline;
}

// A sentence that explains the status of one day.
String explainDay(TripDay day) {
  int rain = day.rainChance ?? 0;

  if (day.status == statusPast) {
    return 'This day has passed.';
  }
  if (day.status == statusNoForecast) {
    return 'There is no forecast for this date yet (forecasts cover about 7 days). '
        'Activities follow your preferences instead.';
  }
  if (day.status == statusFavorable) {
    return 'Outdoor activities are recommended: mild temperatures '
        '(${formatTemp(day.minTemp!)} – ${formatTemp(day.maxTemp!)}) and a low chance of rain ($rain%).';
  }
  if (day.status == statusIndoor) {
    return 'A $rain% chance of rain is forecast, so indoor activities are recommended today.';
  }
  // statusAlternatives
  if (day.maxTemp! <= coldTemp) {
    return 'A cold high of ${formatTemp(day.maxTemp!)} is forecast. Keep outdoor visits short and dress warm.';
  }
  if (day.maxTemp! >= hotTemp) {
    return 'A hot high of ${formatTemp(day.maxTemp!)} is forecast. Go out early and rest at midday.';
  }
  return 'A $rain% chance of rain is forecast. Keep an indoor option nearby.';
}

// ---------------- Building the itinerary ----------------

// Creates the days of a new trip, with 3 activities per day.
// weather can be null (for example when there is no internet).
List<TripDay> generateDays(
  Destination destination,
  DateTime start,
  DateTime end,
  List<String> preferences,
  WeatherData? weather,
) {
  DateTime today = DateUtils.dateOnly(DateTime.now());
  int numberOfDays = daysBetween(start, end) + 1;
  List<TripDay> days = [];

  for (int i = 0; i < numberOfDays; i++) {
    DateTime date = DateUtils.addDaysToDate(DateUtils.dateOnly(start), i);

    DayForecast? forecast;
    if (weather != null) {
      forecast = weather.forecastFor(date);
    }

    String status;
    if (date.isBefore(today)) {
      status = statusPast;
    } else {
      status = weatherStatus(forecast);
    }

    // One activity for the morning, one for the afternoon, one for the evening.
    List<PlannedActivity> activities = [];
    for (String slot in daySlots) {
      List<ActivityIdea> ideas = ideasFor(destination, slot, preferences, status == statusIndoor);
      ActivityIdea idea = ideas[i % ideas.length]; // a different idea each day
      activities.add(PlannedActivity(
        id: newId(),
        name: idea.name,
        slot: slot,
        outdoor: idea.outdoor,
        cost: idea.cost,
        done: status == statusPast,
        reason: reasonFor(idea, status, preferences),
      ));
    }

    days.add(TripDay(
      date: date,
      status: status,
      activities: activities,
      maxTemp: forecast?.maxTemp,
      minTemp: forecast?.minTemp,
      rainChance: forecast?.rainChance,
      weatherCode: forecast?.code,
    ));
  }
  return days;
}

// The activity ideas for one part of the day.
// Ideas that match the user's preferences come first.
// If indoorOnly is true (rainy day), outdoor ideas are skipped.
List<ActivityIdea> ideasFor(Destination destination, String slot, List<String> preferences, bool indoorOnly) {
  List<ActivityIdea> preferred = [];
  List<ActivityIdea> others = [];

  for (ActivityIdea idea in destination.activities) {
    if (idea.slot != slot) continue;
    if (indoorOnly && idea.outdoor) continue;

    if (preferences.contains(idea.preference)) {
      preferred.add(idea);
    } else {
      others.add(idea);
    }
  }

  List<ActivityIdea> result = preferred + others;
  if (result.isEmpty) {
    // No indoor idea for this part of the day: use a simple backup idea.
    result.add(ActivityIdea('Visit a local café or museum', slot, false, 5, 'Relaxation'));
  }
  return result;
}

// Why the app picked this activity.
String reasonFor(ActivityIdea idea, String status, List<String> preferences) {
  String reason;
  if (status == statusPast) {
    reason = 'Part of your completed trip.';
  } else if (status == statusNoForecast) {
    reason = 'No forecast yet, so this was chosen from your preferences.';
  } else if (status == statusIndoor) {
    reason = 'Indoor activity because rain is likely today.';
  } else if (status == statusAlternatives) {
    reason = idea.outdoor ? 'Outdoor, but keep it short today.' : 'Indoor pick for a less ideal day.';
  } else {
    reason = idea.outdoor ? 'Good outdoor weather today.' : 'An indoor experience to complete the day.';
  }

  if (preferences.contains(idea.preference)) {
    reason = '$reason Matches your “${idea.preference}” preference.';
  }
  return reason;
}

// ---------------- Cost estimate ----------------

class CostEstimate {
  double accommodation;
  double food;
  double transport;
  double activities;

  CostEstimate(this.accommodation, this.food, this.transport, this.activities);

  double get total => accommodation + food + transport + activities;
}

// Estimates how much the whole trip costs (in JOD).
CostEstimate estimateCost(Trip trip, Destination destination) {
  int numberOfDays = trip.days.length;
  int nights = numberOfDays - 1;
  int rooms = (trip.travelers / 2).ceil(); // 2 people per room
  int roundTripKm = destination.distanceFromAmman * 2;

  // Hotel
  double accommodation = destination.hotelPrice * rooms * nights;

  // Food
  double food = foodPerPersonPerDay * trip.travelers * numberOfDays;

  // Transport
  double transport;
  if (trip.transport == 'Private car') {
    transport = roundTripKm * fuelPerKm;
  } else if (trip.transport == 'Rental car') {
    transport = 30.0 * numberOfDays + roundTripKm * fuelPerKm;
  } else if (trip.transport == 'JETT bus') {
    transport = 20.0 * trip.travelers;
  } else {
    transport = roundTripKm * 0.35 + 8.0 * numberOfDays; // taxi
  }
  if (transport < 5.0 * numberOfDays) {
    transport = 5.0 * numberOfDays; // minimum for getting around locally
  }
  transport = transport.roundToDouble();

  // Activities
  double activities = 0;
  for (TripDay day in trip.days) {
    for (PlannedActivity a in day.activities) {
      activities = activities + a.cost * trip.travelers;
    }
  }

  return CostEstimate(accommodation, food, transport, activities);
}

// ---------------- Recommendation cards ----------------

class Recommendation {
  String title; // for example 'Budget Exceeded'
  String text; // the explanation

  Recommendation(this.title, this.text);
}

// "Day 1, Day 3" = the days of the trip that have this status.
String daysWithStatus(Trip trip, String status) {
  List<String> names = [];
  for (int i = 0; i < trip.days.length; i++) {
    if (trip.days[i].status == status) {
      names.add('Day ${i + 1}');
    }
  }
  return names.join(', ');
}

// All the recommendation cards for a trip.
List<Recommendation> recommendationsFor(Trip trip, Destination destination) {
  List<Recommendation> result = [];

  if (trip.isCompleted) {
    result.add(Recommendation('Trip Completed', 'This trip is finished. Its plan and expenses stay saved.'));
  } else {
    String indoorDays = daysWithStatus(trip, statusIndoor);
    if (indoorDays.isNotEmpty) {
      result.add(Recommendation(
        statusIndoor,
        'Rain of $indoorRainChance% or more is forecast on $indoorDays. '
        'Indoor activities were picked for those days.',
      ));
    }

    String mixedDays = daysWithStatus(trip, statusAlternatives);
    if (mixedDays.isNotEmpty) {
      result.add(Recommendation(
        statusAlternatives,
        'The weather on $mixedDays is less ideal (cold, hot or some rain). Keep outdoor visits short.',
      ));
    }

    String goodDays = daysWithStatus(trip, statusFavorable);
    if (goodDays.isNotEmpty) {
      result.add(Recommendation(
        statusFavorable,
        'Outdoor activities are recommended on $goodDays: mild temperatures and a low chance of rain.',
      ));
    }

    String unknownDays = daysWithStatus(trip, statusNoForecast);
    if (unknownDays.isNotEmpty) {
      result.add(Recommendation(
        statusNoForecast,
        'There is no forecast for $unknownDays yet, so we don’t guess the weather. '
        'Open the plan again closer to the trip.',
      ));
    }
  }

  // Budget rule
  CostEstimate cost = estimateCost(trip, destination);
  if (cost.total > trip.budget) {
    result.add(Recommendation(
      'Budget Exceeded',
      'The estimated cost of ${formatMoney(cost.total)} is ${formatMoney(cost.total - trip.budget)} '
      'over your budget. Remove paid activities or choose cheaper transport.',
    ));
  } else {
    int percent = (cost.total / trip.budget * 100).round();
    result.add(Recommendation(
      'Within Budget',
      'The estimated cost of ${formatMoney(cost.total)} uses $percent% of your budget.',
    ));
  }

  // Preferences
  result.add(Recommendation(
    'Personalised For You',
    'Activities that match ${trip.preferences.join(', ')} are picked first. '
    'Costs are for ${trip.travelers} traveler(s), with 2 people per room.',
  ));

  return result;
}

// ---------------- Smart pick (Home screen) ----------------

class SmartPick {
  Destination destination;
  int goodDays; // favorable days in the next 4 days
  double averageHigh;
  int maxRain;

  SmartPick(this.destination, this.goodDays, this.averageHigh, this.maxRain);
}

// Finds the destination with the most favorable days in the next 4 days.
// If two are equal, the one with a high closer to 24°C wins.
SmartPick? findSmartPick(Map<String, WeatherData> weather) {
  SmartPick? best;
  double bestScore = -1000;

  for (Destination d in destinations) {
    WeatherData? w = weather[d.id];
    if (w == null || w.days.isEmpty) continue;

    List<DayForecast> nextDays = w.days.take(4).toList();
    int goodDays = 0;
    double totalHigh = 0;
    int maxRain = 0;
    for (DayForecast day in nextDays) {
      if (weatherStatus(day) == statusFavorable) goodDays++;
      totalHigh = totalHigh + day.maxTemp;
      if (day.rainChance > maxRain) maxRain = day.rainChance;
    }
    double averageHigh = totalHigh / nextDays.length;

    double score = goodDays * 2 - (averageHigh - 24).abs() / 10;
    if (score > bestScore) {
      bestScore = score;
      best = SmartPick(d, goodDays, averageHigh, maxRain);
    }
  }
  return best;
}
