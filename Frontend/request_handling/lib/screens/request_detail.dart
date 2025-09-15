import 'package:flutter/material.dart';
import 'package:request_handling/models/request.dart';

class RequestDetail extends StatelessWidget {
  final Request request;

  const RequestDetail({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Request Details")),
      body: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              title: const Text("Overall Status"),
              trailing: Text(request.status ?? 'N/A'),
            ),
            const SizedBox(height: 15),
            const Text(
              "Items Breakdown",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.black38),
                ),
                child: ListView.builder(
                  itemCount: request.items.length,
                  itemBuilder: (context, index) {
                    final item = request.items[index];
                    return ListTile(
                      title: Text(item.name ?? ''),
                      trailing: Text(item.status ?? ''),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
