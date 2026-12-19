import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/destinations.dart';
import '../models/destination.dart';
import '../models/trip.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';

// All the app data in one place: trips, favorites, settings and weather.
//
// How screens use it:
//   - read data:    appState.trips
//   - change data:  appState.saveTrip(trip)   (this also saves to the phone)
//   - update the UI when data changes:
//       ListenableBuilder(listenable: appState, builder: (context, child) { ... })
class AppState extends ChangeNotifier {
  List<Trip> trips = [];
  List<String> favorites = []; // destination ids

  // Settings
  bool darkMode = false;
  bool fahrenheit = false;
  String currency = 'JOD'; // 'JOD', 'JD' or 'د.أ'
  List<String> defaultPreferences = ['Nature', 'Cultural exploration'];

  // Weather we already downloaded, so we don't call the API again and again.
  Map<String, WeatherData> weatherCache = {};

  // ---------------- Saving and loading ----------------

  // Loads everything saved on the phone. Called once in main().
  Future<void> load() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    favorites = prefs.getStringList('favorites') ?? [];
    darkMode = prefs.getBool('darkMode') ?? false;
    fahrenheit = prefs.getBool('fahrenheit') ?? false;
    currency = prefs.getString('currency') ?? 'JOD';
    defaultPreferences = prefs.getStringList('defaultPreferences') ?? ['Nature', 'Cultural exploration'];

    String? tripsText = prefs.getString('trips');
    if (tripsText != null) {
      try {
        List list = jsonDecode(tripsText);
        trips = [];
        for (var item in list) {
          trips.add(Trip.fromJson(item));
        }
      } catch (e) {
        trips = []; // the saved data is broken: start with no trips
      }
    }
    notifyListeners();
  }

  // Saves everything on the phone and tells the screens to update.
  Future<void> save() async {
    notifyListeners();

    List<Map<String, dynamic>> tripList = [];
    for (Trip t in trips) {
      tripList.add(t.toJson());
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('trips', jsonEncode(tripList));
    await prefs.setStringList('favorites', favorites);
    await prefs.setBool('darkMode', darkMode);
    await prefs.setBool('fahrenheit', fahrenheit);
    await prefs.setString('currency', currency);
    await prefs.setStringList('defaultPreferences', defaultPreferences);
  }

  // Deletes all trips and favorites (settings are kept).
  Future<void> clearData() async {
    trips = [];
    favorites = [];
    await save();
  }

  // ---------------- Favorites ----------------

  bool isFavorite(String destinationId) {
    return favorites.contains(destinationId);
  }

  void toggleFavorite(String destinationId) {
    if (favorites.contains(destinationId)) {
      favorites.remove(destinationId);
    } else {
      favorites.add(destinationId);
    }
    save();
  }

  // ---------------- Trips ----------------

  // Trips that are not finished yet, the closest first.
  List<Trip> get upcomingTrips {
    List<Trip> result = [];
    for (Trip t in trips) {
      if (!t.isCompleted) {
        result.add(t);
      }
    }
    result.sort((a, b) => a.startDate.compareTo(b.startDate));
    return result;
  }

  // Finished trips, the newest first.
  List<Trip> get completedTrips {
    List<Trip> result = [];
    for (Trip t in trips) {
      if (t.isCompleted) {
        result.add(t);
      }
    }
    result.sort((a, b) => b.startDate.compareTo(a.startDate));
    return result;
  }

  Trip? findTrip(String id) {
    for (Trip t in trips) {
      if (t.id == id) {
        return t;
      }
    }
    return null;
  }

  bool isSaved(String tripId) {
    return findTrip(tripId) != null;
  }

  // Adds a new trip, or replaces the old copy if the trip is already saved.
  void saveTrip(Trip trip) {
    for (int i = 0; i < trips.length; i++) {
      if (trips[i].id == trip.id) {
        trips[i] = trip;
        save();
        return;
      }
    }
    trips.add(trip);
    save();
  }

  void deleteTrip(String tripId) {
    trips.removeWhere((t) => t.id == tripId);
    save();
  }

  // ---------------- Weather ----------------

  // Gets the weather for one destination.
  // If we already have it, we use the saved copy (unless refresh is true).
  Future<WeatherData> getWeather(Destination destination, {bool refresh = false}) async {
    if (!refresh && weatherCache.containsKey(destination.id)) {
      return weatherCache[destination.id]!;
    }
    WeatherData data = await fetchWeather(destination.latitude, destination.longitude);
    weatherCache[destination.id] = data;
    return data;
  }

  // Gets the weather for all destinations.
  // If none of them can be loaded, it throws the error.
  Future<Map<String, WeatherData>> getAllWeather({bool refresh = false}) async {
    Map<String, WeatherData> result = {};
    for (Destination d in destinations) {
      try {
        result[d.id] = await getWeather(d, refresh: refresh);
      } catch (e) {
        // The first one failed: we are probably offline, so stop here.
        if (result.isEmpty) {
          rethrow;
        }
      }
    }
    return result;
  }
}

// The one AppState object that the whole app shares.
final AppState appState = AppState();
