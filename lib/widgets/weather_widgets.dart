import 'package:flutter/material.dart';

import '../logic/recommendation_engine.dart';
import '../models/weather.dart';
import '../utils/formatters.dart';

// The big "weather now" card on the Destination Details screen.
class CurrentWeatherCard extends StatelessWidget {
  final WeatherData weather;

  const CurrentWeatherCard({super.key, required this.weather});

  @override
  Widget build(BuildContext context) {
    DayForecast? today = weather.today;
    String status = weatherStatus(today);

    String highLow = '—';
    String rain = '—';
    if (today != null) {
      highLow = '${formatTemp(today.maxTemp)} / ${formatTemp(today.minTemp)}';
      rain = '${today.rainChance}%';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Now', style: TextStyle(color: Colors.grey)),
                      Text(
                        formatTemp(weather.temperature),
                        style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
                      ),
                      Text(weatherLabel(weather.code)),
                    ],
                  ),
                ),
                Icon(weatherIcon(weather.code), size: 56, color: Colors.orange),
              ],
            ),
            const Divider(height: 24),
            Text('High / Low: $highLow'),
            Text('Rain chance: $rain'),
            Text('Wind: ${weather.windSpeed.round()} km/h'),
            Text('Humidity: ${weather.humidity}%'),
            const SizedBox(height: 12),
            Text(
              'Weather today: $status',
              style: TextStyle(color: statusColor(status), fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

// A row of small cards, one per day of the forecast.
// Good days (favorable weather) have a colored border.
class ForecastList extends StatelessWidget {
  final List<DayForecast> days;

  const ForecastList({super.key, required this.days});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 150,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: days.length,
        itemBuilder: (context, index) {
          DayForecast day = days[index];
          bool isGoodDay = weatherStatus(day) == statusFavorable;

          return Container(
            width: 75,
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isGoodDay ? Colors.green : Colors.grey.shade300, width: 2),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(index == 0 ? 'Today' : weekdayName(day.date), style: const TextStyle(fontWeight: FontWeight.bold)),
                Icon(weatherIcon(day.code), color: Colors.orange),
                Text(formatTemp(day.maxTemp), style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(formatTemp(day.minTemp), style: const TextStyle(color: Colors.grey)),
                Text('${day.rainChance}%', style: const TextStyle(color: Colors.blue, fontSize: 12)),
              ],
            ),
          );
        },
      ),
    );
  }
}

// A small weather card used in the "Weather today" row on Home.
class SmallWeatherCard extends StatelessWidget {
  final String name;
  final WeatherData weather;
  final VoidCallback onTap;

  const SmallWeatherCard({super.key, required this.name, required this.weather, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 110,
      child: Card(
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 6),
                Icon(weatherIcon(weather.code), color: Colors.orange),
                const SizedBox(height: 6),
                Text(
                  formatTemp(weather.temperature),
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
