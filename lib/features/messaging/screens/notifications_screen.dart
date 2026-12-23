import 'package:material_ui/material_ui.dart';

import '../../../core/app_theme.dart';
import '../../../models/notification_model.dart';
import '../../../services/services.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _loading = true;
  List<NotificationModel> _notifications = const [];

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() => _loading = true);
    try {
      final list = await Services.messages.getNotifications();
      if (!mounted) return;
      setState(() {
        _notifications = list;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Future<void> _markAsRead(NotificationModel notif) async {
    try {
      await Services.messages.markNotificationRead(notif.id);
      if (!mounted) return;
      await _loadNotifications();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible de marquer comme lue.')),
      );
    }
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'like':
        return Icons.favorite;
      case 'comment':
        return Icons.comment;
      case 'follow':
        return Icons.person_add;
      case 'message':
        return Icons.mail;
      default:
        return Icons.notifications;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: RefreshIndicator(
        onRefresh: _loadNotifications,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _notifications.isEmpty
            ? const Center(child: Text('Aucune notification.'))
            : ListView.builder(
                itemCount: _notifications.length,
                itemBuilder: (context, index) {
                  final notif = _notifications[index];
                  return ListTile(
                    leading: Icon(
                      _iconForType(notif.type),
                      color: AppTheme.primary,
                    ),
                    title: Text(notif.text),
                    tileColor: notif.read
                        ? null
                        : AppTheme.primary.withValues(alpha: 0.08),
                    trailing: notif.read
                        ? const Icon(Icons.check, size: 18)
                        : const Text('Non lue'),
                    onTap: notif.read ? null : () => _markAsRead(notif),
                  );
                },
              ),
      ),
    );
  }
}
