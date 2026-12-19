import 'package:flutter/material.dart';

import '../models/destination.dart';

// Shows the photo of a destination from assets/images/<id>.jpg.
// If there is no photo, it shows a colored box with an icon instead.
class DestinationImage extends StatelessWidget {
  final Destination destination;
  final double height;
  final double radius; // round corners

  const DestinationImage({super.key, required this.destination, this.height = 160, this.radius = 0});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.asset(
        destination.imagePath,
        height: height,
        width: double.infinity,
        fit: BoxFit.cover,
        // Runs when the photo is missing.
        errorBuilder: (context, error, stackTrace) {
          return Container(
            height: height,
            width: double.infinity,
            color: destination.color,
            child: const Icon(Icons.landscape, color: Colors.white70, size: 48),
          );
        },
      ),
    );
  }
}
