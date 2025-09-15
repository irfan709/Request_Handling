import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:request_handling/models/items.dart';
import 'package:request_handling/riverpod/state/items_state.dart';
import 'package:request_handling/services/items_service.dart';

class ItemProvider extends StateNotifier<ItemsState> {
  final ItemsService service;

  ItemProvider(this.service) : super(ItemsState.initial());

  Future<List<Items>> getItems() async {
    state = state.copyWith(isLoading: true, isLoaded: false, error: null);

    try {
      final fetchedItems = await service.showItems();
      state = state.copyWith(
        isLoading: false,
        isLoaded: true,
        error: null,
        items: fetchedItems,
      );
      return fetchedItems;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        isLoaded: false,
        error: e.toString(),
        items: [],
      );
      return [];
    }
  }
}

final itemServiceProvider = Provider((ref) => ItemsService());

final itemsProvider = StateNotifierProvider<ItemProvider, ItemsState>((ref) {
  final service = ref.read(itemServiceProvider);
  return ItemProvider(service);
});

final itemsAsync = FutureProvider<List<Items>>((ref) {
  return ref.read(itemsProvider.notifier).getItems();
});
