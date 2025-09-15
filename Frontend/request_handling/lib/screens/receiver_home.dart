import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:request_handling/riverpod/provider/auth_provider.dart';
import 'package:request_handling/riverpod/provider/receiver_provider.dart';
import 'package:request_handling/riverpod/provider/socket_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReceiverHome extends ConsumerStatefulWidget {
  const ReceiverHome({super.key});

  @override
  ConsumerState<ReceiverHome> createState() => _ReceiverHomeState();
}

class _ReceiverHomeState extends ConsumerState<ReceiverHome> {
  bool _socketInitialized = false;
  bool _adminRoomJoined = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeAdminSocket();
    });
  }

  Future<void> _initializeAdminSocket() async {
    if (_socketInitialized) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('userId');
      final url = dotenv.env['BASE_URL'];

      if (userId != null) {
        await ref
            .read(realtimeProvider.notifier)
            .initializeSocket(url ?? '', userId);
        _socketInitialized = true;
        await Future.delayed(const Duration(milliseconds: 500));

        if (mounted && !_adminRoomJoined) {
          ref.read(realtimeProvider.notifier).joinAdminRoom();
          _adminRoomJoined = true;
          debugPrint('Admin room joined successfully');
        }
      } else {
        debugPrint('User ID not found for admin');
      }
    } catch (e) {
      debugPrint('Error initializing admin socket: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokenAsync = ref.watch(tokenProvider);
    final socketState = ref.watch(realtimeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Assigned Requests"),
        backgroundColor: Colors.red[700],
        actions: [
          Container(
            padding: const EdgeInsets.all(8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: () => _showAdminConnectionInfo(),
                  child: Icon(
                    Icons.circle,
                    color: socketState.isConnected ? Colors.green : Colors.red,
                    size: 12,
                  ),
                ),
                const SizedBox(width: 4),
                if (socketState.pendingRequests.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${socketState.pendingRequests.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, color: Colors.white),
                  onSelected: (value) {
                    switch (value) {
                      case 'rejoin_admin':
                        ref.read(realtimeProvider.notifier).joinAdminRoom();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Rejoined admin room')),
                        );
                        break;
                      case 'reconnect':
                        ref.read(realtimeProvider.notifier).reconnect();
                        break;
                      case 'test_latency':
                        ref.read(realtimeProvider.notifier).testLatency();
                        break;
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'rejoin_admin',
                      child: Text('Rejoin Admin Room'),
                    ),
                    const PopupMenuItem(
                      value: 'reconnect',
                      child: Text('Reconnect Socket'),
                    ),
                    const PopupMenuItem(
                      value: 'test_latency',
                      child: Text('Test Latency'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      body: tokenAsync.when(
        data: (token) {
          if (token == null || token.isEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text("Token missing")));
            });
            return const Center(child: Text("Authentication required"));
          }

          if (socketState.lastNotification != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(socketState.lastNotification!),
                  backgroundColor: Colors.green,
                  duration: const Duration(seconds: 4),
                  action: SnackBarAction(label: 'View', onPressed: () {}),
                ),
              );
              Future.delayed(const Duration(seconds: 4), () {
                if (mounted) {
                  ref.read(realtimeProvider.notifier).clearNotification();
                }
              });
            });
          }

          final requestsProvider = ref.watch(pendingRequestsProvider(token));

          return requestsProvider.when(
            data: (apiRequests) {
              final allPendingRequests = [
                ...socketState.pendingRequests,
                ...apiRequests.where(
                  (apiRequest) => !socketState.pendingRequests.any(
                    (socketRequest) => socketRequest.id == apiRequest.id,
                  ),
                ),
              ];

              if (allPendingRequests.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.inbox_outlined,
                        size: 64,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        "No pending requests",
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        socketState.isConnected
                            ? "Listening for new requests..."
                            : "Disconnected - trying to reconnect...",
                        style: TextStyle(
                          color: socketState.isConnected
                              ? Colors.green
                              : Colors.red,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () async {
                  final _ = ref.refresh(pendingRequestsProvider(token));
                },
                child: ListView.builder(
                  itemCount: allPendingRequests.length,
                  itemBuilder: (context, index) {
                    final request = allPendingRequests[index];
                    final isFromSocket = socketState.pendingRequests.any(
                      (r) => r.id == request.id,
                    );

                    return Card(
                      margin: const EdgeInsets.all(8),
                      elevation: isFromSocket ? 6 : 3,
                      color: isFromSocket ? Colors.green.shade50 : null,
                      child: ExpansionTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isFromSocket ? Colors.green : Colors.blue,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isFromSocket ? Icons.new_releases : Icons.pending,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                "Request Id: ${request.id}",
                                style: TextStyle(
                                  fontWeight: isFromSocket
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                            if (isFromSocket)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.green,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  "LIVE",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("From: ${request.user}"),
                            Text("Status: ${request.status ?? 'Pending'}"),
                            if (request.items.isNotEmpty)
                              Text("Items: ${request.items.length}"),
                          ],
                        ),
                        children: [
                          if (request.items.isNotEmpty) ...[
                            const Padding(
                              padding: EdgeInsets.all(8.0),
                              child: Text(
                                "Items:",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            ...request.items.map(
                              (item) => ListTile(
                                title: Text(item.name ?? ''),
                                subtitle: Text("Status: ${item.status}"),
                                trailing: _getItemStatusChip(item.status ?? ''),
                              ),
                            ),
                          ],
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                ElevatedButton.icon(
                                  onPressed: () => _viewRequestDetails(request),
                                  icon: const Icon(Icons.visibility),
                                  label: const Text("View Details"),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blue,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                                ElevatedButton.icon(
                                  onPressed: () => _processRequest(request),
                                  icon: const Icon(Icons.edit),
                                  label: const Text("Process"),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.orange,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              );
            },
            error: (error, stackTrace) => Center(child: Text(error.toString())),
            loading: () => const Center(child: CircularProgressIndicator()),
          );
        },
        error: (error, stackTrace) => Center(child: Text(error.toString())),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }

  void _showAdminConnectionInfo() {
    final connectionInfo = ref
        .read(realtimeProvider.notifier)
        .getConnectionInfo();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Admin Connection Info'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Connected: ${connectionInfo['isConnected']}'),
            Text('Admin Room: ${_adminRoomJoined ? 'Joined' : 'Not Joined'}'),
            Text('Socket ID: ${connectionInfo['socketId'] ?? 'None'}'),
            Text(
              'Pending Requests: ${ref.read(realtimeProvider).pendingRequests.length}',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _getItemStatusChip(String status) {
    Color color;
    switch (status.toLowerCase()) {
      case 'available':
        color = Colors.green;
        break;
      case 'not available':
        color = Colors.red;
        break;
      case 'pending':
        color = Colors.orange;
        break;
      default:
        color = Colors.grey;
    }

    return Chip(
      label: Text(
        status,
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
      backgroundColor: color,
    );
  }

  void _viewRequestDetails(dynamic request) {
    Navigator.pushNamed(context, "/reviewRequest", arguments: request);
  }

  void _processRequest(dynamic request) {
    Navigator.pushNamed(context, "/reviewRequest", arguments: request);
  }
}
