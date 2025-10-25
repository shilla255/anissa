import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/routes/route_names.dart';
import '../../../../core/utils/logger/app_logger.dart';




class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  // --- Configuration ---
  final String lottiePath = 'assets/lottie/animation.json';
  final Duration fadeDuration = const Duration(milliseconds: 300);
  final Duration splashDuration = const Duration(seconds: 9); // Your 7-second delay

  @override
  void initState() {
    super.initState();
    AppLogger.info('🎬 SplashPage: Initializing (Lottie)');

    // Fade Animation
    _fadeController = AnimationController(duration: fadeDuration, vsync: this);
    _fadeAnimation = CurvedAnimation(parent: _fadeController, curve: Curves.easeIn);

    // Start the fade-in
    _fadeController.forward();

    // Start the navigation timer
    _startNavigationTimer();
  }

  /// Starts a timer to navigate after the [splashDuration]
  void _startNavigationTimer() {
    AppLogger.debug('🎬 SplashPage: Starting $splashDuration timer...');
    Timer(splashDuration, () {
      if (mounted) {
        AppLogger.info('🎬 SplashPage: Timer complete. Navigating to Home.');
        context.replace(RouteNames.home); // Use replace to remove splash from stack
      }
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryDark, // Dark background
      body: FadeTransition(
        opacity: _fadeAnimation, // Apply fade effect
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            // --- LOTTIE FIX ---
            // Changed from BoxFit.contain to BoxFit.fill
            Lottie.asset(
              lottiePath,
              fit: BoxFit.fill, // <-- THIS IS THE FIX
              width: double.infinity,
              height: double.infinity,
            ),
            // Optional: Gradient Overlay
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    // --- OPACITY FIX ---
                    Colors.black.withAlpha((255 * 0.0).round()), // Less dark at top
                    Colors.black.withAlpha((255 * 0.4).round()), // Slightly darker at bottom
                  ],
                  stops: const [0.5, 1.0],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}