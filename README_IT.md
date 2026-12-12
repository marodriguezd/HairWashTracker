<div align="center">
  <img src="HairWashTracker/assets/icon.png" alt="logo Hair Wash Tracker" height="96" />
</div>

# Hair Wash Tracker

[![Licenza: GPL-3.0-only](https://img.shields.io/badge/Licenza-GPL--3.0--only-blue.svg)](LICENSE)

[English version](README.md) · [Versión en español](README_ES.md) · [Deutsche Version](README_DE.md) · [Version française](README_FR.md) · Versione italiana · [中文版](README_ZH.md)

Applicazione Flutter locale per tenere traccia della routine dei lavaggi dei
capelli. Registra i giorni di lavaggio sul calendario, consulta statistiche
settimanali e mensili e ricevi una previsione adattiva del prossimo lavaggio
consigliato. Niente account, niente cloud: i dati restano sul dispositivo.

<p align="center">
  <img src="HairWashTracker/assets/readme_home_light.png" width="45%" alt="Schermata principale, tema chiaro">
  &nbsp;&nbsp;
  <img src="HairWashTracker/assets/readme_home_dark.png" width="45%" alt="Schermata principale, tema scuro">
</p>

## Funzionalità

- Calendario mensile interattivo; tocca un giorno per registrare o rimuovere un lavaggio
- Date di lavaggio previste in base alla cronologia registrata
- Contatori dei lavaggi settimanali, mensili e totali
- Serie di lavaggi attuale e migliore, con un grafico a barre degli ultimi intervalli tra i lavaggi
- Stima adattiva del prossimo lavaggio (intervallo EWMA, tendenza, affinità per giorno della settimana)
- Temi chiaro, scuro e di sistema; quattro preset (Warm Coral, Lavender
  Mist, Sage Mist, Ocean Blue) più colore dinamico Android sui dispositivi supportati
- Navigazione adattiva (barra inferiore sui telefoni, barra laterale sugli schermi grandi)
- Widget nella schermata home con ultimo/prossimo lavaggio e un pulsante «Lava oggi», più una scorciatoia del launcher che registra il lavaggio di oggi
- Persistenza locale; esportazione e ripristino di un backup JSON con versione tramite il foglio di condivisione del sistema (i backup CSV della 1.0.x restano importabili)

## Formato di backup

L'esportazione scrive `hair_wash_tracker_backup_YYYY-MM-DD.json` tramite il
foglio di condivisione del sistema:

```json
{
  "format": "hair-wash-tracker",
  "version": 2,
  "exportedAt": "2026-10-21T12:32:00.000",
  "events": [
    {
      "date": "2026-10-14T12:00:00.000",
      "note": "Sensazione di leggerezza",
      "products": ["Shampoo", "Maschera per capelli"]
    },
    { "date": "2026-10-17T12:00:00.000" }
  ]
}
```

La versione 2 aggiunge i campi facoltativi `note` e `products` per ogni
lavaggio (scritti solo quando un lavaggio li ha). L'importazione legge questa
busta, la busta della versione 1 e ripristina anche le due forme scritte dalla
1.0.0: un semplice array JSON di oggetti `{"date": ...}` e un CSV a colonna
singola con intestazione `Date`. Il formato viene rilevato dal contenuto,
quindi anche un file rinominato si importa. Un ripristino sostituisce
l'intera cronologia; un file che non produce date, che non ha il marcatore
`format` o che dichiara una `version` più recente dell'app installata viene
rifiutato invece di caricare una cronologia parziale.

## Statistiche

<p align="center">
  <img src="HairWashTracker/assets/readme_stats_light.png" width="45%" alt="Schermata delle statistiche, tema chiaro">
  &nbsp;&nbsp;
  <img src="HairWashTracker/assets/readme_stats_dark.png" width="45%" alt="Schermata delle statistiche, tema scuro">
</p>

## Stack tecnologico

- Flutter / Dart, Material 3
- `provider` per la gestione dello stato
- `table_calendar` per la vista calendario
- `shared_preferences` per l'archiviazione locale
- `dynamic_color` per il tema dinamico Android

## Per iniziare

```bash
git clone https://github.com/marodriguezd/HairWashTracker.git
cd HairWashTracker/HairWashTracker
flutter pub get
flutter run
```

Controlli di qualità:

```bash
flutter analyze
flutter test
```

## Compatibilità

- Android (minSdk 24, targetSdk 36)
- Icone di avvio adattive e monocromatiche incluse
