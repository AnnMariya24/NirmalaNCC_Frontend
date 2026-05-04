import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../services/auth_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.85,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutBack,
      ),
    );

    _controller.forward();

    _goToNext();
  }

////////////////////////////////////////////////////////////
  /// NAVIGATION LOGIC
////////////////////////////////////////////////////////////

  Future<void> _goToNext() async {
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    final seenOnboarding = await AuthService.isOnboardingSeen();

    /// If onboarding not completed
    if (!seenOnboarding) {
      context.go('/onboarding');
      return;
    }

    /// Check login session (1 hour)
    final loggedIn = await AuthService.isLoggedIn();

    if (!loggedIn) {
      context.go('/login');
      return;
    }

    /// Get stored user role
    final role = await AuthService.getRole();

    if (!mounted) return;

    /// Navigate based on role
    if (role == "OFFICER") {
      context.go('/officer-dashboard');
    } else if (role == "CADET") {
      context.go('/dashboard');
    } else {
      context.go('/login');
    }
  }

////////////////////////////////////////////////////////////
  /// DISPOSE
////////////////////////////////////////////////////////////

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

////////////////////////////////////////////////////////////
  /// UI (UNCHANGED)
////////////////////////////////////////////////////////////

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Center(
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/logo/ncclogo.png',
                  height: 120,
                ),
                const SizedBox(height: 20),
                const Text(
                  "NIRMALA NCC",
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2,
                    color: Color(0xFF0D47A1),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "National Cadet Corps",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  "Unity & Discipline",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade600,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 30),
                const SizedBox(
                  width: 30,
                  height: 30,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Color(0xFF0D47A1),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
