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

## Download

Scarica l'APK dalla [pagina delle release](https://github.com/marodriguezd/HairWashTracker/releases) e installalo su un dispositivo Android. La compilazione dai sorgenti è descritta in [Per iniziare](#per-iniziare). La versione stabile attuale è la 1.4.1; l'ultima pre-release è la 1.5.0.

## Funzionalità

- Calendario mensile interattivo; tocca un giorno per registrare o rimuovere un lavaggio
- Date di lavaggio previste in base alla cronologia registrata
- Contatori dei lavaggi settimanali, mensili e totali
- Serie di lavaggi attuale e migliore, con un grafico a barre degli ultimi intervalli tra i lavaggi
- Stima adattiva del prossimo lavaggio (intervallo EWMA, tendenza, affinità per giorno della settimana)
- Temi chiaro, scuro e di sistema; tredici palette di accento guidate da
  Verderame, la palette della casa condivisa con Project Mountain, più
  colore dinamico Android sui dispositivi supportati
- Navigazione adattiva (barra inferiore sui telefoni, barra laterale sugli schermi grandi)
- Widget nella schermata home con ultimo/prossimo lavaggio e un pulsante «Lava oggi», più una scorciatoia del launcher che registra il lavaggio di oggi
- Persistenza locale; esportazione e ripristino di un backup JSON con versione tramite il foglio di condivisione del sistema (i backup CSV della 1.0.x restano importabili)
- Notifica di promemoria facoltativa il giorno di lavaggio previsto
- Una nota e i prodotti utilizzati, salvati con ogni lavaggio
- Interfaccia in inglese, spagnolo, tedesco, francese, italiano e cinese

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
l'intera cronologia; un file che non produce date, una busta senza il
marcatore `format` o una `version` più recente dell'app installata viene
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

Richiede Flutter 3.50.4 (Dart 3.14.4) o successivo.

```bash
git clone https://github.com/marodriguezd/HairWashTracker.git
cd HairWashTracker/HairWashTracker
flutter pub get
flutter run
```

L'app si apre sul calendario del mese corrente.

Il controllo di qualità è un solo comando, da `HairWashTracker/`:

```bash
bash tool/gauntlet.sh
```

Verifica la formattazione, esegue l'analizzatore con info e avvisi come errori e lancia l'intera suite di test: gli stessi passi della CI.

## Compatibilità

- Android (minSdk 24, targetSdk 37)
- Icona di avvio adattiva inclusa

## Licenza

Hair Wash Tracker — Copyright (C) 2026 Miguel Ángel Rodríguez Dalí (@marodriguezd)

GPL-3.0-only — vedi [LICENSE](LICENSE) per il testo completo.
