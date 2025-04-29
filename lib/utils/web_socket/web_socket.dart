import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import '../shared_preference.dart';

class WebsocketSingleton {
  static WebsocketSingleton? _singleton;
  Map<String, dynamic> firstMsg;

  factory WebsocketSingleton(Map<String, dynamic> firstMsg) {
    _singleton = WebsocketSingleton._internal(firstMsg);
    return _singleton!;
  }

  WebsocketSingleton._internal(this.firstMsg);

  static WebsocketSingleton getInstance() => _singleton!;

  String? token;
  WebSocket? _socket;
  bool? socketConnected;

  final StreamController<dynamic> _websocketController =
      StreamController<dynamic>.broadcast();

  Stream<dynamic> get webSocketStream => _websocketController.stream;

  final StreamController<dynamic> _websocketErrorController =
      StreamController<dynamic>.broadcast();

  Stream<dynamic> get webSocketErrorStream => _websocketErrorController.stream;

  // Initialize WebSocket connection
  void initialize() async {
    _socket = null;
    final preferenceHelper = PreferenceHelper();
    token = (await preferenceHelper.getString(PreferenceHelper.TOKEN))!;
    log("subash");
    try {
      String url = 'ws://horizongrid.in:8873/api/ws';
      _socket = await WebSocket.connect(url);
      if (firstMsg.isNotEmpty &&
          token != null &&
          token != null &&
          token!.isNotEmpty) {
        print(socketConnected.toString()+"sssssubash");
        _connectToWebSocket();
      } else {
        _handleError("Token or first message is missing");
      }
    } catch (ex) {
      log(ex.toString() + "initializeException");
    }
  }

  void dispose() {
    _socket!.close(1000);
  }

  // Error handling
  Future<void> _handleError(String errorMsg) async {
    _websocketErrorController.add(errorMsg);
  }

  // WebSocket connection

  Future<void> _connectToWebSocket() async {
    try {
      _socket!.listen(
        (event) {
          socketConnected = true;

          _websocketController.add(event);
        },
        onDone: () {
          socketConnected = false;
          if (_socket!.closeReason != null) {
            _handleError("WebSocket: ${_socket!.closeReason.toString()}");
          } else {
            _handleError("WebSocket: Connection is closed");
          }
        },
        onError: (error) {
          socketConnected = false;
          if (error != null) {
            _handleError("WebSocket Error: $error");
          } else {
            _handleError("WebSocket: Something went wrong, Please try again");
          }
        },
      );

      // Send the first message as JSON string
      var firstMessage = {
        "cmds": [
          {"type": "NOTIFICATIONS_COUNT", "cmdId": 1},
        ],
        "authCmd": {"cmdId": 0, "token": token},
      };
      if (_socket != null) {
        String encodedMessage = jsonEncode(firstMessage);
        _socket!.add(encodedMessage);
      }

      //Send the Second Message as JSON string
      int cmdId = 2;
      for (var device in firstMsg.entries) {
        for (var type in device.value.entries) {
          for (var key in type.value) {
            var secondMessage = {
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
            if (_socket != null) {
              String encodedMessage = jsonEncode(secondMessage);
              _socket!.add(encodedMessage);
            }
            cmdId++;
          }
        }
      }

      //Send the Third Message as JSON string
      cmdId = 2;
      for (var device in firstMsg.entries) {
        for (var type in device.value.entries) {
          for (var key in type.value) {
            var thirdMessage = {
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
            if (_socket != null) {
              String encodedMessage = jsonEncode(thirdMessage);
              _socket!.add(encodedMessage);
            }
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
}
