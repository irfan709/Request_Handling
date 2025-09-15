class User {
  String? id;
  String? username;
  String email;
  String password;
  String? role;
  DateTime createdAt;

  User({
    this.id,
    this.username,
    required this.email,
    required this.password,
    this.role = 'end user',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['_id'],
      username: map['username'],
      email: map['email'],
      password: map['password'],
      role: map['role'] ?? 'end user',
      createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) '_id': id,
      if (username != null) 'username': username,
      'email': email,
      'password': password,
      'role': role,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
