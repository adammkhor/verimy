// lib/models/group_model.dart

class Group {
  final String id;
  final String name;
  final String createdBy;

  Group({required this.id, required this.name, required this.createdBy});

  factory Group.fromJson(Map<String, dynamic> json) {
    return Group(
      id: json['id'],
      name: json['name'],
      createdBy: json['created_by'],
    );
  }
}
