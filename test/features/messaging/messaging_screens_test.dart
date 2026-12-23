import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reseau_social/features/messaging/screens/chat_screen.dart';
import 'package:reseau_social/features/messaging/screens/conversations_screen.dart';
import 'package:reseau_social/features/messaging/screens/notifications_screen.dart';
import 'package:reseau_social/features/messaging/screens/settings_screen.dart';

void main() {
  group('Module Communication - Smoke & Widget Tests', () {
    testWidgets('ConversationsScreen se monte sans planter', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: ConversationsScreen()));
      await tester.pumpAndSettle();

      expect(find.byType(ConversationsScreen), findsOneWidget);
      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('ChatScreen se monte avec userId et username', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ChatScreen(userId: '2', username: 'joshua'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ChatScreen), findsOneWidget);
      expect(find.text('joshua'), findsWidgets);
    });

    testWidgets('NotificationsScreen se monte sans planter', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: NotificationsScreen()));
      await tester.pumpAndSettle();

      expect(find.byType(NotificationsScreen), findsOneWidget);
      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('SettingsScreen se monte et accepte onLoggedOut', (
      tester,
    ) async {
      var loggedOut = false;

      await tester.pumpWidget(
        MaterialApp(
          home: SettingsScreen(
            onLoggedOut: () {
              loggedOut = true;
            },
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(loggedOut, isFalse);
    });
  });
}
