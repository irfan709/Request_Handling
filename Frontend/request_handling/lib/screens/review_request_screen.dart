import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:request_handling/models/request.dart';
import 'package:request_handling/riverpod/provider/receiver_provider.dart';

import '../utils/app_utils.dart';

class ReviewRequestScreen extends ConsumerStatefulWidget {
  final Request request;

  const ReviewRequestScreen({super.key, required this.request});

  @override
  ConsumerState<ReviewRequestScreen> createState() =>
      _ReviewRequestScreenState();
}

class _ReviewRequestScreenState extends ConsumerState<ReviewRequestScreen> {
  final Map<int, String> itemStatuses = {};

  @override
  Widget build(BuildContext context) {
    final requestItems = widget.request.items;

    return Scaffold(
      appBar: AppBar(title: const Text("Requested Items")),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: requestItems.length,
        itemBuilder: (context, index) {
          final item = requestItems[index];
          final currentStatus = itemStatuses[index] ?? item.status ?? 'Pending';

          return Card(
            margin: const EdgeInsets.symmetric(vertical: 6),
            child: ListTile(
              title: Text(item.name ?? 'Unnamed'),
              subtitle: Text("Current Status: ${item.status ?? 'Pending'}"),
              trailing: DropdownButton<String>(
                value: currentStatus,
                items: ['Pending', 'Available', 'Not Available', 'Reassigned']
                    .map(
                      (status) =>
                          DropdownMenuItem(value: status, child: Text(status)),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      itemStatuses[index] = value;
                    });
                  }
                },
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: ElevatedButton(
        onPressed: () async {
          final token = await AppUtils.getToken();

          if (token == null || token.isEmpty) {
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Authorization token missing")),
            );
            return;
          }

          final updatedItems = widget.request.items.asMap().entries.map((
            entry,
          ) {
            final index = entry.key;
            final item = entry.value;
            return {
              'id': item.id,
              'status': itemStatuses[index] ?? item.status ?? 'Pending',
            };
          }).toList();

          try {
            await ref
                .read(receiverProvider.notifier)
                .confirmRequestItems(
                  widget.request.id ?? '',
                  updatedItems,
                  token,
                );

            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Statuses updated successfully")),
            );

            Navigator.pop(context);
          } catch (e) {
            if (!context.mounted) return;
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text("Error: ${e.toString()}")));
          }
        },
        child: Text("Update status"),
      ),
    );
  }
}
