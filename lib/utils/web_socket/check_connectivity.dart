import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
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

  final Connectivity _connectivity = Connectivity();


  void initialize() {
    // Check if the internet is available when the page is loaded
    checkConnection();

    _connectivity.onConnectivityChanged
        .switchMap((event) async* {
      yield await checkConnection();
    }).listen((isConnected) {
      // Emit the updated connection status
      connectionChangeSubject.add(hasConnection);
    });
  }

  void dispose() {
    connectionChangeSubject.close();
  }

  // Check actual internet connectivity
  Future<bool> checkConnection() async {
    try {
      final result = await InternetAddress.lookup('google.com');
      log(result.isEmpty.toString()+"Imter");
      hasConnection = result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } on Exception catch (_) {
      hasConnection = false;
    }

    return hasConnection;
  }
}
