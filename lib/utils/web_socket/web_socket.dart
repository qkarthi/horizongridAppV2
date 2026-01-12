import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:horizon_grid_app/utils/shared_preference.dart';
import 'package:rxdart/rxdart.dart';

class WebsocketPool {
  static final Map<String, WebsocketManager> _instances = {};
//Used for light update
  String? lastUpdatedLightStatus;

  static WebsocketManager getInstance(
    String id,
    Map<String, dynamic>? firstMsg,
  ) {
    try {
      if (_instances.containsKey(id)) {
        return _instances[id]!;
      } else {
        return _instances.putIfAbsent(id, () => WebsocketManager(firstMsg!));
      }
    } catch (ex, stack) {
      log(ex.toString(), stackTrace: stack);
      rethrow;
    }
  }

  static void disposeInstance(String id,{bool? full=false}) {
    if (_instances.containsKey(id)) {
      _instances[id]!.dispose(full: full!);
      _instances.remove(id);
    }
  }

  static void disposeAll() {
    _instances.forEach((_, instance) => instance.dispose());
    _instances.clear();
  }

  static bool isConnected(String id) {
    return _instances.containsKey(id) && _instances[id]!.isConnected();
  }
}

class WebsocketManager {




  //WebSocket................
  final Map<String, dynamic>? firstMsg;
  WebSocket? _socket;
  String? token;
  bool socketConnected = false;
  int repeatedConnect = 0;



  final websocketSubject = BehaviorSubject<dynamic>();
  final websocketListSubject = BehaviorSubject<dynamic>();
  final websocketErrorSubject = BehaviorSubject<dynamic>();

  WebsocketManager(this.firstMsg);

  Future<void> initialize() async {
    _socket = null;
    final preferenceHelper = PreferenceHelper();
    token = await preferenceHelper.getString(PreferenceHelper.TOKEN);

    try {
      if (!socketConnected || _socket == null) {
        _socket = await WebSocket.connect(
          'wss://dashboard.horizongrid.in/api/ws',
        );
      }

      if (firstMsg != null && firstMsg!.isNotEmpty && token?.isNotEmpty == true) {
        _connectToWebSocket();
      } else {
        log(firstMsg!.isNotEmpty.toString());
        log(firstMsg.toString());
        log(token!.isNotEmpty.toString());
        log(token!.toString());
        _handleError("Token or first message is missing");
      }
    } catch (ex) {
      _handleError("WebSocket: $ex");
    }
  }

  void _connectToWebSocket() {
    try{
    _socket!.listen(
          (event) {
        repeatedConnect = 0;
        socketConnected = true;
        if (!websocketSubject.isClosed) {
          websocketSubject.add(event);
        }
        if (listPageTimeSeriesUpdate(event)) {
          if (!websocketListSubject.isClosed) {
            websocketListSubject.add(event);
          }
        }
      },
      onDone: () {
        // socketConnected = false;
        // if (repeatedConnect < 2) {
        //   repeatedConnect++;
        //   _handleError("Reconnecting websocket");
        //   initialize();
        // } else {
        //   _handleError(_socket?.closeReason ?? "WebSocket: Connection closed");
        // }
      },
      onError: (error) {
        socketConnected = false;
        if (repeatedConnect < 2) {
          repeatedConnect++;
          _handleError("Reconnecting websocket");
          initialize();
        } else {
          _handleError("WebSocket: $error");
        }
      },
    );

    // Send first (auth) message
    final firstMessage = {
      "cmds": [
        {"type": "NOTIFICATIONS_COUNT", "cmdId": 1},
      ],
      "authCmd": {"cmdId": 0, "token": token},
    };
    _socket?.add(jsonEncode(firstMessage));

    // Send entity and latest commands
    int cmdId = 2;
    for (var device in firstMsg!.entries) {
      for (var type in device.value.entries) {
        for (var key in type.value) {
          var entityCmd = {
            "cmds": [
              {
                "type": "ENTITY_DATA",
                "query": {
                  "entityFilter": {
                    "type": "singleEntity",
                    "singleEntity": {"entityType": "DEVICE", "id": device.key},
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
  }catch(ex,stack){
      log(ex.toString(),stackTrace: stack);
    }
  }

  void dispose({bool full = false}) {
    _socket?.close(1000, "Closed by user");

    if (full) {
      websocketSubject.close();
      websocketListSubject.close();
      websocketErrorSubject.close();
    }
    socketConnected = false;
  }



  bool isConnected() {
    return _socket != null && _socket!.readyState == WebSocket.open;
  }

  Future<bool> checkConnectionAndClose() async {
    try {
      if (_socket != null && _socket!.readyState == WebSocket.open) {
        await _socket!.close(1000, "Disconnected");
        socketConnected = false;
      }
      return _socket?.readyState == WebSocket.closed;
    } catch (ex) {
      return false;
    }
  }

  bool listPageTimeSeriesUpdate(String event) {
    try {
      final data = jsonDecode(event) as Map<String, dynamic>;
      final latest = (data['update'] as List?)?.first as Map<String, dynamic>?;
      final timeSeries =
          latest?['latest']?['TIME_SERIES'] as Map<String, dynamic>?;

      if (timeSeries == null) return false;

      return timeSeries['a1sta'] != null ||
          timeSeries['a2sta'] != null ||
          timeSeries['j'] != null ||
          timeSeries['k'] != null ||
          timeSeries['o'] != null ||
          timeSeries['i'] != null;
    } catch (e) {
      return false;
    }
  }

  Future<void> _handleError(String msg) async {
    if (!websocketErrorSubject.isClosed) websocketErrorSubject.add(msg);
  }
}
