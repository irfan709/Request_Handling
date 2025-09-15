import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:request_handling/models/request.dart';
import 'package:request_handling/riverpod/state/receiver_state.dart';
import 'package:request_handling/services/receiver_service.dart';

class ReceiverProvider extends StateNotifier<ReceiverState> {
  final ReceiverService _service;

  ReceiverProvider(this._service) : super(ReceiverState.initial());

  Future<List<Request>> getPendingRequests(String token) async {
    state = state.copyWith(isLoading: true, isLoaded: false, error: null);

    try {
      final requests = await _service.getPendingRequests(token);
      state = state.copyWith(
        isLoading: false,
        isLoaded: true,
        requests: requests,
        error: null,
      );
      return requests;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        isLoaded: false,
        error: e.toString(),
      );
      return [];
    }
  }

  Future<Request?> getRequestById(String id, String token) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final request = await _service.getRequestById(id, token);
      state = state.copyWith(isLoading: false, isLoaded: true, error: null);
      return request;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        isLoaded: false,
        error: e.toString(),
      );
      return null;
    }
  }

  Future<Request?> confirmRequestItems(
    String requestId,
    List<Map<String, dynamic>> updatedItems,
    String token,
  ) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final updatedRequest = await _service.confirmRequestItems(
        requestId,
        updatedItems,
        token,
      );

      state = state.copyWith(isLoading: false, isLoaded: true, error: null);
      return updatedRequest;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        isLoaded: false,
        error: e.toString(),
      );
      return null;
    }
  }

  void clearReceiverState() {
    state = ReceiverState.initial();
  }
}

final receiverServiceProvider = Provider((ref) => ReceiverService());

final receiverProvider = StateNotifierProvider<ReceiverProvider, ReceiverState>(
  (ref) {
    final service = ref.read(receiverServiceProvider);
    return ReceiverProvider(service);
  },
);

final pendingRequestsProvider = FutureProvider.family<List<Request>, String>((
  ref,
  token,
) {
  return ref.read(receiverProvider.notifier).getPendingRequests(token);
});
