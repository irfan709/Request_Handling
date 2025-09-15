import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:request_handling/services/auth_service.dart';
import 'package:request_handling/riverpod/state/auth_state.dart';

import '../../utils/app_utils.dart';

class AuthProvider extends StateNotifier<AuthState> {
  final AuthService service;

  AuthProvider(this.service) : super(AuthState.initial());

  Future<void> registerUser({
    required String username,
    required String email,
    required String password,
    required String role,
  }) async {
    state = state.copyWith(isLoading: true, isLoaded: false, error: null);

    try {
      await service.registerUser(
        username: username,
        email: email,
        password: password,
        role: role,
      );
      state = state.copyWith(isLoading: false, isLoaded: true, error: null);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        isLoaded: false,
        error: e.toString(),
      );
    }
  }

  Future<String> loginUser({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, isLoaded: false, error: null);

    try {
      final role = await service.loginUser(email: email, password: password);
      state = state.copyWith(
        isLoading: false,
        isLoaded: true,
        error: null,
        role: role,
      );
      return role;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        isLoaded: false,
        error: e.toString(),
        role: null,
      );
      throw Exception(e.toString());
    }
  }

  void clearState() {
    state = AuthState.initial();
  }
}

final authService = Provider((ref) => AuthService());

final authProvider = StateNotifierProvider((ref) {
  final service = ref.watch(authService);
  return AuthProvider(service);
});

final tokenProvider = FutureProvider<String?>((ref) async {
  final token = await AppUtils.getToken();
  return token;
});
