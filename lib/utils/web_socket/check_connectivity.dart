import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectionStatusSingleton {
  static final ConnectionStatusSingleton _singleton =
  ConnectionStatusSingleton._internal();

  ConnectionStatusSingleton._internal();

  static ConnectionStatusSingleton getInstance() => _singleton;

  bool hasConnection = false;

  final StreamController<bool> _connectionChangeController =
  StreamController<bool>.broadcast();

  final Connectivity _connectivity = Connectivity();

  Stream<bool> get connectionChange => _connectionChangeController.stream;

    // Initialize the listener
  void initialize() {

    // Check if internet is on page open
    checkConnection();

    // Check if internet changed after page open
    _connectivity.onConnectivityChanged.listen((event) {
      checkConnection();
    },);
  }

  void dispose() {
    _connectionChangeController.close();
  }

  // Check actual internet connectivity
  Future<bool> checkConnection() async {
    try {
      final result = await InternetAddress.lookup('google.com');
      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        hasConnection = true;
      } else {
        hasConnection = false;
      }
    } on Exception catch (_) {
      hasConnection = false;
    }
      _connectionChangeController.add(hasConnection);
       return hasConnection;
  }
}
