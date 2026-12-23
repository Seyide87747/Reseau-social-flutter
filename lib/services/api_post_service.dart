import '../models/post_model.dart';
import 'api_client.dart';
import 'post_service.dart';

class ApiPostService implements PostService {
  final ApiClient _api = ApiClient.instance;

  @override
  Future<List<PostModel>> getFeed({int page = 1}) async {
    final body = await _api.get('/posts?page=$page') as Map<String, dynamic>;
    final items = body['data'] as List<dynamic>;
    return items
        .map((item) => PostModel.fromMap(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<PostModel> createPost({
    required String text,
    String? imagePath,
  }) async {
    // L'envoi de fichier image viendra plus tard : pour l'instant,
    // seul le texte est transmis à l'API.
    final body =
        await _api.post('/posts', body: {'text': text}) as Map<String, dynamic>;
    return PostModel.fromMap(body['data'] as Map<String, dynamic>);
  }

  @override
  Future<void> deletePost(String postId) async {
    await _api.delete('/posts/$postId');
  }

  @override
  Future<void> likePost(String postId) async {
    await _api.post('/posts/$postId/like');
  }

  @override
  Future<void> unlikePost(String postId) async {
    await _api.delete('/posts/$postId/like');
  }
}
