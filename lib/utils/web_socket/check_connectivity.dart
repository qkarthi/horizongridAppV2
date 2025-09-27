import 'dart:async';
import 'dart:developer';

import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:rxdart/rxdart.dart';

import 'package:rxdart/rxdart.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';

class ConnectionStatusSingleton {
  // Singleton setup
  static final ConnectionStatusSingleton _instance =
  ConnectionStatusSingleton._internal();
  ConnectionStatusSingleton._internal();
  factory ConnectionStatusSingleton() => _instance;

  final _connectionController = BehaviorSubject<bool>();
  final InternetConnectionChecker _checker =
      InternetConnectionChecker.instance;

  // Public stream (read-only, distinct to avoid duplicates)
  Stream<bool> get connectionStream =>
      _connectionController.stream.distinct();

  // Current connection state
  bool get hasConnection => _connectionController.valueOrNull ?? false;

  Future<void> initialize() async {
    // Emit initial status
    final initial = await _checker.hasConnection;
    _connectionController.add(initial);

    // Listen for future changes
    _checker.onStatusChange.listen((status) {
      final connected = status == InternetConnectionStatus.connected;

      // Add only if value actually changed
      if (_connectionController.valueOrNull != connected) {
        _connectionController.add(connected);
      }
    });
  }

  void dispose() {
    _connectionController.close();
  }
}
