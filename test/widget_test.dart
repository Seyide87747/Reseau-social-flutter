import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reseau_social/main.dart';

void main() {
  testWidgets('Connexion et navigation entre les onglets principaux', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // L'utilisateur non connecté arrive sur l'écran de connexion.
    expect(find.text('Connexion'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'loic@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Mot de passe'),
      'password123',
    );
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();

    // Navigation principale avec 4 onglets.
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Accueil'), findsWidgets);
    expect(find.text('Publication de test numéro 1'), findsOneWidget);

    // Onglet Recherche.
    await tester.tap(find.text('Recherche'));
    await tester.pumpAndSettle();
    expect(find.text('Rechercher un utilisateur...'), findsOneWidget);

    // Onglet Messages.
    await tester.tap(find.text('Messages'));
    await tester.pumpAndSettle();
    expect(find.text('joshua'), findsOneWidget);

    // Onglet Profil.
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Modifier le profil'), findsOneWidget);
    expect(find.text('Publications'), findsWidgets);
  });
}
