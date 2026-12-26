<div align="center">
  <img src="HairWashTracker/assets/icon.png" alt="Hair Wash Tracker 徽标" height="96" />
</div>

# Hair Wash Tracker

[![许可证：GPL-3.0-only](https://img.shields.io/badge/许可证-GPL--3.0--only-blue.svg)](LICENSE)

[English version](README.md) · [Versión en español](README_ES.md) · [Deutsche Version](README_DE.md) · [Version française](README_FR.md) · [Versione italiana](README_IT.md) · 中文版

本地优先的 Flutter 洗发记录应用。在日历上记录洗发日期，查看按周和按月
统计，并获得下次建议洗发的自适应预测。无需账号，无需云端：数据保留在
设备本地。

<p align="center">
  <img src="HairWashTracker/assets/readme_home_light.png" width="45%" alt="主页，浅色主题">
  &nbsp;&nbsp;
  <img src="HairWashTracker/assets/readme_home_dark.png" width="45%" alt="主页，深色主题">
</p>

## 下载

从[发布页面](https://github.com/marodriguezd/HairWashTracker/releases)下载 APK 并安装到 Android 设备上。从源码构建见[快速开始](#快速开始)。当前稳定版为 1.4.1；最新预发布版为 1.5.0。

## 功能

- 可交互的月历；点按某天即可记录或删除一次洗发
- 根据已记录历史预测洗发日期
- 按周、按月和总计的洗发计数
- 当前和最佳洗发连续纪录，以及最近洗发间隔的柱状图
- 自适应预测下次洗发（EWMA 间隔、趋势、星期偏好）
- 浅色、深色和跟随系统主题；十三种强调色调色板，以与 Project Mountain
  共享的品牌调色板铜绿为首，在受支持的设备上支持 Android 动态取色
- 自适应导航（手机底部栏，大屏侧边栏）
- 主屏幕小部件，显示上次/下次洗发和“今天洗发”按钮，以及一个记录今天洗发的启动器快捷方式
- 本地持久化；通过系统分享面板导出和恢复带版本号的 JSON 备份（1.0.x 的 CSV 备份仍可导入）
- 可选的提醒通知，在预测的洗发日发送
- 每次洗发可保存一条备注和所用产品
- 界面提供英语、西班牙语、德语、法语、意大利语和中文

## 备份格式

导出通过系统分享面板写入 `hair_wash_tracker_backup_YYYY-MM-DD.json`：

```json
{
  "format": "hair-wash-tracker",
  "version": 2,
  "exportedAt": "2026-10-21T12:32:00.000",
  "events": [
    {
      "date": "2026-10-14T12:00:00.000",
      "note": "感觉很轻盈",
      "products": ["洗发水", "发膜"]
    },
    { "date": "2026-10-17T12:00:00.000" }
  ]
}
```

版本 2 为每次洗发增加了可选的 `note` 和 `products` 字段（仅在某次洗发
带有这些信息时才写入）。导入会读取该信封、版本 1 的信封，还能恢复 1.0.0
写入的两种形式：`{"date": ...}` 对象的纯 JSON 数组，以及带 `Date` 表头的
单列 CSV。格式根据内容识别，因此重命名后的文件仍可导入。恢复会替换整个
历史记录；若文件没有产生任何日期、信封缺少 `format` 标记，或声明的 `version`
比已安装的版本更新，则会被拒绝，而不会加载部分历史记录。

## 统计

<p align="center">
  <img src="HairWashTracker/assets/readme_stats_light.png" width="45%" alt="统计页，浅色主题">
  &nbsp;&nbsp;
  <img src="HairWashTracker/assets/readme_stats_dark.png" width="45%" alt="统计页，深色主题">
</p>

## 技术栈

- Flutter / Dart, Material 3
- `provider` 状态管理
- `table_calendar` 日历视图
- `shared_preferences` 本地存储
- `dynamic_color` Android 动态主题

## 快速开始

需要 Flutter 3.50.4（Dart 3.14.4）或更高版本。

```bash
git clone https://github.com/marodriguezd/HairWashTracker.git
cd HairWashTracker/HairWashTracker
flutter pub get
flutter run
```

应用打开后显示当前月份的日历。

质量门禁只有一个命令，在 `HairWashTracker/` 目录下运行：

```bash
bash tool/gauntlet.sh
```

它检查格式、以错误级别运行分析器（info 和警告均视为错误），并运行完整的测试套件——与 CI 执行的步骤相同。

## 兼容性

- Android（minSdk 24，targetSdk 37）
- 包含自适应启动器图标

## 许可证

Hair Wash Tracker — Copyright (C) 2026 Miguel Ángel Rodríguez Dalí (@marodriguezd)

GPL-3.0-only——全文见 [LICENSE](LICENSE)。
