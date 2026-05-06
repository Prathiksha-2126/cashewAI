import 'package:flutter/material.dart';
import '../utils/error_handler.dart';

class NavigationService {
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  // Valid routes for validation
  static const Set<String> validRoutes = {
    '/splash',
    '/login',
    '/home',
    '/scan',
    '/diagnosis',
    '/profile',
    '/pest-alerts',
    '/market-price',
    '/ai-saathi',
    '/weather',
    '/water-tracker',
  };

  static void navigateToTab(int tabIndex) {
    try {
      // Navigate to home and then switch to specific tab
      navigatorKey.currentState?.pushNamedAndRemoveUntil('/home', (route) => false);
      
      // Use a post-frame callback to switch tabs after navigation completes
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // Find the MainShell and switch tabs
        final context = navigatorKey.currentContext;
        if (context != null) {
          // Access the MainShell state through a more generic approach
          final mainShellState = context.findAncestorStateOfType<State<StatefulWidget>>();
          if (mainShellState != null && mainShellState.toString().contains('MainShell')) {
            // Use reflection or a more direct approach if needed
            // For now, just navigate to home
            debugPrint('Navigated to home, tab switching handled by MainShell');
          }
        }
      });
    } catch (e, stackTrace) {
      ErrorHandler.handleException(e, stackTrace);
    }
  }

  static void goBack() {
    try {
      if (navigatorKey.currentState?.canPop() == true) {
        navigatorKey.currentState?.pop();
      }
    } catch (e, stackTrace) {
      ErrorHandler.handleException(e, stackTrace);
    }
  }

  static Future<void> navigateToScreen(String routeName, {Object? arguments}) async {
    try {
      if (!validRoutes.contains(routeName)) {
        throw Exception('Invalid route: $routeName');
      }
      
      await navigatorKey.currentState?.pushNamed(routeName, arguments: arguments);
    } catch (e, stackTrace) {
      ErrorHandler.handleException(e, stackTrace);
      // Fallback to home if navigation fails
      try {
        await navigatorKey.currentState?.pushNamedAndRemoveUntil('/home', (route) => false);
      } catch (fallbackError) {
        ErrorHandler.handleError('Fallback navigation failed: $fallbackError');
      }
    }
  }

  static Future<void> replaceScreen(String routeName, {Object? arguments}) async {
    try {
      if (!validRoutes.contains(routeName)) {
        throw Exception('Invalid route: $routeName');
      }
      
      await navigatorKey.currentState?.pushReplacementNamed(routeName, arguments: arguments);
    } catch (e, stackTrace) {
      ErrorHandler.handleException(e, stackTrace);
    }
  }

  static Future<void> clearAndNavigate(String routeName, {Object? arguments}) async {
    try {
      if (!validRoutes.contains(routeName)) {
        throw Exception('Invalid route: $routeName');
      }
      
      await navigatorKey.currentState?.pushNamedAndRemoveUntil(
        routeName,
        (route) => false,
        arguments: arguments,
      );
    } catch (e, stackTrace) {
      ErrorHandler.handleException(e, stackTrace);
    }
  }

  static bool canGoBack() {
    try {
      return navigatorKey.currentState?.canPop() ?? false;
    } catch (e) {
      ErrorHandler.handleError('Error checking navigation stack: $e');
      return false;
    }
  }

  }
