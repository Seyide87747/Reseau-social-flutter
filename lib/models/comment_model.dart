import 'author_model.dart';

class CommentModel {
  final String id;
  final String postId;
  final String text;
  final DateTime createdAt;
  final AuthorModel author;

  const CommentModel({
    required this.id,
    required this.postId,
    required this.text,
    required this.createdAt,
    required this.author,
  });

  factory CommentModel.fromMap(Map<String, dynamic> map) {
    return CommentModel(
      id: map['id'].toString(),
      postId: map['postId'].toString(),
      text: map['text'] ?? '',
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      author: AuthorModel.fromMap(map['author']),
    );
  }
}
