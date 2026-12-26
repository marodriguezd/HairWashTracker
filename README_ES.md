<div align="center">
  <img src="HairWashTracker/assets/icon.png" alt="logotipo de Hair Wash Tracker" height="96" />
</div>

# Hair Wash Tracker

[![Licencia: GPL-3.0-only](https://img.shields.io/badge/Licencia-GPL--3.0--only-blue.svg)](LICENSE)

[English version](README.md) · Versión en español · [Deutsche Version](README_DE.md) · [Version française](README_FR.md) · [Versione italiana](README_IT.md) · [中文版](README_ZH.md)

Aplicación Flutter local para llevar el registro de lavados de cabello. Marca
los días de lavado en un calendario, consulta estadísticas semanales y
mensuales, y recibe una predicción adaptativa del próximo lavado recomendado.
Sin cuentas ni nube: los datos permanecen en el dispositivo.

<p align="center">
  <img src="HairWashTracker/assets/readme_home_light.png" width="45%" alt="Pantalla principal, tema claro">
  &nbsp;&nbsp;
  <img src="HairWashTracker/assets/readme_home_dark.png" width="45%" alt="Pantalla principal, tema oscuro">
</p>

## Descarga

Descarga el APK desde la [página de versiones](https://github.com/marodriguezd/HairWashTracker/releases) e instálalo en un dispositivo Android. La compilación desde el código se explica en [Empezando](#empezando). La versión estable actual es la 1.4.1; la última versión preliminar es la 1.5.0.

## Características

- Calendario mensual interactivo; toca un día para registrar o quitar un lavado
- Fechas de lavado previstas a partir del historial registrado
- Contadores de lavados semanales, mensuales y totales
- Rachas actual y mejor, más un gráfico de barras de los últimos intervalos entre lavados
- Estimación adaptativa del próximo lavado (intervalo EWMA, tendencia y afinidad por día de la semana)
- Temas claro, oscuro y automático; trece paletas de acento encabezadas por Verdigrís, la paleta de la casa compartida con Project Mountain, más color dinámico de Android en dispositivos compatibles
- Navegación adaptativa (barra inferior en móviles, rail lateral en pantallas grandes)
- Widget de pantalla de inicio con el último y el próximo lavado y un botón de lavar hoy, más un atajo del lanzador que registra el lavado de hoy
- Persistencia local; exportación e importación de copias JSON versionadas, compartidas mediante el diálogo de compartir del sistema (las copias CSV de 1.0.x se siguen restaurando)
- Notificación opcional de recordatorio el día de lavado previsto
- Una nota y los productos utilizados, guardados con cada lavado
- Interfaz en inglés, español, alemán, francés, italiano y chino

## Formato de copia de seguridad

La exportación escribe `hair_wash_tracker_backup_YYYY-MM-DD.json` mediante el
diálogo de compartir del sistema:

```json
{
  "format": "hair-wash-tracker",
  "version": 2,
  "exportedAt": "2026-10-21T12:32:00.000",
  "events": [
    {
      "date": "2026-10-14T12:00:00.000",
      "note": "Sensación ligera",
      "products": ["Champú", "Mascarilla capilar"]
    },
    { "date": "2026-10-17T12:00:00.000" }
  ]
}
```

La versión 2 añade los campos opcionales `note` y `products` por lavado (solo
se escriben cuando un lavado los lleva). La importación lee ese sobre, el
sobre de la versión 1, y también restaura las dos formas que escribía la
1.0.0: una matriz JSON simple de objetos `{"date": ...}` y un CSV de una sola
columna con cabecera `Date`. El formato se detecta por el contenido, así que
un archivo renombrado se importa igual. Una restauración reemplaza todo el
historial; un archivo que no produce fechas, un sobre sin el marcador
`format` o una `version` más reciente que la aplicación instalada se rechaza
en lugar de cargar un historial parcial.

## Estadísticas

<p align="center">
  <img src="HairWashTracker/assets/readme_stats_light.png" width="45%" alt="Pantalla de estadísticas, tema claro">
  &nbsp;&nbsp;
  <img src="HairWashTracker/assets/readme_stats_dark.png" width="45%" alt="Pantalla de estadísticas, tema oscuro">
</p>

## Tecnologías

- Flutter / Dart, Material 3
- `provider` para la gestión del estado
- `table_calendar` para la vista del calendario
- `shared_preferences` para el almacenamiento local
- `dynamic_color` para el color dinámico de Android

## Empezando

Requiere Flutter 3.50.4 (Dart 3.14.4) o posterior.

```bash
git clone https://github.com/marodriguezd/HairWashTracker.git
cd HairWashTracker/HairWashTracker
flutter pub get
flutter run
```

La aplicación se abre en el calendario del mes actual.

La puerta de calidad es un solo comando, desde `HairWashTracker/`:

```bash
bash tool/gauntlet.sh
```

Comprueba el formato, ejecuta el analizador con los avisos como errores y
corre la suite completa de tests: los mismos pasos que ejecuta CI.

## Compatibilidad

- Android (minSdk 24, targetSdk 37)
- Icono adaptativo del lanzador incluido

## Licencia

Hair Wash Tracker — Copyright (C) 2026 Miguel Ángel Rodríguez Dalí (@marodriguezd)

GPL-3.0-only — consulta [LICENSE](LICENSE) para el texto completo.
