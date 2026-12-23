import 'package:flutter_test/flutter_test.dart';
import 'package:reseau_social/core/time_format.dart';
import 'package:reseau_social/models/post_model.dart';
import 'package:reseau_social/models/profile_model.dart';
import 'package:reseau_social/services/social_service.dart';

void main() {
  group('Models', () {
    test('PostModel.fromMap et copyWith conservent les valeurs attendues', () {
      final post = PostModel.fromMap({
        'id': '42',
        'text': 'Bonjour Flutter',
        'imageUrl': 'http://localhost:8000/storage/images/a.jpg',
        'likesCount': 3,
        'commentsCount': 1,
        'likedByMe': false,
        'createdAt': 1700000000000,
        'author': {'id': '7', 'username': 'loic', 'photoUrl': ''},
      });

      expect(post.id, '42');
      expect(post.author.username, 'loic');
      expect(post.imageUrl, 'http://localhost:8000/storage/images/a.jpg');

      final updated = post.copyWith(likedByMe: true, likesCount: 4);
      expect(updated.likedByMe, isTrue);
      expect(updated.likesCount, 4);
      expect(updated.commentsCount, 1);
      expect(updated.text, 'Bonjour Flutter');
    });

    test('ProfileModel.fromMap et copyWith fonctionnent correctement', () {
      final profile = ProfileModel.fromMap({
        'id': '2',
        'username': 'joshua',
        'bio': 'Dev mobile',
        'followersCount': 10,
        'followingCount': 5,
        'postsCount': 2,
        'isFollowing': false,
        'isMe': false,
      });

      final followed = profile.copyWith(isFollowing: true, followersCount: 11);
      expect(followed.isFollowing, isTrue);
      expect(followed.followersCount, 11);
      expect(followed.username, 'joshua');
    });
  });

  group('FakeSocialService', () {
    test('follow et unfollow mettent à jour le profil de test', () async {
      final social = FakeSocialService();

      await social.follow('2');
      final afterFollow = await social.getProfile('2');
      expect(afterFollow.isFollowing, isTrue);
      expect(afterFollow.followersCount, 13);

      await social.unfollow('2');
      final afterUnfollow = await social.getProfile('2');
      expect(afterUnfollow.isFollowing, isFalse);
      expect(afterUnfollow.followersCount, 12);
    });
  });

  group('formatRelativeTime', () {
    test('formate correctement les durées récentes', () {
      final now = DateTime.now();
      expect(
        formatRelativeTime(now.subtract(const Duration(seconds: 10))),
        "À l'instant",
      );
      expect(
        formatRelativeTime(now.subtract(const Duration(minutes: 5))),
        '5 min',
      );
      expect(formatRelativeTime(now.subtract(const Duration(hours: 2))), '2 h');
      expect(formatRelativeTime(now.subtract(const Duration(days: 3))), '3 j');
    });
  });
}
