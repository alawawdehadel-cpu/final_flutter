import 'package:flutter/material.dart';

import '../models/destination.dart';

// The list of destinations in the app.
// Descriptions, activities and prices are written by hand.
// Only the weather comes from the internet (Open-Meteo API).
const List<Destination> destinations = [
  Destination(
    id: 'petra',
    name: 'Petra',
    region: "Ma'an Governorate",
    description:
        'The rose-red Nabataean city carved into sandstone cliffs, entered through the narrow Siq gorge. '
        'A UNESCO World Heritage Site and one of the New Seven Wonders of the World.',
    latitude: 30.3285,
    longitude: 35.4444,
    categories: ['Historical', 'Adventure'],
    distanceFromAmman: 235,
    hotelPrice: 55,
    color: Color(0xFFB5654A),
    activities: [
      ActivityIdea('Walk the Siq to the Treasury', 'Morning', true, 1, 'Cultural exploration'),
      ActivityIdea('Monastery (Ad Deir) hike', 'Morning', true, 0, 'Adventure'),
      ActivityIdea('Royal Tombs & Colonnaded Street', 'Afternoon', true, 0, 'Cultural exploration'),
      ActivityIdea('Petra Museum', 'Afternoon', false, 0, 'Family activities'),
      ActivityIdea('Little Petra (Siq al-Barid)', 'Afternoon', true, 0, 'Nature'),
      ActivityIdea('Petra by Night', 'Evening', true, 12, 'Cultural exploration'),
      ActivityIdea('Cooking class in Wadi Musa', 'Evening', false, 35, 'Family activities'),
    ],
  ),
  Destination(
    id: 'wadirum',
    name: 'Wadi Rum',
    region: 'Aqaba Governorate',
    description:
        'A protected desert of red sand and towering sandstone mountains. Explore by 4x4, climb '
        'natural rock bridges and sleep under some of the clearest night skies in the region.',
    latitude: 29.5765,
    longitude: 35.4195,
    categories: ['Adventure', 'Nature'],
    distanceFromAmman: 320,
    hotelPrice: 60,
    color: Color(0xFFC0622D),
    activities: [
      ActivityIdea('4x4 desert jeep tour', 'Morning', true, 25, 'Adventure'),
      ActivityIdea('Burdah rock bridge climb', 'Morning', true, 15, 'Adventure'),
      ActivityIdea("Lawrence's Spring & Khazali Canyon", 'Afternoon', true, 0, 'Nature'),
      ActivityIdea('Sunset camel ride', 'Afternoon', true, 15, 'Family activities'),
      ActivityIdea('Rum visitor centre exhibit', 'Afternoon', false, 0, 'Cultural exploration'),
      ActivityIdea('Stargazing session', 'Evening', true, 5, 'Nature'),
      ActivityIdea('Zarb Bedouin dinner at camp', 'Evening', false, 10, 'Cultural exploration'),
    ],
  ),
  Destination(
    id: 'aqaba',
    name: 'Aqaba',
    region: 'Aqaba Governorate',
    description:
        "Jordan's only coastal city, on the Red Sea. Known for coral reefs, warm winter sunshine and "
        'easy snorkelling straight from the beach.',
    latitude: 29.5321,
    longitude: 35.0063,
    categories: ['Beach', 'Relaxation'],
    distanceFromAmman: 330,
    hotelPrice: 70,
    color: Color(0xFF0284C7),
    activities: [
      ActivityIdea('Snorkelling at Japanese Garden reef', 'Morning', true, 10, 'Adventure'),
      ActivityIdea('Glass-bottom boat tour', 'Morning', true, 15, 'Family activities'),
      ActivityIdea('South Beach swim & relax', 'Afternoon', true, 5, 'Relaxation'),
      ActivityIdea('Aqaba Fort & Museum', 'Afternoon', false, 1, 'Cultural exploration'),
      ActivityIdea('Marine Science Station aquarium', 'Afternoon', false, 3, 'Family activities'),
      ActivityIdea('Seafood dinner on the corniche', 'Evening', false, 15, 'Relaxation'),
    ],
  ),
  Destination(
    id: 'deadsea',
    name: 'Dead Sea',
    region: 'Balqa Governorate',
    description:
        'The lowest point on Earth, about 430 m below sea level. Float in mineral-rich water, '
        'try a mud treatment and watch the sun set over the hills.',
    latitude: 31.7191,
    longitude: 35.5794,
    categories: ['Relaxation', 'Nature'],
    distanceFromAmman: 55,
    hotelPrice: 90,
    color: Color(0xFF3F9C94),
    activities: [
      ActivityIdea('Float at a public beach', 'Morning', true, 20, 'Relaxation'),
      ActivityIdea('Mud treatment by the shore', 'Morning', true, 5, 'Relaxation'),
      ActivityIdea('Dead Sea Panorama Museum', 'Afternoon', false, 3, 'Cultural exploration'),
      ActivityIdea('Spa afternoon', 'Afternoon', false, 35, 'Relaxation'),
      ActivityIdea('Mujib Biosphere viewpoint', 'Afternoon', true, 0, 'Nature'),
      ActivityIdea('Sunset at the Panorama', 'Evening', true, 3, 'Nature'),
      ActivityIdea('Resort dinner buffet', 'Evening', false, 22, 'Family activities'),
    ],
  ),
  Destination(
    id: 'amman',
    name: 'Amman',
    region: 'Amman Governorate',
    description:
        "Jordan's hilltop capital mixes Roman ruins with lively cafés. Climb the Citadel for views over "
        'the city, then walk Rainbow Street and the downtown souks.',
    latitude: 31.9539,
    longitude: 35.9106,
    categories: ['City', 'Historical'],
    distanceFromAmman: 0,
    hotelPrice: 45,
    color: Color(0xFF9C6B4E),
    activities: [
      ActivityIdea('Amman Citadel & Temple of Hercules', 'Morning', true, 3, 'Cultural exploration'),
      ActivityIdea('Roman Theatre & Hashemite Plaza', 'Morning', true, 2, 'Cultural exploration'),
      ActivityIdea('The Jordan Museum', 'Afternoon', false, 5, 'Cultural exploration'),
      ActivityIdea('Rainbow Street walk', 'Afternoon', true, 0, 'Relaxation'),
      ActivityIdea("Children's Museum Jordan", 'Afternoon', false, 4, 'Family activities'),
      ActivityIdea('Downtown souk & falafel dinner', 'Evening', false, 5, 'Cultural exploration'),
      ActivityIdea('Sunset at a Jabal Amman rooftop', 'Evening', true, 8, 'Relaxation'),
    ],
  ),
  Destination(
    id: 'ajloun',
    name: 'Ajloun',
    region: 'Ajloun Governorate',
    description:
        'Green, forested hills in the north, with a 12th-century castle on top. Great for easy '
        'forest trails, village crafts and home-cooked food.',
    latitude: 32.3326,
    longitude: 35.7517,
    categories: ['Nature', 'Historical'],
    distanceFromAmman: 75,
    hotelPrice: 40,
    color: Color(0xFF4F8D62),
    activities: [
      ActivityIdea('Ajloun Forest Reserve trail', 'Morning', true, 7, 'Nature'),
      ActivityIdea('Ajloun Castle', 'Morning', false, 2, 'Cultural exploration'),
      ActivityIdea('Soap House workshop in Orjan', 'Afternoon', false, 0, 'Cultural exploration'),
      ActivityIdea('Biscuit House baking workshop', 'Afternoon', false, 5, 'Family activities'),
      ActivityIdea('Ajloun cable car ride', 'Afternoon', true, 6, 'Family activities'),
      ActivityIdea('Village dinner in Orjan', 'Evening', false, 10, 'Cultural exploration'),
    ],
  ),
  Destination(
    id: 'jerash',
    name: 'Jerash',
    region: 'Jerash Governorate',
    description:
        "One of the best-preserved Roman cities anywhere, with colonnaded streets, Hadrian's "
        'Arch, the Oval Plaza and two large theatres.',
    latitude: 32.2808,
    longitude: 35.8993,
    categories: ['Historical', 'City'],
    distanceFromAmman: 50,
    hotelPrice: 40,
    color: Color(0xFFB89A6B),
    activities: [
      ActivityIdea("Hadrian's Arch & Hippodrome", 'Morning', true, 1, 'Cultural exploration'),
      ActivityIdea('Oval Plaza & the Cardo', 'Morning', true, 0, 'Cultural exploration'),
      ActivityIdea('Jerash Archaeological Museum', 'Afternoon', false, 0, 'Cultural exploration'),
      ActivityIdea('South Theatre & Temple of Artemis', 'Afternoon', true, 0, 'Cultural exploration'),
      ActivityIdea('Olive grove picnic', 'Afternoon', true, 5, 'Family activities'),
      ActivityIdea('Traditional dinner in Jerash town', 'Evening', false, 12, 'Family activities'),
    ],
  ),
];

// Finds a destination by its id. Returns null if it is not found.
Destination? findDestination(String id) {
  for (Destination d in destinations) {
    if (d.id == id) {
      return d;
    }
  }
  return null;
}
