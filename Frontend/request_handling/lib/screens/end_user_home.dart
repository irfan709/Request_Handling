import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:request_handling/riverpod/provider/request_provider.dart';
import 'package:request_handling/riverpod/provider/socket_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../riverpod/provider/auth_provider.dart';

class EndUserHome extends ConsumerStatefulWidget {
  const EndUserHome({super.key});

  @override
  ConsumerState<EndUserHome> createState() => _EndUserHomeState();
}

class _EndUserHomeState extends ConsumerState<EndUserHome> {
  bool _socketInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeSocket();
    });
  }

  Future<void> _initializeSocket() async {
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
        debugPrint('Socket initialized for user: $userId');
      } else {
        debugPrint('User ID not found in SharedPreferences');
      }
    } catch (e) {
      debugPrint('Error initializing socket: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokenAsync = ref.watch(tokenProvider);
    final socketState = ref.watch(realtimeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Requests"),
        actions: [
          PopupMenuButton<String>(
            icon: Icon(
              Icons.circle,
              color: socketState.isConnected ? Colors.green : Colors.red,
              size: 16,
            ),
            onSelected: (value) {
              switch (value) {
                case 'reconnect':
                  ref.read(realtimeProvider.notifier).reconnect();
                  break;
                case 'check_status':
                  ref.read(realtimeProvider.notifier).checkConnectionStatus();
                  break;
                case 'test_latency':
                  ref.read(realtimeProvider.notifier).testLatency();
                  break;
                case 'connection_info':
                  _showConnectionInfo();
                  break;
              }
            },
            itemBuilder: (BuildContext context) => [
              PopupMenuItem(value: 'reconnect', child: Text('Reconnect')),
              PopupMenuItem(value: 'check_status', child: Text('Check Status')),
              PopupMenuItem(value: 'test_latency', child: Text('Test Latency')),
              PopupMenuItem(
                value: 'connection_info',
                child: Text('Connection Info'),
              ),
            ],
          ),
        ],
      ),
      body: tokenAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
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
                  backgroundColor: Colors.blue,
                  duration: const Duration(seconds: 3),
                  action: SnackBarAction(
                    label: 'Dismiss',
                    onPressed: () {
                      ref.read(realtimeProvider.notifier).clearNotification();
                    },
                  ),
                ),
              );
              Future.delayed(const Duration(seconds: 3), () {
                ref.read(realtimeProvider.notifier).clearNotification();
              });
            });
          }

          final userRequests = ref.watch(userRequestAsync(token));

          return userRequests.when(
            data: (apiRequests) {
              final allRequests = [
                ...socketState.requests,
                ...apiRequests.where(
                  (apiRequest) => !socketState.requests.any(
                    (socketRequest) => socketRequest.id == apiRequest.id,
                  ),
                ),
              ];

              if (allRequests.isEmpty) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inbox_outlined, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text("Nothing requested yet"),
                      SizedBox(height: 8),
                      Text(
                        "Real-time updates are active",
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () async {
                  final _ = ref.refresh(userRequestAsync(token));
                },
                child: ListView.builder(
                  itemCount: allRequests.length,
                  itemBuilder: (context, index) {
                    final request = allRequests[index];
                    final isFromSocket = socketState.requests.any(
                      (r) => r.id == request.id,
                    );

                    return Card(
                      margin: const EdgeInsets.all(8.0),
                      elevation: isFromSocket ? 4 : 2,
                      color: isFromSocket ? Colors.blue.shade50 : null,
                      child: ListTile(
                        leading: Icon(
                          _getStatusIcon(request.status ?? 'pending'),
                          color: _getStatusColor(request.status ?? 'pending'),
                        ),
                        title: Text("Request ID: ${request.id}"),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              DateFormat(
                                'dd/MM/yyyy – HH:mm',
                              ).format(request.createdAt),
                            ),
                            if (isFromSocket)
                              const Text(
                                "• Live Update",
                                style: TextStyle(
                                  color: Colors.blue,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                          ],
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusColor(request.status ?? 'pending'),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            request.status ?? 'Pending',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            "/requestDetails",
                            arguments: request,
                          );
                        },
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
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, "/createRequest");
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showConnectionInfo() {
    final connectionInfo = ref
        .read(realtimeProvider.notifier)
        .getConnectionInfo();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Connection Info'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Connected: ${connectionInfo['isConnected']}'),
            Text('User ID: ${connectionInfo['currentUserId'] ?? 'None'}'),
            Text('Socket ID: ${connectionInfo['socketId'] ?? 'None'}'),
            Text('Transport: ${connectionInfo['transport'] ?? 'None'}'),
            Text('Has Socket: ${connectionInfo['hasSocket']}'),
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

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return Icons.check_circle;
      case 'partially fulfilled':
        return Icons.warning;
      case 'pending':
        return Icons.pending;
      default:
        return Icons.help_outline;
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return Colors.green;
      case 'partially fulfilled':
        return Colors.orange;
      case 'pending':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }
}
