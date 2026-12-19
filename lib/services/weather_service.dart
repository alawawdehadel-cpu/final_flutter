import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/weather.dart';

// The error we show when the weather can't be loaded.
class WeatherException implements Exception {
  final String message;

  WeatherException(this.message);

  @override
  String toString() => message;
}

// The object that sends the internet requests.
// The tests replace it with a fake one, so they don't need the internet.
http.Client httpClient = http.Client();

// Gets the weather from the free Open-Meteo API (no API key needed).
// Docs: https://open-meteo.com/en/docs
Future<WeatherData> fetchWeather(double latitude, double longitude) async {
  Uri url = Uri.parse(
    'https://api.open-meteo.com/v1/forecast'
    '?latitude=$latitude'
    '&longitude=$longitude'
    '&current=temperature_2m,relative_humidity_2m,wind_speed_10m,weather_code'
    '&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max'
    '&timezone=Asia%2FAmman'
    '&forecast_days=7',
  );

  // 1) Send the request.
  http.Response response;
  try {
    response = await httpClient.get(url).timeout(const Duration(seconds: 10));
  } catch (e) {
    throw WeatherException('No internet connection.');
  }

  // 2) Check the answer.
  if (response.statusCode != 200) {
    throw WeatherException('Weather service error (code ${response.statusCode}).');
  }

  // 3) Turn the JSON text into a WeatherData object.
  try {
    Map<String, dynamic> json = jsonDecode(response.body);
    return WeatherData.fromJson(json);
  } catch (e) {
    throw WeatherException('Could not read the weather data.');
  }
}
