import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:request_handling/models/items.dart';
import 'package:request_handling/riverpod/provider/item_provider.dart';
import 'package:request_handling/riverpod/provider/request_provider.dart';
import 'package:request_handling/utils/app_utils.dart';

class UserRequestScreen extends ConsumerStatefulWidget {
  const UserRequestScreen({super.key});

  @override
  ConsumerState<UserRequestScreen> createState() => _UserRequestScreenState();
}

class _UserRequestScreenState extends ConsumerState<UserRequestScreen> {
  final Map<String, bool> checkedItems = {};
  final List<Items> requestedItems = [];

  @override
  Widget build(BuildContext context) {
    final itemsAsyncValue = ref.watch(itemsAsync);

    return Scaffold(
      appBar: AppBar(title: const Text("New Request")),
      body: itemsAsyncValue.when(
        data: (items) {
          if (items.isEmpty) {
            return const Center(child: Text("Items list is empty"));
          }

          for (var item in items) {
            final id = item.id ?? '';
            if (!checkedItems.containsKey(id)) {
              checkedItems[id] = false;
            }
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final itemId = item.id ?? '';
              final isChecked = checkedItems[itemId] ?? false;

              return CheckboxListTile(
                title: Text(item.name ?? ''),
                value: isChecked,
                onChanged: (value) {
                  setState(() {
                    checkedItems[itemId] = value ?? false;

                    if (value == true) {
                      if (!requestedItems.contains(item)) {
                        requestedItems.add(item);
                      }
                    } else {
                      requestedItems.removeWhere((i) => i.id == item.id);
                    }
                  });
                },
              );
            },
          );
        },
        error: (error, _) => Center(child: Text("Error: $error")),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(12.0),
        child: ElevatedButton(
          onPressed: () async {
            if (requestedItems.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Please select at least one item"),
                ),
              );
              return;
            }

            final token = await AppUtils.getToken();

            if (token != null && token.isNotEmpty) {
              final result = await ref
                  .read(requestProvider.notifier)
                  .createRequest(requestedItems, token);

              if (result != null && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Request created successfully")),
                );
                Navigator.pop(context);
              } else {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Failed to create request")),
                );
              }
            } else {
              if (!context.mounted) return;
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text("Invalid token")));
            }
          },
          child: const Text("Request Items"),
        ),
      ),
    );
  }
}
