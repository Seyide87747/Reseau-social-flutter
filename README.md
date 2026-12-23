# Réseau social Flutter

Application mobile de réseau social développée en Dart et Flutter par une équipe de 4.

## Installation

```bash
git clone https://github.com/Seyide87747/reseau-social-flutter.git
cd reseau-social-flutter
git checkout develop
flutter pub get
flutter run
```

## Équipe et modules

| Membre | Module | Dossier |
| --- | --- | --- |
| Loïc | Base, authentification, profil | `lib/core`, `lib/models`, `lib/services`, `lib/features/auth`, `lib/features/profile` |
| Joshua | Publications et fil d'actualité | `lib/features/feed` |
| Enoch | Commentaires, abonnements, recherche | `lib/features/social` |
| Ezéchiel | Messagerie, notifications, paramètres | `lib/features/messaging` |

## Règles de travail

- Personne ne pousse directement sur `main` ou `develop`.
- Une tâche = une branche `feature/<module>-<description>` créée depuis `develop`.
- Commits au format `type: description` (`feat`, `fix`, `refactor`, `docs`, `chore`).
- Avant chaque commit : `dart format .` puis `flutter analyze`.
- Chaque pull request vise `develop` et doit être approuvée par un autre membre.
- Aucune clé secrète dans le dépôt.

## Module Communication (Ezéchiel)

Situé dans `lib/features/messaging/screens/`, ce module regroupe la messagerie privée, les notifications et les paramètres utilisateur.

### Écrans livrés
- **`conversations_screen.dart`** : liste des conversations récentes avec rafraîchissement (`pull-to-refresh`), états vide et erreur.
- **`chat_screen.dart`** : discussion 1 à 1 avec historique des messages et envoi sécurisé (blocage des messages vides).
- **`notifications_screen.dart`** : affichage des notifications (`like`, `comment`, `follow`, `message`) et marquage comme lue au clic.
- **`settings_screen.dart`** : paramètres du compte et déconnexion (avec confirmation).

### Architecture & contraintes
- Aucun appel `http` direct dans les écrans : tout passe par `Services.*`.
- Styles et couleurs issus de `AppTheme`.

### Lancer les tests du module
```bash
flutter test test/features/messaging/
```