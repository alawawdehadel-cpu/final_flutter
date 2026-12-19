import 'package:flutter/material.dart';

// The three parts of a day in the itinerary.
const List<String> daySlots = ['Morning', 'Afternoon', 'Evening'];

// Categories used by the Explore filters.
const List<String> destinationCategories = [
  'Nature',
  'Adventure',
  'Historical',
  'Beach',
  'City',
  'Relaxation',
];

// Activity preferences the user can pick when creating a trip.
const List<String> travelPreferences = [
  'Adventure',
  'Nature',
  'Relaxation',
  'Cultural exploration',
  'Family activities',
];

// An activity idea for a destination (written by hand, not from an API).
class ActivityIdea {
  final String name;
  final String slot; // 'Morning', 'Afternoon' or 'Evening'
  final bool outdoor;
  final double cost; // estimated price per person in JOD
  final String preference; // one of travelPreferences

  const ActivityIdea(this.name, this.slot, this.outdoor, this.cost, this.preference);
}

// A destination in Jordan.
class Destination {
  final String id;
  final String name;
  final String region;
  final String description;
  final double latitude;
  final double longitude;
  final List<String> categories;
  final int distanceFromAmman; // km
  final double hotelPrice; // one room for one night, JOD
  final Color color; // shown when there is no photo
  final List<ActivityIdea> activities;

  const Destination({
    required this.id,
    required this.name,
    required this.region,
    required this.description,
    required this.latitude,
    required this.longitude,
    required this.categories,
    required this.distanceFromAmman,
    required this.hotelPrice,
    required this.color,
    required this.activities,
  });

  // Put a photo called <id>.jpg in assets/images/ (for example petra.jpg).
  String get imagePath => 'assets/images/$id.jpg';
}
