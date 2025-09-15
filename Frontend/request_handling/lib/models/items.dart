class Items {
  String? id;
  String? name;
  String? status;

  Items({this.id, this.name, this.status = "Pending"});

  factory Items.fromMap(Map<String, dynamic> map) {
    return Items(
      id: map['_id'],
      name: map['name'],
      status: map['status'] ?? 'Pending',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) '_id': id,
      if (name != null) 'name': name,
      if (status != null) 'status': status,
    };
  }
}
