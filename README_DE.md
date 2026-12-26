<div align="center">
  <img src="HairWashTracker/assets/icon.png" alt="Hair-Wash-Tracker-Logo" height="96" />
</div>

# Hair Wash Tracker

[![Lizenz: GPL-3.0-only](https://img.shields.io/badge/Lizenz-GPL--3.0--only-blue.svg)](LICENSE)

[English version](README.md) · [Versión en español](README_ES.md) · Deutsche Version · [Version française](README_FR.md) · [Versione italiana](README_IT.md) · [中文版](README_ZH.md)

Lokale Flutter-Anwendung zur Dokumentation der Haarwaschroutine. Waschtage
im Kalender eintragen, wöchentliche und monatliche Statistiken einsehen und
eine adaptive Empfehlung für die nächste Haarwäsche erhalten. Kein Konto,
keine Cloud: Die Daten bleiben auf dem Gerät.

<p align="center">
  <img src="HairWashTracker/assets/readme_home_light.png" width="45%" alt="Startbildschirm, helles Design">
  &nbsp;&nbsp;
  <img src="HairWashTracker/assets/readme_home_dark.png" width="45%" alt="Startbildschirm, dunkles Design">
</p>

## Download

Die APK von der [Release-Seite](https://github.com/marodriguezd/HairWashTracker/releases) herunterladen und auf einem Android-Gerät installieren. Der Bau aus dem Quellcode steht unter [Erste Schritte](#erste-schritte). Die aktuelle stabile Version ist 1.4.1; die neueste Vorabversion ist 1.5.0.

## Funktionen

- Interaktiver Monatskalender; einen Tag antippen, um eine Wäsche einzutragen oder zu entfernen
- Prognostizierte Waschtage auf Grundlage des gespeicherten Verlaufs
- Waschzähler für Woche, Monat und Gesamtzeit
- Aktuelle und beste Waschserien, dazu ein Balkendiagramm der letzten Abstände zwischen den Wäschen
- Adaptive Schätzung der nächsten Wäsche (EWMA-Intervall, Trend, Wochentag-Affinität)
- Helles, dunkles und System-Design; dreizehn Akzentpaletten, angeführt von
  Grünspan, der mit Project Mountain geteilten Hauspalette, plus dynamische
  Android-Farben auf unterstützten Geräten
- Adaptive Navigation (untere Leiste auf Telefonen, seitliche Leiste auf großen Bildschirmen)
- Startbildschirm-Widget mit letzter/nächster Wäsche und einer «Heute waschen»-Schaltfläche, dazu eine Launcher-Verknüpfung, die die heutige Wäsche einträgt
- Lokale Speicherung; versionierte JSON-Sicherung exportieren und wiederherstellen über den System-Teilen-Dialog (CSV-Sicherungen aus 1.0.x lassen sich weiterhin einlesen)
- Optionale Erinnerungsbenachrichtigung am prognostizierten Waschtag
- Eine Notiz und die verwendeten Produkte, zu jeder Wäsche gespeichert
- Oberfläche auf Englisch, Spanisch, Deutsch, Französisch, Italienisch und Chinesisch

## Sicherungsformat

Der Export schreibt `hair_wash_tracker_backup_YYYY-MM-DD.json` über den
System-Teilen-Dialog:

```json
{
  "format": "hair-wash-tracker",
  "version": 2,
  "exportedAt": "2026-10-21T12:32:00.000",
  "events": [
    {
      "date": "2026-10-14T12:00:00.000",
      "note": "Fühlt sich leicht an",
      "products": ["Shampoo", "Haarkur"]
    },
    { "date": "2026-10-17T12:00:00.000" }
  ]
}
```

Version 2 fügt die optionalen Felder `note` und `products` pro Wäsche hinzu
(sie werden nur geschrieben, wenn eine Wäsche sie trägt). Der Import liest
diesen Umschlag, den Umschlag der Version 1, und stellt außerdem die beiden
Formen wieder her, die 1.0.0 geschrieben hat: ein reines JSON-Array aus
`{"date": ...}`-Objekten und eine einspaltige CSV mit einer `Date`-Kopfzeile.
Das Format wird am Inhalt erkannt, sodass auch eine umbenannte Datei
importiert wird. Eine Wiederherstellung ersetzt den gesamten Verlauf; eine
Datei, die keine Daten ergibt, ein Umschlag ohne `format`-Marker oder eine
`version` meldet, die neuer ist als die installierte App, wird abgelehnt,
statt einen Teilverlauf zu laden.

## Statistiken

<p align="center">
  <img src="HairWashTracker/assets/readme_stats_light.png" width="45%" alt="Statistikbildschirm, helles Design">
  &nbsp;&nbsp;
  <img src="HairWashTracker/assets/readme_stats_dark.png" width="45%" alt="Statistikbildschirm, dunkles Design">
</p>

## Technologie-Stack

- Flutter / Dart, Material 3
- `provider` für das State-Management
- `table_calendar` für die Kalenderansicht
- `shared_preferences` für die lokale Speicherung
- `dynamic_color` für dynamisches Android-Theming

## Erste Schritte

Erfordert Flutter 3.50.4 (Dart 3.14.4) oder neuer.

```bash
git clone https://github.com/marodriguezd/HairWashTracker.git
cd HairWashTracker/HairWashTracker
flutter pub get
flutter run
```

Die App öffnet sich mit dem Kalender des aktuellen Monats.

Das Qualitäts-Gate ist ein einziger Befehl, ausgeführt aus `HairWashTracker/`:

```bash
bash tool/gauntlet.sh
```

Es prüft die Formatierung, führt den Analyzer mit Infos und Warnungen als Fehlern aus und läuft die komplette Testsuite — dieselben Schritte wie die CI.

## Kompatibilität

- Android (minSdk 24, targetSdk 37)
- Adaptives Launcher-Icon enthalten

## Lizenz

Hair Wash Tracker — Copyright (C) 2026 Miguel Ángel Rodríguez Dalí (@marodriguezd)

GPL-3.0-only — der vollständige Text steht in [LICENSE](LICENSE).
