import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/tripmate_logo.dart';
import 'main_shell.dart';

// The first screen. After 2 seconds it opens the main screen.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

// "SingleTickerProviderStateMixin" gives the screen a ticker:
// a clock that tells the animation when the next frame is drawn.
class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  // ANIMATION: controls the logo animation (start, stop, duration).
  late AnimationController controller;
  // ANIMATION: the logo size, from 0.5 (half size) to 1.0 (full size).
  late Animation<double> scale;

  @override
  void initState() {
    super.initState();

    // ANIMATION: create the controller. It runs for 1 second.
    // "vsync: this" uses the ticker from SingleTickerProviderStateMixin.
    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );

    // ANIMATION: Tween = the start and end values (0.5 -> 1.0).
    // CurvedAnimation = the speed: easeOut starts fast, then slows down at the end.
    scale = Tween<double>(
      begin: 0.5,
      end: 1.0,
    ).animate(CurvedAnimation(parent: controller, curve: Curves.easeOut));

    // ANIMATION: start the animation.
    controller.forward();

    Future.delayed(const Duration(seconds: 5), () {
      // "mounted" is false if this screen was already closed.
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const MainShell()),
        );
      }
    });
  }

  // ANIMATION: free the controller when the screen closes (avoids memory leaks).
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ANIMATION: ScaleTransition resizes its child using the "scale" value.
            ScaleTransition(
              scale: scale,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const TripMateLogo(size: 64),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'TripMate',
              style: TextStyle(
                color: Colors.white,
                fontSize: 40,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Explore More. Plan Smarter.',
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 40),
            const CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}
