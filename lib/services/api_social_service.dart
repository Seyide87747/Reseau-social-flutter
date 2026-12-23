import '../models/author_model.dart';
import '../models/comment_model.dart';
import 'api_client.dart';
import 'social_service.dart';
import '../models/profile_model.dart';

class ApiSocialService implements SocialService {
  final ApiClient _api = ApiClient.instance;

  List<dynamic> _list(dynamic body) =>
      (body as Map<String, dynamic>)['data'] as List<dynamic>;

  @override
  Future<List<CommentModel>> getComments(String postId) async {
    final body = await _api.get('/posts/$postId/comments');
    return _list(body)
        .map((e) => CommentModel.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<CommentModel> addComment(String postId, String text) async {
    final body = await _api.post(
      '/posts/$postId/comments',
      body: {'text': text},
    ) as Map<String, dynamic>;
    return CommentModel.fromMap(body['data'] as Map<String, dynamic>);
  }

  @override
  Future<void> deleteComment(String commentId) async {
    await _api.delete('/comments/$commentId');
  }

  @override
  Future<void> follow(String userId) async {
    await _api.post('/users/$userId/follow');
  }

  @override
  Future<void> unfollow(String userId) async {
    await _api.delete('/users/$userId/follow');
  }

  @override
  Future<List<AuthorModel>> getFollowers(String userId) async {
    final body = await _api.get('/users/$userId/followers');
    return _list(body)
        .map((e) => AuthorModel.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<AuthorModel>> getFollowing(String userId) async {
    final body = await _api.get('/users/$userId/following');
    return _list(body)
        .map((e) => AuthorModel.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<AuthorModel>> searchUsers(String query) async {
    final body = await _api.get(
      '/users/search?q=${Uri.encodeQueryComponent(query)}',
    );
    return _list(body)
        .map((e) => AuthorModel.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<ProfileModel> getProfile(String userId) async {
    final body = await _api.get('/users/$userId') as Map<String, dynamic>;
    return ProfileModel.fromMap(body['data'] as Map<String, dynamic>);
  }
}
