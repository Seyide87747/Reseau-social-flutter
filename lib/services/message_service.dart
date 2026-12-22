import '../models/author_model.dart';
import '../models/message_model.dart';
import '../models/notification_model.dart';

abstract class MessageService {
  Future<List<ConversationModel>> getConversations();
  Future<List<MessageModel>> getMessages(String userId);
  Future<MessageModel> sendMessage(String userId, String text);
  Future<List<NotificationModel>> getNotifications();
  Future<void> markNotificationRead(String notificationId);
}

class FakeMessageService implements MessageService {
  final List<MessageModel> _messages = [
    MessageModel(
      id: '1',
      senderId: '2',
      text: 'Salut, ça avance ?',
      createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
    ),
    MessageModel(
      id: '2',
      senderId: '1',
      text: 'Oui, le dépôt est prêt.',
      createdAt: DateTime.now().subtract(const Duration(minutes: 25)),
    ),
  ];

  final List<NotificationModel> _notifications = [
    NotificationModel(
      id: '1',
      type: 'like',
      text: 'joshua a aimé ta publication',
      createdAt: DateTime.now().subtract(const Duration(hours: 1)),
    ),
    NotificationModel(
      id: '2',
      type: 'follow',
      text: 'enoch s\'est abonné à toi',
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
  ];

  @override
  Future<List<ConversationModel>> getConversations() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return [
      ConversationModel(
        user: const AuthorModel(id: '2', username: 'joshua'),
        lastMessage: _messages.last.text,
        lastMessageAt: _messages.last.createdAt,
      ),
    ];
  }

  @override
  Future<List<MessageModel>> getMessages(String userId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.of(_messages);
  }

  @override
  Future<MessageModel> sendMessage(String userId, String text) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final message = MessageModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderId: '1',
      text: text,
      createdAt: DateTime.now(),
    );
    _messages.add(message);
    return message;
  }

  @override
  Future<List<NotificationModel>> getNotifications() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.of(_notifications);
  }

  @override
  Future<void> markNotificationRead(String notificationId) async {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(read: true);
    }
  }
}
