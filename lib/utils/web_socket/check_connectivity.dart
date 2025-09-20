import 'dart:async';
import 'dart:developer';

import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:rxdart/rxdart.dart';

class ConnectionStatusSingleton {
  static final ConnectionStatusSingleton _singleton =
      ConnectionStatusSingleton._internal();

  // Private constructor
  ConnectionStatusSingleton._internal();

  // Singleton access
  static ConnectionStatusSingleton getInstance() => _singleton;

  bool hasConnection = false;

  final BehaviorSubject<bool> connectionChangeSubject = BehaviorSubject<bool>();

  final InternetConnectionChecker _connectivity =
      InternetConnectionChecker.instance;

  Future<void> initialize() async {
    // Check if the internet is available when the page is loaded
    connectionChangeSubject.add(await _connectivity.hasConnection);

    _connectivity.onStatusChange
        .listen((isConnected) {
          checkConnection(isConnected);
          // Emit the updated connection status
        });
  }

  void dispose() {
    //connectionChangeSubject.close();
  }

  // Check actual internet connectivity
   checkConnection(InternetConnectionStatus event) async {
    hasConnection = InternetConnectionStatus.connected.index == event.index;
    connectionChangeSubject.add(hasConnection);
  }
}
