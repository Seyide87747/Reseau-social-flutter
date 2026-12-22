import 'author_model.dart';

class PostModel {
  final String id;
  final String text;
  final String imageUrl;
  final int likesCount;
  final int commentsCount;
  final bool likedByMe;
  final DateTime createdAt;
  final AuthorModel author;

  const PostModel({
    required this.id,
    required this.text,
    this.imageUrl = '',
    this.likesCount = 0,
    this.commentsCount = 0,
    this.likedByMe = false,
    required this.createdAt,
    required this.author,
  });

  factory PostModel.fromMap(Map<String, dynamic> map) {
    return PostModel(
      id: map['id'].toString(),
      text: map['text'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      likesCount: map['likesCount'] ?? 0,
      commentsCount: map['commentsCount'] ?? 0,
      likedByMe: map['likedByMe'] ?? false,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      author: AuthorModel.fromMap(map['author']),
    );
  }

  PostModel copyWith({int? likesCount, int? commentsCount, bool? likedByMe}) {
    return PostModel(
      id: id,
      text: text,
      imageUrl: imageUrl,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      likedByMe: likedByMe ?? this.likedByMe,
      createdAt: createdAt,
      author: author,
    );
  }
}
