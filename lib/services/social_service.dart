import '../models/author_model.dart';
import '../models/comment_model.dart';

abstract class SocialService {
  Future<List<CommentModel>> getComments(String postId);
  Future<CommentModel> addComment(String postId, String text);
  Future<void> follow(String userId);
  Future<void> unfollow(String userId);
  Future<List<AuthorModel>> getFollowers(String userId);
  Future<List<AuthorModel>> getFollowing(String userId);
  Future<List<AuthorModel>> searchUsers(String query);
}

class FakeSocialService implements SocialService {
  static const _users = [
    AuthorModel(id: '1', username: 'loic'),
    AuthorModel(id: '2', username: 'joshua'),
    AuthorModel(id: '3', username: 'enoch'),
    AuthorModel(id: '4', username: 'ezechiel'),
  ];

  final List<CommentModel> _comments = [];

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
  Future<void> follow(String userId) async {}

  @override
  Future<void> unfollow(String userId) async {}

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
}
