import 'package:material_ui/material_ui.dart';

import '../../../core/app_theme.dart';
import '../../../models/post_model.dart';
import '../../../services/services.dart';
import '../../messaging/screens/notifications_screen.dart';
import '../../profile/profile_screen.dart';
import '../../social/screens/comments_screen.dart';
import '../widgets/post_card.dart';
import 'create_post_screen.dart';

class FeedScreen extends StatefulWidget {
  final String currentUserId;

  const FeedScreen({super.key, required this.currentUserId});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = true;
  int _page = 1;
  int _unreadNotifications = 0;
  String? _error;
  List<PostModel> _posts = const [];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _refreshFeed();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !_loading &&
        !_loadingMore &&
        _hasMore) {
      _loadMore();
    }
  }

  Future<void> _refreshFeed() async {
    setState(() {
      _loading = true;
      _error = null;
      _page = 1;
      _hasMore = true;
    });
    try {
      final items = await Services.posts.getFeed(page: 1);
      if (!mounted) return;
      setState(() {
        _posts = items;
        _hasMore = items.length >= 20;
        _loading = false;
      });
      await _loadUnreadCount();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '$e';
        _loading = false;
      });
    }
  }

  Future<void> _loadUnreadCount() async {
    try {
      final notifications = await Services.messages.getNotifications();
      if (!mounted) return;
      setState(() {
        _unreadNotifications = notifications.where((n) => !n.read).length;
      });
    } catch (_) {
      // Silencieux : le badge n'est pas bloquant pour le fil.
    }
  }

  Future<void> _openNotifications() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const NotificationsScreen()),
    );
    await _loadUnreadCount();
  }

  Future<void> _loadMore() async {
    setState(() => _loadingMore = true);
    final nextPage = _page + 1;
    try {
      final more = await Services.posts.getFeed(page: nextPage);
      if (!mounted) return;
      setState(() {
        _posts = [..._posts, ...more];
        _page = nextPage;
        _hasMore = more.length >= 20;
        _loadingMore = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingMore = false);
    }
  }

  Future<void> _openCreatePost() async {
    final created = await Navigator.of(context).push<PostModel>(
      MaterialPageRoute(builder: (_) => const CreatePostScreen()),
    );
    if (created == null || !mounted) return;
    setState(() {
      _posts = [created, ..._posts];
    });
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
    final added = await Navigator.of(context).push<int>(
      MaterialPageRoute(
        builder: (_) =>
            CommentsScreen(post: post, currentUserId: widget.currentUserId),
      ),
    );
    if (added == null || added == 0 || !mounted) return;
    setState(() {
      _posts = _posts
          .map(
            (p) => p.id == post.id
                ? p.copyWith(commentsCount: p.commentsCount + added)
                : p,
          )
          .toList();
    });
  }

  Future<void> _confirmDelete(PostModel post) async {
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
      if (!mounted) return;
      setState(() {
        _posts = _posts.where((p) => p.id != post.id).toList();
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Accueil'),
        actions: [
          IconButton(
            icon: Badge(
              isLabelVisible: _unreadNotifications > 0,
              label: Text('$_unreadNotifications'),
              child: const Icon(Icons.notifications_outlined),
            ),
            tooltip: 'Notifications',
            onPressed: _openNotifications,
          ),
        ],
      ),
      body: RefreshIndicator(onRefresh: _refreshFeed, child: _buildBody()),
      floatingActionButton: FloatingActionButton(
        onPressed: _openCreatePost,
        tooltip: 'Nouvelle publication',
        child: const Icon(Icons.add),
      ),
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
          ElevatedButton(
            onPressed: _refreshFeed,
            child: const Text('Réessayer'),
          ),
        ],
      );
    }
    if (_posts.isEmpty) {
      return ListView(
        children: const [
          SizedBox(height: 64),
          Center(child: Text('Aucune publication pour le moment.')),
        ],
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: _posts.length + (_loadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == _posts.length) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final post = _posts[index];
        return PostCard(
          post: post,
          isOwner: post.author.id == widget.currentUserId,
          onToggleLike: () => _toggleLike(post),
          onOpenComments: () => _openComments(post),
          onOpenAuthorProfile: () => _openProfile(post.author.id),
          onDelete: () => _confirmDelete(post),
        );
      },
    );
  }
}
