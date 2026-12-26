<div align="center">
  <img src="HairWashTracker/assets/icon.png" alt="logo Hair Wash Tracker" height="96" />
</div>

# Hair Wash Tracker

[![Licence : GPL-3.0-only](https://img.shields.io/badge/Licence-GPL--3.0--only-blue.svg)](LICENSE)

[English version](README.md) · [Versión en español](README_ES.md) · [Deutsche Version](README_DE.md) · Version française · [Versione italiana](README_IT.md) · [中文版](README_ZH.md)

Application Flutter locale pour suivre sa routine de shampoings. Notez les
jours de lavage sur un calendrier, consultez des statistiques hebdomadaires
et mensuelles, et recevez une prévision adaptative du prochain lavage
recommandé. Ni compte, ni cloud : les données restent sur l'appareil.

<p align="center">
  <img src="HairWashTracker/assets/readme_home_light.png" width="45%" alt="Écran d'accueil, thème clair">
  &nbsp;&nbsp;
  <img src="HairWashTracker/assets/readme_home_dark.png" width="45%" alt="Écran d'accueil, thème sombre">
</p>

## Téléchargement

Téléchargez l'APK depuis la [page des versions](https://github.com/marodriguezd/HairWashTracker/releases) et installez-le sur un appareil Android. La compilation depuis les sources est décrite dans [Démarrage](#démarrage). La version stable actuelle est la 1.4.1 ; la dernière préversion est la 1.5.0.

## Fonctionnalités

- Calendrier mensuel interactif ; touchez un jour pour enregistrer ou retirer un lavage
- Dates de lavage prévues à partir de l'historique enregistré
- Compteurs de lavages hebdomadaires, mensuels et de tous les temps
- Séries de lavages actuelle et record, avec un graphique en barres des derniers intervalles entre lavages
- Estimation adaptative du prochain lavage (intervalle EWMA, tendance, affinité par jour de semaine)
- Thèmes clair, sombre et système ; treize palettes d'accent menées par
  Vert-de-gris, la palette maison partagée avec Project Mountain, plus couleur
  dynamique Android sur les appareils compatibles
- Navigation adaptative (barre inférieure sur téléphone, rail latéral sur grand écran)
- Widget d'écran d'accueil avec dernier/prochain lavage et un bouton « Laver aujourd'hui », plus un raccourci de lanceur qui enregistre le lavage du jour
- Persistance locale ; export et restauration d’une sauvegarde JSON versionnée via la feuille de partage système (les sauvegardes CSV de 1.0.x restent importables)
- Notification de rappel facultative le jour de lavage prévu
- Une note et les produits utilisés, enregistrés avec chaque lavage
- Interface en anglais, espagnol, allemand, français, italien et chinois

## Format de sauvegarde

L'export écrit `hair_wash_tracker_backup_YYYY-MM-DD.json` via la feuille de
partage système :

```json
{
  "format": "hair-wash-tracker",
  "version": 2,
  "exportedAt": "2026-10-21T12:32:00.000",
  "events": [
    {
      "date": "2026-10-14T12:00:00.000",
      "note": "Sensation de légèreté",
      "products": ["Shampooing", "Masque capillaire"]
    },
    { "date": "2026-10-17T12:00:00.000" }
  ]
}
```

La version 2 ajoute les champs facultatifs `note` et `products` par lavage
(écrits uniquement quand un lavage en porte). L'import lit cette enveloppe,
celle de la version 1, et restaure aussi les deux formes écrites par 1.0.0 :
un simple tableau JSON d'objets `{"date": ...}` et un CSV à une seule colonne
avec un en-tête `Date`. Le format est détecté à partir du contenu, donc un
fichier renommé s'importe quand même. Une restauration remplace tout
l'historique ; un fichier qui ne donne aucune date, une enveloppe sans le
marqueur `format` ou une `version` plus récente que l'application
installée est rejeté au lieu de charger un historique partiel.

## Statistiques

<p align="center">
  <img src="HairWashTracker/assets/readme_stats_light.png" width="45%" alt="Écran de statistiques, thème clair">
  &nbsp;&nbsp;
  <img src="HairWashTracker/assets/readme_stats_dark.png" width="45%" alt="Écran de statistiques, thème sombre">
</p>

## Pile technologique

- Flutter / Dart, Material 3
- `provider` pour la gestion d'état
- `table_calendar` pour la vue calendrier
- `shared_preferences` pour le stockage local
- `dynamic_color` pour le thème dynamique Android

## Démarrage

Requiert Flutter 3.50.4 (Dart 3.14.4) ou plus récent.

```bash
git clone https://github.com/marodriguezd/HairWashTracker.git
cd HairWashTracker/HairWashTracker
flutter pub get
flutter run
```

L'application s'ouvre sur le calendrier du mois en cours.

Le contrôle qualité tient en une seule commande, depuis `HairWashTracker/` :

```bash
bash tool/gauntlet.sh
```

Il vérifie le formatage, exécute l'analyseur avec les infos et avertissements traités comme des erreurs, et lance la suite de tests complète — les mêmes étapes que la CI.

## Compatibilité

- Android (minSdk 24, targetSdk 37)
- Icône de lancement adaptative incluse

## Licence

Hair Wash Tracker — Copyright (C) 2026 Miguel Ángel Rodríguez Dalí (@marodriguezd)

GPL-3.0-only — voir [LICENSE](LICENSE) pour le texte complet.
