import 'dart:async';
import 'package:flutter/material.dart';
import '../AppColors.dart';
import '../Core/Session/SessionManager.dart';

/// Splash screen shown on app launch.
///
/// - Animates the logo in with a fade + gentle scale.
/// - Uses AppColors.headerGradient (black -> deep green) as the backdrop,
///   so it visually matches your header/brand styling.
/// - Waits [displayDuration] (or until any async init you add finishes),
///   then checks the saved session and calls [onSessionResolved] with
///   whether the user is already logged in, so you can route accordingly.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.onSessionResolved,
    this.displayDuration = const Duration(milliseconds: 2400),
  });

  /// Called once the splash animation + minimum display time are done.
  /// `isLoggedIn` tells you whether a saved session exists, so you can
  /// push DashboardScreen or LoginScreen accordingly.
  final ValueChanged<bool> onSessionResolved;

  /// Minimum time the splash stays visible.
  final Duration displayDuration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);

    _scale = Tween<double>(
      begin: 0.85,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _controller.forward();
    _resolveSessionAfterDelay();
  }

  Future<void> _resolveSessionAfterDelay() async {
    // Run the minimum display timer and the session check in parallel,
    // so we don't wait longer than necessary.
    final results = await Future.wait([
      Future.delayed(widget.displayDuration),
      SessionManager.isLoggedIn(),
    ]);

    if (!mounted) return;

    final isLoggedIn = results[1] as bool;
    widget.onSessionResolved(isLoggedIn);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryDark,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fade,
          child: ScaleTransition(
            scale: _scale,
            child: SizedBox.expand(
              child: Image.asset('assets/splashscreen.png', fit: BoxFit.cover),
            ),
          ),
        ),
      ),
    );
  }
}
