import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The TripMate logo: a map pin with a sun inside it.
class TripMateLogo extends StatelessWidget {
  const TripMateLogo({super.key, this.size = 32});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          // The map pin
          Icon(Icons.location_on, size: size, color: AppColors.primary),

          // The sun (a small circle inside the pin)
          Positioned(
            top: size * 0.25,
            child: Container(
              width: size * 0.25,
              height: size * 0.25,
              decoration: const BoxDecoration(
                color: AppColors.accent,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
