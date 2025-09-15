import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:shared_preferences/shared_preferences.dart';

class SocketService {
  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;
  SocketService._internal();

  io.Socket? _socket;
  bool _isConnected = false;
  String? _currentUserId;

  Function(bool)? _onConnectionStatusChanged;
  bool get isConnected => _isConnected;
  String? get currentUserId => _currentUserId;
  io.Socket? get socket => _socket;

  Future<void> initializeSocket(String serverUrl, String userId) async {
    try {
      _currentUserId = userId;
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null) {
        debugPrint('Token not found. Cannot connect to socket.');
        _updateConnectionStatus(false);
        return;
      }

      _socket = io.io(
        serverUrl,
        io.OptionBuilder()
            .setTransports(['websocket'])
            .enableAutoConnect()
            .setReconnectionAttempts(5)
            .setReconnectionDelay(2000)
            .setReconnectionDelayMax(5000)
            .setExtraHeaders({'Authorization': 'Bearer $token'})
            .build(),
      );

      _setupSocketEventListeners(userId);
      _socket!.connect();

    } catch (e) {
      debugPrint('Error initializing socket: $e');
      _updateConnectionStatus(false);
    }
  }

  void _setupSocketEventListeners(String userId) {
    if (_socket == null) return;

    _socket!.onConnect((_) {
      debugPrint('Connected to server');
      _updateConnectionStatus(true);
      _socket!.emit('join-room', userId);
      debugPrint('Joined room: user_$userId');
    });

    _socket!.onDisconnect((_) {
      debugPrint('Disconnected from server');
      _updateConnectionStatus(false);
    });

    _socket!.onConnectError((data) {
      debugPrint('Socket connection error: $data');
      _updateConnectionStatus(false);
    });

    _socket!.onError((data) {
      debugPrint('Socket error: $data');
    });

    _socket!.onReconnect((data) {
      debugPrint('Reconnected to server');
      _updateConnectionStatus(true);
      _socket!.emit('join-room', userId);
      debugPrint('Rejoined room: user_$userId');
    });

    _socket!.onReconnectAttempt((data) {
      debugPrint('Attempting to reconnect...');
      _updateConnectionStatus(false);
    });

    _socket!.onReconnectError((data) {
      debugPrint('Reconnection error: $data');
      _updateConnectionStatus(false);
    });

    _socket!.onReconnectFailed((data) {
      debugPrint('Reconnection failed: $data');
      _updateConnectionStatus(false);
    });
  }

  void _updateConnectionStatus(bool isConnected) {
    if (_isConnected != isConnected) {
      _isConnected = isConnected;
      _onConnectionStatusChanged?.call(isConnected);
      debugPrint('Connection status changed: $isConnected');
    }
  }

  void setConnectionStatusCallback(Function(bool) callback) {
    _onConnectionStatusChanged = callback;
    callback(_isConnected);
  }

  void joinAdminRoom() {
    if (_socket != null && _isConnected) {
      _socket!.emit('join-admin');
      debugPrint('Joined admin room');
    } else {
      debugPrint('Cannot join admin room: Socket not connected');
    }
  }

  void listenToRequestUpdates(Function(Map<String, dynamic>) callback) {
    _socket?.on('requestUpdate', (data) {
      debugPrint('Request update received: $data');
      try {
        if (data is Map<String, dynamic>) {
          callback(data);
        } else {
          callback(Map<String, dynamic>.from(data));
        }
      } catch (e) {
        debugPrint('Error processing request update: $e');
      }
    });
  }

  void listenToNewRequests(Function(Map<String, dynamic>) callback) {
    _socket?.on('newRequest', (data) {
      debugPrint('New request received: $data');
      try {
        if (data is Map<String, dynamic>) {
          callback(data);
        } else {
          callback(Map<String, dynamic>.from(data));
        }
      } catch (e) {
        debugPrint('Error processing new request: $e');
      }
    });
  }

  void listenToAdminUpdates(Function(Map<String, dynamic>) callback) {
    _socket?.on('adminUpdate', (data) {
      debugPrint('Admin update received: $data');
      try {
        if (data is Map<String, dynamic>) {
          callback(data);
        } else {
          callback(Map<String, dynamic>.from(data));
        }
      } catch (e) {
        debugPrint('Error processing admin update: $e');
      }
    });
  }

  void emit(String event, dynamic data) {
    if (_socket != null && _isConnected) {
      _socket!.emit(event, data);
      debugPrint('Emitted event "$event": $data');
    } else {
      debugPrint('Cannot emit event "$event": Socket not connected');
    }
  }

  void emitWithAck(String event, dynamic data, Function? ack) {
    if (_socket != null && _isConnected) {
      _socket!.emitWithAck(event, data, ack: ack);
      debugPrint('Emitted event with ack "$event": $data');
    } else {
      debugPrint('Cannot emit event with ack "$event": Socket not connected');
    }
  }

  void checkConnectionStatus() {
    if (_socket != null) {
      final currentStatus = _socket!.connected;
      if (_isConnected != currentStatus) {
        _updateConnectionStatus(currentStatus);
      }
    } else {
      _updateConnectionStatus(false);
    }
  }

  void reconnect() {
    if (_socket != null) {
      debugPrint('Forcing reconnection...');
      _socket!.disconnect();
      _socket!.connect();
    }
  }

  void removeListener(String event) {
    _socket?.off(event);
    debugPrint('Removed listener for event: $event');
  }

  void removeAllListeners() {
    _socket?.off('requestUpdate');
    _socket?.off('newRequest');
    _socket?.off('adminUpdate');
    debugPrint('Removed all custom event listeners');
  }

  Map<String, dynamic> getConnectionInfo() {
    return {
      'isConnected': _isConnected,
      'currentUserId': _currentUserId,
      'socketId': _socket?.id,
      'transport': _socket?.connected == true ? 'websocket' : null,
      'hasSocket': _socket != null,
    };
  }

  void ping({Function(Duration)? onPong}) {
    if (_socket != null && _isConnected) {
      final stopwatch = Stopwatch()..start();

      _socket!.emitWithAck('ping', 'ping', ack: (data) {
        stopwatch.stop();
        final latency = stopwatch.elapsed;
        debugPrint('Ping response time: ${latency.inMilliseconds}ms');
        onPong?.call(latency);
      });
    }
  }

  void disconnect() {
    debugPrint('Disconnecting socket...');
    removeAllListeners();
    _onConnectionStatusChanged = null;
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
    _isConnected = false;
    _currentUserId = null;
    debugPrint('Socket disconnected and cleaned up');
  }

  void dispose() {
    disconnect();
  }
}