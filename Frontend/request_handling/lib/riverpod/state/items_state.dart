import 'package:request_handling/models/items.dart';

class ItemsState {
  final bool isLoading;
  final bool isLoaded;
  final String? error;
  final List<Items> items;

  ItemsState({
    required this.isLoading,
    required this.isLoaded,
    required this.error,
    required this.items,
  });

  factory ItemsState.initial() {
    return ItemsState(
      isLoading: false,
      isLoaded: false,
      error: null,
      items: [],
    );
  }

  ItemsState copyWith({
    bool? isLoading,
    bool? isLoaded,
    String? error,
    List<Items>? items,
  }) {
    return ItemsState(
      isLoading: isLoading ?? this.isLoading,
      isLoaded: isLoaded ?? this.isLoaded,
      error: error ?? this.error,
      items: items ?? [],
    );
  }
}
