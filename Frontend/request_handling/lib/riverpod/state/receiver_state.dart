import 'package:request_handling/models/request.dart';

class ReceiverState {
  final bool isLoading;
  final bool isLoaded;
  final String? error;
  final List<Request> requests;

  ReceiverState({
    required this.isLoading,
    required this.isLoaded,
    this.error,
    required this.requests,
  });

  factory ReceiverState.initial() {
    return ReceiverState(
      isLoading: false,
      isLoaded: false,
      error: null,
      requests: [],
    );
  }

  ReceiverState copyWith({
    bool? isLoading,
    bool? isLoaded,
    String? error,
    List<Request>? requests,
  }) {
    return ReceiverState(
      isLoading: isLoading ?? this.isLoading,
      isLoaded: isLoaded ?? this.isLoaded,
      error: error,
      requests: requests ?? this.requests,
    );
  }
}
