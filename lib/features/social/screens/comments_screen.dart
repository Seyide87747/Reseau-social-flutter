import 'package:material_ui/material_ui.dart';

import '../../../core/app_theme.dart';
import '../../../core/time_format.dart';
import '../../../models/comment_model.dart';
import '../../../models/post_model.dart';
import '../../../services/services.dart';
import '../../profile/profile_screen.dart';

class CommentsScreen extends StatefulWidget {
  final PostModel post;
  final String currentUserId;

  const CommentsScreen({
    super.key,
    required this.post,
    required this.currentUserId,
  });

  @override
  State<CommentsScreen> createState() => _CommentsScreenState();
}

class _CommentsScreenState extends State<CommentsScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _loading = true;
  bool _sending = false;
  String? _error;
  List<CommentModel> _comments = const [];
  int _commentDelta = 0;

  @override
  void initState() {
    super.initState();
    _loadComments();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadComments() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await Services.social.getComments(widget.post.id);
      if (!mounted) return;
      setState(() {
        _comments = items;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '$e';
        _loading = false;
      });
    }
  }

  Future<void> _submitComment() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _sending) return;

    setState(() => _sending = true);
    try {
      final created = await Services.social.addComment(widget.post.id, text);
      if (!mounted) return;
      _controller.clear();
      setState(() {
        _comments = [..._comments, created];
        _commentDelta++;
        _sending = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _sending = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e'), backgroundColor: AppTheme.error),
      );
    }
  }

  Future<void> _confirmDeleteComment(CommentModel comment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le commentaire'),
        content: const Text('Voulez-vous vraiment supprimer ce commentaire ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await Services.social.deleteComment(comment.id);
      if (!mounted) return;
      setState(() {
        _comments = _comments.where((c) => c.id != comment.id).toList();
        _commentDelta--;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e'), backgroundColor: AppTheme.error),
      );
    }
  }

  void _openProfile(String userId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            ProfileScreen(userId: userId, currentUserId: widget.currentUserId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<int>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        Navigator.of(context).pop(_commentDelta);
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Commentaires')),
        body: Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadComments,
                child: _buildList(),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        maxLength: 1000,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _submitComment(),
                        decoration: const InputDecoration(
                          hintText: 'Écrire un commentaire...',
                          counterText: '',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: _sending ? null : _submitComment,
                      tooltip: 'Publier le commentaire',
                      icon: _sending
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.send),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return ListView(
        padding: const EdgeInsets.all(AppTheme.padding),
        children: [
          const SizedBox(height: 48),
          Text('Erreur : $_error', textAlign: TextAlign.center),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _loadComments,
            child: const Text('Réessayer'),
          ),
        ],
      );
    }
    if (_comments.isEmpty) {
      return ListView(
        children: const [
          SizedBox(height: 64),
          Center(child: Text('Aucun commentaire pour le moment.')),
        ],
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: _comments.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final comment = _comments[index];
        final username = comment.author.username;
        final initial = username.isNotEmpty ? username[0].toUpperCase() : '?';

        return ListTile(
          leading: GestureDetector(
            onTap: () => _openProfile(comment.author.id),
            child: CircleAvatar(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
              backgroundImage: comment.author.photoUrl.isNotEmpty
                  ? NetworkImage(comment.author.photoUrl)
                  : null,
              onBackgroundImageError: comment.author.photoUrl.isNotEmpty
                  ? (_, _) {}
                  : null,
              child: Text(initial),
            ),
          ),
          title: Row(
            children: [
              GestureDetector(
                onTap: () => _openProfile(comment.author.id),
                child: Text(
                  '@$username',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                formatRelativeTime(comment.createdAt),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(comment.text),
          ),
          trailing: comment.author.id == widget.currentUserId
              ? IconButton(
                  icon: const Icon(Icons.delete_outline, size: 20),
                  tooltip: 'Supprimer le commentaire',
                  onPressed: () => _confirmDeleteComment(comment),
                )
              : null,
        );
      },
    );
  }
}
