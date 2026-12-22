class AuthorModel {
  final String id;
  final String username;
  final String photoUrl;

  const AuthorModel({
    required this.id,
    required this.username,
    this.photoUrl = '',
  });

  factory AuthorModel.fromMap(Map<String, dynamic> map) {
    return AuthorModel(
      id: map['id'].toString(),
      username: map['username'] ?? '',
      photoUrl: map['photoUrl'] ?? '',
    );
  }
}
