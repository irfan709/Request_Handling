class AuthState {
  final bool isLoading;
  final bool isLoaded;
  final String? error;
  final String? role;

  AuthState({
    required this.isLoading,
    required this.isLoaded,
    this.error,
    this.role,
  });

  factory AuthState.initial() {
    return AuthState(
      isLoading: false,
      isLoaded: false,
      error: null,
      role: null,
    );
  }

  AuthState copyWith({
    bool? isLoading,
    bool? isLoaded,
    String? error,
    String? role,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      isLoaded: isLoaded ?? this.isLoaded,
      error: error,
      role: role ?? this.role,
    );
  }
}
