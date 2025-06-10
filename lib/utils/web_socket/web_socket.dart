import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:rxdart/rxdart.dart';
import '../shared_preference.dart';

class WebsocketSingleton {
  static WebsocketSingleton? _singleton;
  Map<String, dynamic> firstMsg;

  factory WebsocketSingleton(Map<String, dynamic> firstMsg) {
    if (_singleton != null) {
      _singleton!.firstMsg = firstMsg;
      return _singleton!;
    }
    _singleton = WebsocketSingleton._internal(firstMsg);
    return _singleton!;
  }

  WebsocketSingleton._internal(this.firstMsg);

  static WebsocketSingleton getInstance() => _singleton!;

  String? token;
  WebSocket? _socket;
  bool? socketConnected;
  int repeatedConnect=0;

  final websocketSubject = PublishSubject<dynamic>();
  final websocketListSubject = PublishSubject<dynamic>();
  final websocketErrorSubject = PublishSubject<dynamic>();

  // Initialize WebSocket connection
  void initialize() async {
    _socket = null;
    final preferenceHelper = PreferenceHelper();
    token = (await preferenceHelper.getString(PreferenceHelper.TOKEN))!;
    try {
      if (socketConnected == null ||
          (socketConnected != null && !socketConnected!) ||
          _socket == null) {
        String url = 'wss://dashboard.horizongrid.in/api/ws';
        _socket = await WebSocket.connect(url);
      }
      if (firstMsg.isNotEmpty && token != null && token!.isNotEmpty) {
        _connectToWebSocket();
      } else {
        _handleError("Token or first message is missing");
      }
    } catch (ex) {
      _handleError("WebSocket: $ex");
    }
  }

  void dispose() {
    _socket?.close(1000);
    websocketSubject.close();
    websocketErrorSubject.close();
  }

  Future<void> _handleError(String errorMsg) async {
    websocketErrorSubject.add(errorMsg);
  }

  Future<void> _connectToWebSocket() async {
    try {
      _socket!.listen(
        (event) {
          repeatedConnect=0;
          socketConnected = true;
          websocketSubject.add(event);
          if (hasValidTimeSeriesUpdate(event)) {
            websocketListSubject.add(event);
          }
        },
        onDone: () {
          socketConnected = false;
          if(repeatedConnect <2){
            repeatedConnect++;
            _handleError(
              "Reconnecting websocket",
            );
            initialize();
          }else {
            _handleError(
              _socket?.closeReason ?? "WebSocket: Connection is closed",
            );
          }
        },
        onError: (error) {
          socketConnected = false;
          if(repeatedConnect <2){
            repeatedConnect ++;
            _handleError(
              "Reconnecting websocket",
            );
            initialize();
          }else {
            _handleError("WebSocket: $error");
          }
        },
      );

      // Send first message (auth + initial request)
      var firstMessage = {
        "cmds": [
          {"type": "NOTIFICATIONS_COUNT", "cmdId": 1},
        ],
        "authCmd": {"cmdId": 0, "token": token},
      };
      _socket?.add(jsonEncode(firstMessage));

      // Send second + third messages
      int cmdId = 2;
      for (var device in firstMsg.entries) {
        for (var type in device.value.entries) {
          for (var key in type.value) {
            var entityCmd = {
              "cmds": [
                {
                  "type": "ENTITY_DATA",
                  "query": {
                    "entityFilter": {
                      "type": "singleEntity",
                      "singleEntity": {
                        "entityType": "DEVICE",
                        "id": device.key,
                      },
                    },
                    "pageLink": {
                      "pageSize": 1,
                      "page": 0,
                      "sortOrder": {
                        "key": {"type": "ENTITY_FIELD", "key": "createdTime"},
                        "direction": "DESC",
                      },
                    },
                    "entityFields": [
                      {"type": "ENTITY_FIELD", "key": "name"},
                      {"type": "ENTITY_FIELD", "key": "label"},
                      {"type": "ENTITY_FIELD", "key": "additionalInfo"},
                    ],
                    "latestValues": [
                      {"type": type.key, "key": key},
                    ],
                  },
                  "cmdId": cmdId,
                },
              ],
            };
            _socket?.add(jsonEncode(entityCmd));

            var latestCmd = {
              "cmds": [
                {
                  "type": "ENTITY_DATA",
                  "cmdId": cmdId,
                  "latestCmd": {
                    "keys": [
                      {"type": type.key, "key": key},
                    ],
                  },
                },
              ],
            };
            _socket?.add(jsonEncode(latestCmd));

            cmdId++;
          }
        }
      }
    } catch (e) {
      _handleError("Connection Error: $e");
    }
  }

  bool? checkConnection() {
    return socketConnected;
  }

  Future<bool> checkConnectionAndClose() async {
    try {
      if (_socket != null && _socket!.readyState == WebSocket.open) {
        await _socket!.close(1000, "Disconnected");
        socketConnected = false;
      }
      return socketConnected! || _socket!.readyState == WebSocket.closed;
    } catch (ex) {
      return false;
    }
  }

  bool hasValidTimeSeriesUpdate(String event) {
    try {
      final data = jsonDecode(event) as Map<String, dynamic>;
      final latest = (data['update'] as List?)?.first as Map<String, dynamic>?;
      final timeSeries = latest?['latest']?['TIME_SERIES'] as Map<String, dynamic>?;

      if (timeSeries == null) return false;

      return timeSeries['a1sta'] != null ||
          timeSeries['a2sta'] != null ||
          timeSeries['a1st'] != null ||
          timeSeries['a2st'] != null;
    } catch (e) {
      print('Error parsing event: $e');
      return false;
    }
  }

}
