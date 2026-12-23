import '../core/config.dart';
import 'api_auth_service.dart';
import 'auth_service.dart';
import 'message_service.dart';
import 'post_service.dart';
import 'social_service.dart';
import 'api_post_service.dart';
import 'api_social_service.dart';
import 'api_message_service.dart';

/// Point d'accès unique aux services.
/// Les écrans utilisent Services.posts, Services.auth, etc.
/// Loïc remplace les versions factices par les versions API au fur et à mesure.
class Services {
  Services._();

  static final AuthService auth = AppConfig.useFakeData
      ? FakeAuthService()
      : ApiAuthService();
  static final PostService posts = AppConfig.useFakeData
      ? FakePostService()
      : ApiPostService();
  static final SocialService social = AppConfig.useFakeData
      ? FakeSocialService()
      : ApiSocialService();
  static final MessageService messages = AppConfig.useFakeData
      ? FakeMessageService()
      : ApiMessageService();
}
