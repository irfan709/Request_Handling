import 'package:request_handling/models/request.dart';

class RequestState {
  final bool isLoading;
  final bool isLoaded;
  final String? error;
  final List<Request> requests;

  RequestState({
    required this.isLoading,
    required this.isLoaded,
    this.error,
    required this.requests,
  });

  factory RequestState.initial() {
    return RequestState(
      isLoading: false,
      isLoaded: false,
      error: null,
      requests: [],
    );
  }

  RequestState copyWith({
    bool? isLoading,
    bool? isLoaded,
    String? error,
    List<Request>? requests,
  }) {
    return RequestState(
      isLoading: isLoading ?? this.isLoading,
      isLoaded: isLoaded ?? this.isLoaded,
      error: error,
      requests: requests ?? this.requests,
    );
  }
}
