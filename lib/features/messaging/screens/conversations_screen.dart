import 'package:material_ui/material_ui.dart';

import '../../../core/app_theme.dart';
import '../../../models/message_model.dart';
import '../../../services/services.dart';
import 'chat_screen.dart';

class ConversationsScreen extends StatefulWidget {
  final String? currentUserId;

  const ConversationsScreen({super.key, this.currentUserId});

  @override
  State<ConversationsScreen> createState() => _ConversationsScreenState();
}

class _ConversationsScreenState extends State<ConversationsScreen> {
  bool _loading = true;
  String? _error;
  List<ConversationModel> _conversations = const [];

  @override
  void initState() {
    super.initState();
    _loadConversations();
  }

  Future<void> _loadConversations() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await Services.messages.getConversations();
      if (!mounted) return;
      setState(() {
        _conversations = data;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Impossible de charger les conversations.';
        _loading = false;
      });
    }
  }

  String _formatTime(DateTime date) {
    final h = date.hour.toString().padLeft(2, '0');
    final m = date.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Messages')),
      body: RefreshIndicator(
        onRefresh: _loadConversations,
        child: _buildBody(context),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.padding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _loadConversations,
                child: const Text('Réessayer'),
              ),
            ],
          ),
        ),
      );
    }
    if (_conversations.isEmpty) {
      return const Center(child: Text('Aucune conversation pour le moment.'));
    }

    return ListView.separated(
      itemCount: _conversations.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final conv = _conversations[index];
        final username = conv.user.username;
        final initial = username.isNotEmpty ? username[0].toUpperCase() : '?';

        return ListTile(
          leading: CircleAvatar(
            backgroundColor: AppTheme.primary,
            foregroundColor: Colors.white,
            child: Text(initial),
          ),
          title: Text(username),
          subtitle: Text(
            conv.lastMessage,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Text(
            _formatTime(conv.lastMessageAt),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          onTap: () async {
            await Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ChatScreen(
                  userId: conv.user.id,
                  username: username,
                  currentUserId: widget.currentUserId ?? '1',
                ),
              ),
            );
            if (!mounted) return;
            _loadConversations();
          },
        );
      },
    );
  }
}
