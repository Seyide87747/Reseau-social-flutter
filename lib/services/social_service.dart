import '../models/author_model.dart';
import '../models/comment_model.dart';
import '../models/profile_model.dart';

abstract class SocialService {
  Future<List<CommentModel>> getComments(String postId);
  Future<CommentModel> addComment(String postId, String text);
  Future<void> deleteComment(String commentId);
  Future<void> follow(String userId);
  Future<void> unfollow(String userId);
  Future<List<AuthorModel>> getFollowers(String userId);
  Future<List<AuthorModel>> getFollowing(String userId);
  Future<List<AuthorModel>> searchUsers(String query);
  Future<ProfileModel> getProfile(String userId);
}

class FakeSocialService implements SocialService {
  static const _users = [
    AuthorModel(id: '1', username: 'loic'),
    AuthorModel(id: '2', username: 'joshua'),
    AuthorModel(id: '3', username: 'enoch'),
    AuthorModel(id: '4', username: 'ezechiel'),
  ];

  final List<CommentModel> _comments = [];
  final Set<String> _followingIds = {};

  @override
  Future<List<CommentModel>> getComments(String postId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _comments.where((c) => c.postId == postId).toList();
  }

  @override
  Future<CommentModel> addComment(String postId, String text) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final comment = CommentModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      postId: postId,
      text: text,
      createdAt: DateTime.now(),
      author: _users.first,
    );
    _comments.add(comment);
    return comment;
  }

  @override
  Future<void> deleteComment(String commentId) async {
    _comments.removeWhere((c) => c.id == commentId);
  }

  @override
  Future<void> follow(String userId) async {
    _followingIds.add(userId);
  }

  @override
  Future<void> unfollow(String userId) async {
    _followingIds.remove(userId);
  }

  @override
  Future<List<AuthorModel>> getFollowers(String userId) async => _users;

  @override
  Future<List<AuthorModel>> getFollowing(String userId) async => _users;

  @override
  Future<List<AuthorModel>> searchUsers(String query) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final q = query.toLowerCase();
    return _users.where((u) => u.username.contains(q)).toList();
  }

  @override
  Future<ProfileModel> getProfile(String userId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final u = _users.firstWhere(
      (u) => u.id == userId,
      orElse: () => _users.first,
    );
    final isFollowing = _followingIds.contains(u.id);
    return ProfileModel(
      id: u.id,
      username: u.username,
      bio: 'Profil de test',
      followersCount: 12 + (isFollowing ? 1 : 0),
      followingCount: 8,
      postsCount: 3,
      isFollowing: isFollowing,
      isMe: u.id == '1',
    );
  }
}
