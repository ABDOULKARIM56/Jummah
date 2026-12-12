# Jummah

Application Flutter de planification, réalisation et suivi des intervalles horaires sur 24 heures,
organisée autour des vendredis, selon le cahier des charges v4.0.

## Fonctionnalités principales

- Objectif global de 24 heures (86 400 s), modifiable.
- Définition des intervalles spécifiques dans les 24 tranches horaires.
- Gestion dynamique des disponibilités (réalisé / disponible / terminé).
- Enregistrement, modification et suppression des réalisations.
- Quota hebdomadaire et calcul du nombre de vendredis nécessaires.
- Planification automatique et manuelle.
- Compteur cumulatif, dégressif et spécifique aux intervalles.
- Historique des vendredis et statistiques.
- Persistance locale SQLite.

## Architecture

- `lib/core` : constantes, moteur de calcul pur et utilitaires.
- `lib/domain` : entités métier.
- `lib/data` : base de données SQLite et repositories.
- `lib/presentation` : providers Riverpod, thème, routeur et écrans.

## Lancer

```bash
flutter pub get
flutter run
```

## Tests

```bash
flutter test
flutter analyze
```
