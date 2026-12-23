import 'package:material_ui/material_ui.dart';

import '../../../core/app_theme.dart';
import '../../../models/author_model.dart';
import '../../../services/services.dart';
import '../../profile/profile_screen.dart';

class FollowListScreen extends StatefulWidget {
  final String userId;
  final bool showFollowers;
  final String? currentUserId;

  const FollowListScreen({
    super.key,
    required this.userId,
    required this.showFollowers,
    this.currentUserId,
  });

  @override
  State<FollowListScreen> createState() => _FollowListScreenState();
}

class _FollowListScreenState extends State<FollowListScreen> {
  bool _loading = true;
  String? _error;
  List<AuthorModel> _users = const [];

  String get _title => widget.showFollowers ? 'Abonnés' : 'Abonnements';

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = widget.showFollowers
          ? await Services.social.getFollowers(widget.userId)
          : await Services.social.getFollowing(widget.userId);
      if (!mounted) return;
      setState(() {
        _users = list;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_title)),
      body: RefreshIndicator(onRefresh: _loadUsers, child: _buildBody()),
    );
  }

  Widget _buildBody() {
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
          ElevatedButton(onPressed: _loadUsers, child: const Text('Réessayer')),
        ],
      );
    }
    if (_users.isEmpty) {
      return ListView(
        children: [
          const SizedBox(height: 64),
          Center(
            child: Text(
              widget.showFollowers
                  ? 'Aucun abonné pour le moment.'
                  : 'Aucun abonnement pour le moment.',
            ),
          ),
        ],
      );
    }

    return ListView.separated(
      itemCount: _users.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final user = _users[index];
        final initial = user.username.isNotEmpty
            ? user.username[0].toUpperCase()
            : '?';

        return ListTile(
          leading: CircleAvatar(
            backgroundColor: AppTheme.primary,
            foregroundColor: Colors.white,
            backgroundImage: user.photoUrl.isNotEmpty
                ? NetworkImage(user.photoUrl)
                : null,
            onBackgroundImageError: user.photoUrl.isNotEmpty ? (_, _) {} : null,
            child: Text(initial),
          ),
          title: Text('@${user.username}'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ProfileScreen(
                  userId: user.id,
                  currentUserId: widget.currentUserId,
                ),
              ),
            );
          },
        );
      },
    );
  }
}
