import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:request_handling/riverpod/state/socket_state.dart';
import '../../models/request.dart';
import '../../services/socket_service.dart';

class RealtimeNotifier extends StateNotifier<SocketState> {
  final SocketService _socketService = SocketService();

  RealtimeNotifier() : super(const SocketState()) {
    _setupSocketListeners();
    _setupConnectionMonitoring();
  }

  void _setupSocketListeners() {
    _socketService.listenToRequestUpdates(_handleRequestUpdate);
    _socketService.listenToNewRequests(_handleNewRequest);
    _socketService.listenToAdminUpdates(_handleAdminUpdate);
  }

  void _setupConnectionMonitoring() {
    _socketService.setConnectionStatusCallback((isConnected) {
      state = state.copyWith(isConnected: isConnected);
    });
    state = state.copyWith(isConnected: _socketService.isConnected);
  }

  void _handleRequestUpdate(Map<String, dynamic> data) {
    final updatedRequest = Request.fromMap(data['request']);

    final updatedRequests = [...state.requests];
    final index = updatedRequests.indexWhere((r) => r.id == updatedRequest.id);

    if (index != -1) {
      updatedRequests[index] = updatedRequest;
    } else {
      updatedRequests.add(updatedRequest);
    }

    state = state.copyWith(
      requests: updatedRequests,
      lastNotification: data['message'] ?? 'Request updated',
    );
  }

  void _handleNewRequest(Map<String, dynamic> data) {
    final newRequest = Request.fromMap(data['request']);
    final updatedPending = [newRequest, ...state.pendingRequests];

    state = state.copyWith(
      pendingRequests: updatedPending,
      lastNotification: data['message'] ?? 'New request received',
    );
  }

  void _handleAdminUpdate(Map<String, dynamic> data) {
    final updatedRequest = Request.fromMap(data['request']);

    final updatedPending = [...state.pendingRequests];
    final index = updatedPending.indexWhere((r) => r.id == updatedRequest.id);

    if (index != -1) {
      if (updatedRequest.status == 'Confirmed' ||
          updatedRequest.status == 'Partially Fulfilled') {
        updatedPending.removeAt(index);
      } else {
        updatedPending[index] = updatedRequest;
      }
    }

    state = state.copyWith(
      pendingRequests: updatedPending,
      lastNotification: data['message'] ?? 'Request processed',
    );
  }

  void joinAdminRoom() {
    _socketService.joinAdminRoom();
  }

  void clearNotification() {
    state = state.copyWith(lastNotification: null);
  }

  void checkConnectionStatus() {
    _socketService.checkConnectionStatus();
  }

  Map<String, dynamic> getConnectionInfo() {
    return _socketService.getConnectionInfo();
  }

  void reconnect() {
    _socketService.reconnect();
  }

  void testLatency() {
    _socketService.ping(
      onPong: (latency) {
        debugPrint('Connection latency: ${latency.inMilliseconds}ms');
      },
    );
  }

  Future<void> initializeSocket(String serverUrl, String userId) async {
    await _socketService.initializeSocket(serverUrl, userId);
  }

  @override
  void dispose() {
    _socketService.disconnect();
    super.dispose();
  }
}

final realtimeProvider = StateNotifierProvider<RealtimeNotifier, SocketState>(
  (ref) => RealtimeNotifier(),
);
