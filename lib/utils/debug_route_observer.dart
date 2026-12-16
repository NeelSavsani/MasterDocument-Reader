
import 'package:flutter/material.dart';

class DebugRouteObserver extends NavigatorObserver {
  void _logRoute(String action, Route<dynamic>? route) {
    final routeName = route?.settings.name ?? 'Unnamed Route';

    debugPrint(
      '\n========== NAVIGATION DEBUG ==========\n'
          'Action: $action\n'
          'Screen: $routeName\n'
          'Route Type: ${route.runtimeType}\n'
          '=====================================\n',
    );
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    _logRoute('PUSH', route);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    _logRoute('POP - Returned to', previousRoute);
  }

  @override
  void didReplace({
    Route<dynamic>? newRoute,
    Route<dynamic>? oldRoute,
  }) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    _logRoute('REPLACE', newRoute);
  }
}
