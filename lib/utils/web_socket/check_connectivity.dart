import 'dart:async';

import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:rxdart/rxdart.dart';

class ConnectionStatusSingleton {
  static final ConnectionStatusSingleton _instance =
  ConnectionStatusSingleton._internal();

  factory ConnectionStatusSingleton() => _instance;

  ConnectionStatusSingleton._internal() {
    _init();
  }

  final InternetConnectionChecker _checker =
      InternetConnectionChecker.instance;

  final BehaviorSubject<bool> _controller =
  BehaviorSubject<bool>();

  Stream<bool> get connectionStream => _controller.stream.distinct();

  StreamSubscription? _subscription;

  void _init() {
    _subscription ??= _checker.onStatusChange
        .map((status) => status == InternetConnectionStatus.connected)
        .distinct()
        .listen((isConnected) {
      _controller.add(isConnected);
    });
  }

  Future<bool> get hasConnection async =>
      _checker.hasConnection;

  void dispose() {
    _subscription?.cancel();
    _controller.close();
  }
}
