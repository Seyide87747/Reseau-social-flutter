import 'author_model.dart';

class MessageModel {
  final String id;
  final String senderId;
  final String text;
  final DateTime createdAt;

  const MessageModel({
    required this.id,
    required this.senderId,
    required this.text,
    required this.createdAt,
  });

  factory MessageModel.fromMap(Map<String, dynamic> map) {
    return MessageModel(
      id: map['id'].toString(),
      senderId: map['senderId'].toString(),
      text: map['text'] ?? '',
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
    );
  }
}

class ConversationModel {
  final AuthorModel user;
  final String lastMessage;
  final DateTime lastMessageAt;

  const ConversationModel({
    required this.user,
    required this.lastMessage,
    required this.lastMessageAt,
  });

  factory ConversationModel.fromMap(Map<String, dynamic> map) {
    return ConversationModel(
      user: AuthorModel.fromMap(map['user']),
      lastMessage: map['lastMessage'] ?? '',
      lastMessageAt: DateTime.fromMillisecondsSinceEpoch(
        map['lastMessageAt'] ?? 0,
      ),
    );
  }
}
