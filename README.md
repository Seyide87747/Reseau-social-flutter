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