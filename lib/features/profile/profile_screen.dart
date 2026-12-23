import 'package:material_ui/material_ui.dart';

import '../../core/app_theme.dart';
import '../../models/post_model.dart';
import '../../models/profile_model.dart';
import '../../services/services.dart';
import '../feed/widgets/post_card.dart';
import '../messaging/screens/chat_screen.dart';
import '../messaging/screens/settings_screen.dart';
import '../social/screens/comments_screen.dart';
import '../social/screens/follow_list_screen.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  final String userId;
  final String? currentUserId;
  final VoidCallback? onLoggedOut;
  final int refreshToken;

  const ProfileScreen({
    super.key,
    required this.userId,
    this.currentUserId,
    this.onLoggedOut,
    this.refreshToken = 0,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  ProfileModel? _profile;
  List<PostModel> _posts = const [];
  bool _loading = true;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  @override
  void didUpdateWidget(covariant ProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshToken != widget.refreshToken ||
        oldWidget.userId != widget.userId) {
      _loadAll();
    }
  }

  Future<void> _loadAll() async {
    setState(() {
      _loading = _profile == null;
      _error = null;
    });
    try {
      final results = await Future.wait([
        Services.social.getProfile(widget.userId),
        Services.posts.getUserPosts(widget.userId),
      ]);
      if (!mounted) return;
      setState(() {
        _profile = results[0] as ProfileModel;
        _posts = results[1] as List<PostModel>;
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

  Future<void> _toggleFollow(ProfileModel p) async {
    setState(() => _busy = true);
    try {
      if (p.isFollowing) {
        await Services.social.unfollow(p.id);
      } else {
        await Services.social.follow(p.id);
      }
      await _loadAll();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _edit(ProfileModel p) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => EditProfileScreen(profile: p)),
    );
    if (saved == true) await _loadAll();
  }

  Future<void> _logout() async {
    await Services.auth.logout();
    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
    widget.onLoggedOut?.call();
  }

  Future<void> _toggleLike(PostModel post) async {
    final index = _posts.indexWhere((p) => p.id == post.id);
    if (index == -1) return;

    final nextLiked = !post.likedByMe;
    final optimistic = post.copyWith(
      likedByMe: nextLiked,
      likesCount: post.likesCount + (nextLiked ? 1 : -1),
    );
    setState(() {
      _posts = [
        for (var i = 0; i < _posts.length; i++)
          if (i == index) optimistic else _posts[i],
      ];
    });
    try {
      if (nextLiked) {
        await Services.posts.likePost(post.id);
      } else {
        await Services.posts.unlikePost(post.id);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _posts = [
          for (var i = 0; i < _posts.length; i++)
            if (i == index) post else _posts[i],
        ];
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e'), backgroundColor: AppTheme.error),
      );
    }
  }

  Future<void> _openComments(PostModel post) async {
    final delta = await Navigator.of(context).push<int>(
      MaterialPageRoute(
        builder: (_) => CommentsScreen(
          post: post,
          currentUserId: widget.currentUserId ?? widget.userId,
        ),
      ),
    );
    if (delta == null || delta == 0 || !mounted) return;
    setState(() {
      _posts = _posts
          .map(
            (p) => p.id == post.id
                ? p.copyWith(commentsCount: p.commentsCount + delta)
                : p,
          )
          .toList();
    });
  }

  Future<void> _confirmDeletePost(PostModel post) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer la publication'),
        content: const Text(
          'Voulez-vous vraiment supprimer cette publication ?',
        ),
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
      await Services.posts.deletePost(post.id);
      await _loadAll();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e'), backgroundColor: AppTheme.error),
      );
    }
  }

  void _openFollowList(String userId, {required bool showFollowers}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FollowListScreen(
          userId: userId,
          showFollowers: showFollowers,
          currentUserId: widget.currentUserId,
        ),
      ),
    );
  }

  void _openChat(ProfileModel p) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ChatScreen(
          userId: p.id,
          username: p.username,
          currentUserId: widget.currentUserId ?? '1',
        ),
      ),
    );
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(onLoggedOut: widget.onLoggedOut),
      ),
    );
  }

  Widget _stat(String label, int value, {VoidCallback? onTap}) {
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Column(
        children: [
          Text('$value', style: Theme.of(context).textTheme.titleLarge),
          Text(label),
        ],
      ),
    );
    if (onTap == null) return content;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: content,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profil')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null || _profile == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profil')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.padding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Erreur : ${_error ?? 'Profil introuvable'}',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _loadAll,
                  child: const Text('Réessayer'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final p = _profile!;
    final effectiveUserId = widget.currentUserId ?? widget.userId;

    return Scaffold(
      appBar: AppBar(
        title: Text('@${p.username}'),
        actions: [
          if (p.isMe)
            IconButton(
              icon: const Icon(Icons.settings_outlined),
              tooltip: 'Paramètres',
              onPressed: _openSettings,
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadAll,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 44,
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    backgroundImage: p.photoUrl.isNotEmpty
                        ? NetworkImage(p.photoUrl)
                        : null,
                    onBackgroundImageError: p.photoUrl.isNotEmpty
                        ? (_, _) {}
                        : null,
                    child: Text(
                      p.username.isEmpty ? '?' : p.username[0].toUpperCase(),
                      style: const TextStyle(fontSize: 32),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    p.username,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    p.bio.isEmpty ? 'Pas encore de bio.' : p.bio,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _stat('Publications', p.postsCount),
                      _stat(
                        'Abonnés',
                        p.followersCount,
                        onTap: () => _openFollowList(p.id, showFollowers: true),
                      ),
                      _stat(
                        'Abonnements',
                        p.followingCount,
                        onTap: () =>
                            _openFollowList(p.id, showFollowers: false),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  if (p.isMe) ...[
                    FilledButton(
                      onPressed: () => _edit(p),
                      child: const Text('Modifier le profil'),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: _logout,
                      child: const Text('Se déconnecter'),
                    ),
                  ] else ...[
                    FilledButton(
                      onPressed: _busy ? null : () => _toggleFollow(p),
                      child: Text(
                        p.isFollowing ? 'Se désabonner' : "S'abonner",
                      ),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => _openChat(p),
                      icon: const Icon(Icons.chat_bubble_outline),
                      label: const Text('Envoyer un message'),
                    ),
                  ],
                ],
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.padding,
                16,
                AppTheme.padding,
                8,
              ),
              child: Text(
                'Publications',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            if (_posts.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(
                  child: Text('Aucune publication pour le moment.'),
                ),
              )
            else
              for (final post in _posts)
                PostCard(
                  post: post,
                  isOwner: post.author.id == effectiveUserId,
                  onToggleLike: () => _toggleLike(post),
                  onOpenComments: () => _openComments(post),
                  onOpenAuthorProfile: () {},
                  onDelete: () => _confirmDeletePost(post),
                ),
          ],
        ),
      ),
    );
  }
}
