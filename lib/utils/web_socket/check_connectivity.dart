import 'dart:async';
import 'dart:developer';

import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:rxdart/rxdart.dart';


class ConnectionStatusSingleton {
  static final ConnectionStatusSingleton _instance =
  ConnectionStatusSingleton._internal();
  ConnectionStatusSingleton._internal();
  factory ConnectionStatusSingleton() => _instance;

  final InternetConnectionChecker _checker =
      InternetConnectionChecker.instance;

  final BehaviorSubject<bool?> _connectionSubject =
  BehaviorSubject<bool?>.seeded(null);

  Stream<bool?> get connectionStream =>
      _connectionSubject.stream.distinct();

  bool? get hasConnection => _connectionSubject.value;

  Future<void> initialize() async {
    final initial = await _checker.hasConnection;

    // Update initial value
    _connectionSubject.add(initial);

    _checker.onStatusChange
        .map((s) => s == InternetConnectionStatus.connected)
        .distinct()
        .listen((event) {
          log("connectibity");
      _connectionSubject.add(event);
        },);
  }

  void dispose() {
    _connectionSubject.close();
  }
}

