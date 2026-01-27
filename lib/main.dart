import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:horizon_grid_app/screens/template/hgfwmc3p1mv2/screen/hgfwmc3p1mv2_screen.dart';
import 'package:horizon_grid_app/utils/custom_colors.dart';

import 'package:horizon_grid_app/utils/custom_routes.dart';
import 'package:horizon_grid_app/utils/web_socket/check_connectivity.dart';import 'package:toastification/toastification.dart' show ToastificationWrapper;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  ConnectionStatusSingleton();
  runApp(const MyApp());
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return ToastificationWrapper(
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: 'Horizon Grid App',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          brightness: Brightness.light,
          // Define light theme colors
          drawerTheme: DrawerThemeData(backgroundColor: Colors.white),
        ),
        darkTheme: ThemeData.dark().copyWith(
          // Define dark theme colors
          drawerTheme: DrawerThemeData(
            backgroundColor: CustomColors.primaryColor,
          ),
        ),
        // Provide dark theme.
        themeMode: ThemeMode.system,
      
        routerConfig: CustomRouter().router,
      ),
    );
  }
}

class NavigationService {
  static void goToLogin() {
    navigatorKey.currentContext?.pushReplacementNamed('/login');
  }

  static void goToDeviceDetails(deviceRunning,deviceData,webSocketConnected) {
    navigatorKey.currentContext?.go(
        '/template3p1mv2',
        extra: {
          'deviceRunning': deviceRunning,
          'deviceData': deviceData,
          'webSocketConnected': webSocketConnected,
        },
    );

    // MaterialPageRoute(
    //   builder:
    //       (context) =>
    //       DeviceTemplateHGWC3P1MV2Details(
    //         deviceRunning: deviceRunning,
    //         deviceData: deviceData,
    //         webSocketConnected: false,
    //       ),
    // ),
  }
}
