class ProfileModel {
  final String id;
  final String username;
  final String bio;
  final String photoUrl;
  final int followersCount;
  final int followingCount;
  final int postsCount;
  final bool isFollowing;
  final bool isMe;

  const ProfileModel({
    required this.id,
    required this.username,
    this.bio = '',
    this.photoUrl = '',
    this.followersCount = 0,
    this.followingCount = 0,
    this.postsCount = 0,
    this.isFollowing = false,
    this.isMe = false,
  });

  factory ProfileModel.fromMap(Map<String, dynamic> map) {
    return ProfileModel(
      id: map['id'].toString(),
      username: map['username'] ?? '',
      bio: map['bio'] ?? '',
      photoUrl: map['photoUrl'] ?? '',
      followersCount: map['followersCount'] ?? 0,
      followingCount: map['followingCount'] ?? 0,
      postsCount: map['postsCount'] ?? 0,
      isFollowing: map['isFollowing'] ?? false,
      isMe: map['isMe'] ?? false,
    );
  }

  ProfileModel copyWith({bool? isFollowing, int? followersCount}) {
    return ProfileModel(
      id: id,
      username: username,
      bio: bio,
      photoUrl: photoUrl,
      followersCount: followersCount ?? this.followersCount,
      followingCount: followingCount,
      postsCount: postsCount,
      isFollowing: isFollowing ?? this.isFollowing,
      isMe: isMe,
    );
  }
}
