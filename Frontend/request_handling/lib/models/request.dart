import 'items.dart';

class Request {
  String? id;
  String user;
  List<Items> items;
  String? status;
  DateTime createdAt;

  Request({
    this.id,
    required this.user,
    required this.items,
    this.status = 'Pending',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory Request.fromMap(Map<String, dynamic> map) {
    return Request(
      id: map['_id'],
      user: map['user'],
      items: map['items'] != null
          ? List<Items>.from(map['items'].map((item) => Items.fromMap(item)))
          : [],
      status: map['status'] ?? 'Pending',
      createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) '_id': id,
      'user': user,
      'items': items.map((item) => item.toMap()).toList(),
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}