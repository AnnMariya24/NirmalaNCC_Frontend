import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';


import '../screens/officer/feedbackpoll/create_poll_screen.dart';
import '../screens/officer/feedbackpoll/officer_feedback_screen.dart';
import '../screens/register_screen.dart';
import '../screens/splash_screen.dart';
import '../screens/onboarding_screen.dart';
import '../screens/login_screen.dart';
import '../screens/cadets/dashboard/profile_wizard_screen.dart';
import '../screens/cadets/dashboard/cadet_dashboard_screen.dart';
import '../screens/cadets/profile/profile_screen.dart';
import '../screens/officer/officer_dashboard_screen.dart';

/// ✅ GLOBAL NAVIGATOR KEY
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

final GoRouter appRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/officer-dashboard',
      builder: (context, state) => const OfficerDashboardScreen(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/profile-form',
      builder: (context, state) => const ProfileWizardScreen(),
    ),
    GoRoute(
      path: '/dashboard',
      builder: (context, state) => const CadetDashboard(),
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const ProfileScreen(),
    ),
    GoRoute(
      path: '/officer-feedback',
      builder: (context, state) => const OfficerFeedbackScreen(),
    ),
    GoRoute(
      path: '/create-poll',
      builder: (context, state) => const CreatePollScreen(),
    ),
    
  ],
);
