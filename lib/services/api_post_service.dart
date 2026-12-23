import 'dart:typed_data';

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
  Future<List<PostModel>> getUserPosts(String userId, {int page = 1}) async {
    final body = await _api.get(
      '/users/$userId/posts?page=$page',
    ) as Map<String, dynamic>;
    final items = body['data'] as List<dynamic>;
    return items
        .map((item) => PostModel.fromMap(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<PostModel> createPost({
    required String text,
    String? imagePath,
    Uint8List? imageBytes,
    String? imageName,
  }) async {
    String? imageUrl;
    if (imageBytes != null) {
      final upload = await _api.postFile(
        '/uploads',
        field: 'image',
        bytes: imageBytes,
        filename: imageName ?? 'image.jpg',
      ) as Map<String, dynamic>;
      imageUrl = (upload['data'] as Map<String, dynamic>)['url'] as String;
    }
    final body = await _api.post(
      '/posts',
      body: {'text': text, 'imageUrl': ?imageUrl},
    ) as Map<String, dynamic>;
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
