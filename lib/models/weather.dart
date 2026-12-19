import 'package:flutter/material.dart';

// The weather for one day.
class DayForecast {
  final DateTime date;
  final double maxTemp;
  final double minTemp;
  final int rainChance; // 0 to 100 (%)
  final int code; // weather code from the API

  DayForecast({
    required this.date,
    required this.maxTemp,
    required this.minTemp,
    required this.rainChance,
    required this.code,
  });
}

// The weather now + the forecast for the next days.
class WeatherData {
  final double temperature;
  final double windSpeed; // km/h
  final int humidity; // %
  final int code;
  final List<DayForecast> days;

  WeatherData({
    required this.temperature,
    required this.windSpeed,
    required this.humidity,
    required this.code,
    required this.days,
  });

  // Reads the JSON that the Open-Meteo API sends back.
  factory WeatherData.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> current = json['current'];
    Map<String, dynamic> daily = json['daily'];

    List times = daily['time'];
    List maxTemps = daily['temperature_2m_max'];
    List minTemps = daily['temperature_2m_min'];
    List rain = daily['precipitation_probability_max'];
    List codes = daily['weather_code'];

    List<DayForecast> days = [];
    for (int i = 0; i < times.length; i++) {
      // Skip a day if the API has no temperature for it.
      if (maxTemps[i] == null || minTemps[i] == null) {
        continue;
      }
      days.add(DayForecast(
        date: DateTime.parse(times[i]),
        maxTemp: (maxTemps[i] as num).toDouble(),
        minTemp: (minTemps[i] as num).toDouble(),
        rainChance: rain[i] == null ? 0 : (rain[i] as num).toInt(),
        code: codes[i] == null ? 0 : (codes[i] as num).toInt(),
      ));
    }

    return WeatherData(
      temperature: (current['temperature_2m'] as num).toDouble(),
      windSpeed: (current['wind_speed_10m'] as num).toDouble(),
      humidity: (current['relative_humidity_2m'] as num).toInt(),
      code: (current['weather_code'] as num).toInt(),
      days: days,
    );
  }

  // The forecast for one date, or null if the API did not send that day.
  DayForecast? forecastFor(DateTime date) {
    for (DayForecast day in days) {
      if (DateUtils.isSameDay(day.date, date)) {
        return day;
      }
    }
    return null;
  }

  // Today's forecast (the first day in the list).
  DayForecast? get today {
    if (days.isEmpty) {
      return null;
    }
    return days[0];
  }
}

// Turns a weather code into words, for example 0 -> "Clear sky".
String weatherLabel(int code) {
  if (code == 0) return 'Clear sky';
  if (code <= 2) return 'Partly cloudy';
  if (code == 3) return 'Cloudy';
  if (code == 45 || code == 48) return 'Fog';
  if (code >= 51 && code <= 67) return 'Rain';
  if (code >= 71 && code <= 77) return 'Snow';
  if (code >= 80 && code <= 82) return 'Rain showers';
  if (code >= 95) return 'Thunderstorm';
  return 'Unknown';
}

// Picks an icon for a weather code.
IconData weatherIcon(int code) {
  if (code == 0) return Icons.wb_sunny_outlined;
  if (code <= 2) return Icons.wb_cloudy_outlined;
  if (code == 3 || code == 45 || code == 48) return Icons.cloud_outlined;
  if (code >= 71 && code <= 77) return Icons.ac_unit;
  if (code >= 95) return Icons.thunderstorm_outlined;
  return Icons.water_drop_outlined;
}
