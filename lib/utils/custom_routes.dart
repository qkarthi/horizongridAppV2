import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:horizon_grid_app/model/device/device_list_response.dart';
import 'package:horizon_grid_app/utils/route_path.dart';

import '../main.dart';
import '../model/device/raw_dynamic_request.dart';
import '../screens/account/change_password/change_password.dart';
import '../screens/account/login/login_screen.dart';
import '../screens/device/device_list_dashboard/device_list_dashboard_screen.dart';
import '../screens/logs/logs_screen.dart';
import '../screens/mode/scheduler/scheduler.dart' show SchedulerPage;
import '../screens/mode/scheduler_list/scheduler_list.dart';
import '../splash_screen.dart';

class CustomRouter {
  final GoRouter router = GoRouter(
    navigatorKey: navigatorKey,
    initialLocation: RoutePath.splashScreen,
    routes: <GoRoute>[
      GoRoute(
        path: '/',
        name: RoutePath.splashScreen,
        builder:
            (BuildContext context, GoRouterState state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        name: RoutePath.loginScreen,
        builder:
            (BuildContext context, GoRouterState state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/deviceScreen',
        name: RoutePath.deviceScreen,
        builder:
            (BuildContext context, GoRouterState state) =>
                const DeviceListDashboardScreen(),
      ),

      GoRoute(
        path: '/changePasswordScreen',
        name: RoutePath.changePasswordScreen,
        builder:
            (BuildContext context, GoRouterState state) =>
                const ChangePassword(),
      ),

      GoRoute(
        path: '/scheduleListScreen',
        name: RoutePath.scheduleListScreen,
        builder: (BuildContext context, GoRouterState state) {
          final deviceData =
              state.extra as dynamic; // Use your actual data type
          return SchedulerList(deviceData: deviceData);
        },
      ),

      GoRoute(
        path: '/schedulePageScreen',
        name: RoutePath.schedulePageScreen,
        builder: (BuildContext context, GoRouterState state) {
          final scheduleData = state.extra as RawDynamic;

          return SchedulerPage(scheduleData: scheduleData);
        },
      ),

      GoRoute(
        path: '/logsPageScreen',
        name: RoutePath.logsPageScreen,
        builder: (BuildContext context, GoRouterState state) {
          final deviceId = state.extra as String;
          return LogsScreen(deviceId: deviceId);
        },
      ),
    ],
  );
}
