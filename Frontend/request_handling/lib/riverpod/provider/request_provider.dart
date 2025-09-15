import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:request_handling/models/items.dart';
import 'package:request_handling/models/request.dart';
import 'package:request_handling/riverpod/state/requests_state.dart';
import 'package:request_handling/services/request_service.dart';

class RequestProvider extends StateNotifier<RequestState> {
  final RequestService _service;

  RequestProvider(this._service) : super(RequestState.initial());

  Future<Request?> createRequest(List<Items> items, String token) async {
    state = state.copyWith(isLoading: true, isLoaded: false, error: null);

    try {
      final newRequest = await _service.createRequest(items, token);
      state = state.copyWith(isLoading: false, isLoaded: true, error: null);
      return newRequest;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        isLoaded: false,
        error: e.toString(),
      );
      return null;
    }
  }

  Future<List<Request>> getUserRequests(String token) async {
    state = state.copyWith(isLoading: true, isLoaded: false, error: null);

    try {
      final requests = await _service.getUserRequests(token);
      state = state.copyWith(
        isLoading: false,
        isLoaded: true,
        requests: requests,
      );
      return requests;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        isLoaded: false,
        error: e.toString(),
        requests: [],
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

  void clearRequestState() {
    state = RequestState.initial();
  }
}

final requestServiceProvider = Provider((ref) => RequestService());

final requestProvider = StateNotifierProvider<RequestProvider, RequestState>((
  ref,
) {
  final service = ref.read(requestServiceProvider);
  return RequestProvider(service);
});

final userRequestAsync = FutureProvider.family<List<Request>, String>((
  ref,
  token,
) {
  return ref.read(requestProvider.notifier).getUserRequests(token);
});
