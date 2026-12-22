class NotificationModel {
  final String id;
  final String type; // like, comment, follow, message
  final String text;
  final bool read;
  final DateTime createdAt;

  const NotificationModel({
    required this.id,
    required this.type,
    required this.text,
    this.read = false,
    required this.createdAt,
  });

  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    return NotificationModel(
      id: map['id'].toString(),
      type: map['type'] ?? '',
      text: map['text'] ?? '',
      read: map['read'] ?? false,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
    );
  }

  NotificationModel copyWith({bool? read}) {
    return NotificationModel(
      id: id,
      type: type,
      text: text,
      read: read ?? this.read,
      createdAt: createdAt,
    );
  }
}
