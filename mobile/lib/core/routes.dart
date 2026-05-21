import 'package:flutter/material.dart';
import '../features/auth/splash_screen.dart';
import '../features/home/home_screen.dart';
import '../features/agent/agent_processing_screen.dart';
import '../features/providers/provider_results_screen.dart';
import '../features/booking/booking_screen.dart';
import '../features/trace/agent_trace_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/layout/main_layout.dart';
import '../features/bookings/my_bookings_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/profile/settings_screen.dart';
import '../features/notifications/notifications_screen.dart';
class AppRoutes {
  static const String login = '/login';
  static const String main = '/main';
  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String notifications = '/notifications';
  static const String splash = '/';
  static const String home = '/home';
  static const String processing = '/processing';
  static const String providers = '/providers';
  static const String booking = '/booking';
  static const String trace = '/trace';

  static Route<dynamic> generateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case main:
        return MaterialPageRoute(builder: (_) => const MainLayoutScreen());
      case profile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
      case settings:
        return MaterialPageRoute(builder: (_) => const SettingsScreen());
      case notifications:
        return MaterialPageRoute(builder: (_) => const NotificationsScreen());
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case home:
        return MaterialPageRoute(builder: (_) => const MainLayoutScreen());
      case processing:
        final args = routeSettings.arguments;
        String input = 'I need a service';
        String? location;
        if (args is String) {
          input = args;
        } else if (args is Map) {
          input = args['input'] ?? input;
          location = args['location'];
        }
        return MaterialPageRoute(
          builder: (_) => AgentProcessingScreen(userInput: input, userLocation: location),
        );
      case providers:
        return MaterialPageRoute(builder: (_) => const ProviderResultsScreen());
      case booking:
        return MaterialPageRoute(builder: (_) => const BookingConfirmationScreen());
      case trace:
        return MaterialPageRoute(builder: (_) => const AgentTraceScreen());
      default:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
    }
  }
}
