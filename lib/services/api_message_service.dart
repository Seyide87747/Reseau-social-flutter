import '../models/message_model.dart';
import '../models/notification_model.dart';
import 'api_client.dart';
import 'message_service.dart';

class ApiMessageService implements MessageService {
  final ApiClient _api = ApiClient.instance;

  List<dynamic> _list(dynamic body) =>
      (body as Map<String, dynamic>)['data'] as List<dynamic>;

  @override
  Future<List<ConversationModel>> getConversations() async {
    final body = await _api.get('/conversations');
    return _list(body)
        .map((e) => ConversationModel.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<MessageModel>> getMessages(String userId) async {
    final body = await _api.get('/messages/$userId');
    return _list(body)
        .map((e) => MessageModel.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<MessageModel> sendMessage(String userId, String text) async {
    final body = await _api.post(
      '/messages/$userId',
      body: {'text': text},
    ) as Map<String, dynamic>;
    return MessageModel.fromMap(body['data'] as Map<String, dynamic>);
  }

  @override
  Future<List<NotificationModel>> getNotifications() async {
    final body = await _api.get('/notifications');
    return _list(body)
        .map((e) => NotificationModel.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> markNotificationRead(String notificationId) async {
    await _api.post('/notifications/$notificationId/read');
  }
}
