import 'package:equatable/equatable.dart';
import '../../models/request.dart';

class SocketState extends Equatable {
  final List<Request> requests;
  final List<Request> pendingRequests;
  final String? lastNotification;
  final bool isConnected;

  const SocketState({
    this.requests = const [],
    this.pendingRequests = const [],
    this.lastNotification,
    this.isConnected = false,
  });

  SocketState copyWith({
    List<Request>? requests,
    List<Request>? pendingRequests,
    String? lastNotification,
    bool? isConnected,
  }) {
    return SocketState(
      requests: requests ?? this.requests,
      pendingRequests: pendingRequests ?? this.pendingRequests,
      lastNotification: lastNotification,
      isConnected: isConnected ?? this.isConnected,
    );
  }

  @override
  List<Object?> get props => [
    requests,
    pendingRequests,
    lastNotification,
    isConnected,
  ];
}
