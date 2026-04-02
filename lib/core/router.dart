import 'package:flutter/material.dart';
import '../screens/home_screen.dart';
import '../screens/compress_screen.dart';
import '../screens/trim_screen.dart';
import '../screens/convert_screen.dart';
import '../screens/history_screen.dart';
import '../screens/paywall_screen.dart';

class AppRouter {
  static const String home = '/';
  static const String compress = '/compress';
  static const String trim = '/trim';
  static const String convert = '/convert';
  static const String history = '/history';
  static const String paywall = '/paywall';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return _buildRoute(const HomeScreen(), settings);
      case compress:
        return _buildRoute(const CompressScreen(), settings);
      case trim:
        return _buildRoute(const TrimScreen(), settings);
      case convert:
        return _buildRoute(const ConvertScreen(), settings);
      case history:
        return _buildRoute(const HistoryScreen(), settings);
      case paywall:
        return _buildRoute(const PaywallScreen(), settings);
      default:
        return _buildRoute(const HomeScreen(), settings);
    }
  }

  static PageRouteBuilder _buildRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeOutCubic;
        var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
        var offsetAnimation = animation.drive(tween);
        
        return SlideTransition(
          position: offsetAnimation,
          child: FadeTransition(
            opacity: animation,
            child: child,
          ),
        );
      },
      transitionDuration: const Duration(milliseconds: 350),
      reverseTransitionDuration: const Duration(milliseconds: 300),
    );
  }
}
