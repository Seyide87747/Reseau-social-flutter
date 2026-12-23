import 'dart:typed_data';

import '../models/author_model.dart';
import '../models/post_model.dart';

abstract class PostService {
  Future<List<PostModel>> getFeed({int page = 1});
  Future<List<PostModel>> getUserPosts(String userId, {int page = 1});
  Future<PostModel> createPost({
    required String text,
    String? imagePath,
    Uint8List? imageBytes,
    String? imageName,
  });
  Future<void> deletePost(String postId);
  Future<void> likePost(String postId);
  Future<void> unlikePost(String postId);
}

class FakePostService implements PostService {
  static const _names = ['loic', 'joshua', 'enoch'];

  final List<PostModel> _posts = List.generate(
    10,
    (i) => PostModel(
      id: '${i + 1}',
      text: 'Publication de test numéro ${i + 1}',
      likesCount: i,
      commentsCount: i ~/ 2,
      createdAt: DateTime.now().subtract(Duration(hours: i)),
      author: AuthorModel(id: '${(i % 3) + 1}', username: _names[i % 3]),
    ),
  );

  @override
  Future<List<PostModel>> getFeed({int page = 1}) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return page == 1 ? List.of(_posts) : [];
  }

  @override
  Future<List<PostModel>> getUserPosts(String userId, {int page = 1}) async {
    await Future.delayed(const Duration(milliseconds: 300));
    if (page != 1) return [];
    return _posts.where((p) => p.author.id == userId).toList();
  }

  @override
  Future<PostModel> createPost({
    required String text,
    String? imagePath,
    Uint8List? imageBytes,
    String? imageName,
  }) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final post = PostModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      createdAt: DateTime.now(),
      author: const AuthorModel(id: '1', username: 'loic'),
    );
    _posts.insert(0, post);
    return post;
  }

  @override
  Future<void> deletePost(String postId) async {
    _posts.removeWhere((p) => p.id == postId);
  }

  @override
  Future<void> likePost(String postId) async => _setLike(postId, true);

  @override
  Future<void> unlikePost(String postId) async => _setLike(postId, false);

  void _setLike(String postId, bool liked) {
    final index = _posts.indexWhere((p) => p.id == postId);
    if (index == -1) return;
    final post = _posts[index];
    _posts[index] = post.copyWith(
      likedByMe: liked,
      likesCount: post.likesCount + (liked ? 1 : -1),
    );
  }
}
