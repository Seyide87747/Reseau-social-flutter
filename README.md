# Réseau social Flutter

Application mobile & web de réseau social développée en Dart et Flutter par une équipe de 4, connectée à l'API Laravel [reseau-social-api](https://github.com/Seyide87747/reseau-social-api).

## Installation & lancement

```bash
git clone https://github.com/Seyide87747/Reseau-social-flutter.git
cd Reseau-social-flutter
git checkout develop
flutter pub get
flutter run
```

Par défaut, `AppConfig.useFakeData = true` (données de test locales).
Pour utiliser l'API Laravel locale :
- lancer `php artisan serve` dans `reseau-social-api` (et `php artisan storage:link`),
- passer temporairement `useFakeData = false` dans `lib/core/config.dart`,
- web : `flutter run -d edge --web-port 5000` (port fixe pour conserver le token),
- build production : passer `--dart-define=API_BASE_URL=https://api.votre-domaine.com/api`.

Ne jamais commiter `useFakeData = false`.

## Équipe et modules

| Membre | Module | Dossier |
| --- | --- | --- |
| Loïc | Base, navigation, authentification, profil | `lib/core`, `lib/models`, `lib/services`, `lib/features/home`, `lib/features/auth`, `lib/features/profile` |
| Joshua | Publications et fil d'actualité | `lib/features/feed` |
| Enoch | Commentaires, abonnements, recherche | `lib/features/social` |
| Ezéchiel | Messagerie, notifications, paramètres | `lib/features/messaging` |

## Fonctionnalités intégrées

- **Auth** (`lib/features/auth`) : inscription, connexion, persistance de session, déconnexion.
- **Fil d'actualité** (`lib/features/feed`) : pagination infinie, pull-to-refresh, likes optimistes, création avec upload d'image (`image_picker`), suppression avec confirmation, badge de notifications non lues.
- **Social** (`lib/features/social`) : commentaires (ajout et suppression de ses propres commentaires), listes abonnés/abonnements, recherche d'utilisateurs avec debounce.
- **Communication** (`lib/features/messaging`) : conversations, chat 1 à 1 avec rafraîchissement, notifications et marquage comme lue, paramètres persistés localement (`SharedPreferences`).
- **Profil** (`lib/features/profile`) : compteurs auto-rafraîchis, publications de l'utilisateur, follow/unfollow, édition username/bio/photo de profil.

## Règles de travail

- Personne ne pousse directement sur `main` ou `develop`.
- Une tâche = une branche `feature/<module>-<description>` créée depuis `develop`.
- Commits au format `type: description` (`feat`, `fix`, `refactor`, `docs`, `chore`, `test`).
- Avant chaque commit : `dart format .`, `flutter analyze`, `flutter test`.
- Chaque pull request vise `develop` (squash and merge).
- Aucune clé secrète dans le dépôt.

## Tests

```bash
flutter analyze
flutter test
```
