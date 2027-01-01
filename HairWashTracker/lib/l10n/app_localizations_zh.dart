// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'Hair Wash Tracker';

  @override
  String get navCalendar => '日历';

  @override
  String get navStats => '统计';

  @override
  String get navSettings => '设置';

  @override
  String get pageStatistics => '统计';

  @override
  String get tooltipDataMgmt => '数据管理';

  @override
  String get dataImport => '导入备份（JSON 或 CSV）';

  @override
  String get dataExport => '导出备份（JSON）';

  @override
  String get msgImported => '数据导入成功';

  @override
  String get msgExported => '数据导出成功';

  @override
  String get msgCleared => '所有数据已清除';

  @override
  String get msgImportError => '无法导入数据';

  @override
  String get msgExportError => '无法导出数据';

  @override
  String get msgClearError => '无法清除数据';

  @override
  String get dataTitle => '数据管理';

  @override
  String get dataExportDesc => '将全部记录保存为带版本号的 JSON 文件';

  @override
  String get dataImportDesc => '从 JSON 备份恢复；旧版本的 CSV 备份同样可用';

  @override
  String get dataClearAll => '清除所有数据';

  @override
  String get dataClearConfirm => '清除数据';

  @override
  String get dataClearDesc => '永久删除设备上所有已记录的洗发';

  @override
  String get dataClearTitle => '清除所有数据？';

  @override
  String get dataClearMsg => '此操作将永久删除所有已记录的洗发数据，且无法撤销。';

  @override
  String get dlgDelete => '删除';

  @override
  String get dlgCancel => '取消';

  @override
  String get setAppearance => '外观';

  @override
  String get setAccent => '强调色';

  @override
  String get setAccentSystem => '跟随系统';

  @override
  String get setAccentSystemDesc => '在 Android 12+ 上跟随壁纸，否则使用所选预设。';

  @override
  String get presetVerdigris => '铜绿';

  @override
  String get presetMocha => '摩卡';

  @override
  String get presetBlossom => '花开';

  @override
  String get presetMidnight => '午夜';

  @override
  String get presetDawn => '黎明';

  @override
  String get presetTwilight => '黄昏';

  @override
  String get presetForest => '森林';

  @override
  String get presetSunset => '日落';

  @override
  String get presetArctic => '北极';

  @override
  String get presetWarmCoral => '暖珊瑚色';

  @override
  String get presetLavender => '薰衣草紫';

  @override
  String get presetSage => '鼠尾草绿';

  @override
  String get presetOcean => '海洋蓝';

  @override
  String get themeLight => '浅色';

  @override
  String get themeDark => '深色';

  @override
  String get themeAuto => '自动';

  @override
  String get setLanguage => '语言';

  @override
  String get setLanguageDesc => '界面语言，或跟随系统。';

  @override
  String get setLangAuto => '自动（跟随系统）';

  @override
  String get setReminders => '提醒';

  @override
  String get setReminderWashDay => '在洗头日提醒我';

  @override
  String get setReminderDesc => '在预计洗头日发送一条通知。';

  @override
  String get setReminderTime => '提醒时间';

  @override
  String get aboutSection => '关于';

  @override
  String get aboutTitle => '关于 · 许可证';

  @override
  String get aboutOrigin =>
      'Hair Wash Tracker 是 Miguel Ángel Rodríguez Dalí (marodriguezd) 的原创应用。它是自由软件：您可以根据 GNU 通用公共许可证 v3.0 的条款重新分发和/或修改它，全文包含在本节中。随附的 Syne 字体另行采用 SIL 开放字体许可证 1.1。';

  @override
  String get aboutAppLicense => '应用许可证 (GPL-3.0)';

  @override
  String get aboutFontsTitle => '随附字体';

  @override
  String get aboutThirdParty => '第三方许可证';

  @override
  String get aboutThirdPartyDesc => '应用中包含的软件包和组件的许可证';

  @override
  String get aboutLoadError => '无法加载许可证文本。';

  @override
  String get notifWashDayBody => '今天是你预计的洗头日';

  @override
  String get dayNote => '备注';

  @override
  String get dayNoteHint => '这次洗头的可选备注';

  @override
  String get dayProducts => '使用的产品';

  @override
  String get dayProductsHint => '用逗号分隔，如洗发水、发膜';

  @override
  String get dayKind => '洗发类型';

  @override
  String get washKindSimple => '简单';

  @override
  String get washKindMask => '发膜';

  @override
  String get washKindTreatment => '深层护理';

  @override
  String get daySave => '保存';

  @override
  String get dayMarkWash => '标记为洗头';

  @override
  String get dayRemoveWash => '移除洗头记录';

  @override
  String get dayRemoveWashMsg => '这将删除这一天的洗头记录及其类型、备注和产品。';

  @override
  String get widgetLastWash => '上次洗发';

  @override
  String get widgetNextWash => '下次洗发';

  @override
  String get widgetWashToday => '今天洗发';

  @override
  String get widgetWashedToday => '今天已洗';

  @override
  String get widgetYesterday => '昨天';

  @override
  String widgetDaysAgo(int days) {
    return '$days 天前';
  }

  @override
  String widgetInDays(int days) {
    return '$days 天后';
  }

  @override
  String get widgetNoWashes => '还没有洗发记录';

  @override
  String get statsNextWash => '下次建议洗发';

  @override
  String get statsKeepLogging => '继续记录洗发';

  @override
  String get statsDueToday => '今天';

  @override
  String get statsDueTomorrow => '明天';

  @override
  String statsDueInDays(int days) {
    return '$days 天后';
  }

  @override
  String get confLow => '置信度低';

  @override
  String get confMedium => '置信度中';

  @override
  String get confHigh => '置信度高';

  @override
  String get statsCalcDesc => '根据你的 EWMA 模型和近期洗发节奏计算';

  @override
  String get statsCadence => '洗发节奏';

  @override
  String get statsInterval => '间隔';

  @override
  String get statsEwma => 'EWMA 节奏';

  @override
  String get statsTrend => '趋势';

  @override
  String get statsRecentPace => '近期节奏';

  @override
  String get statsAverage => '平均';

  @override
  String get statsMedian => '中位数';

  @override
  String get trendUp => '上升';

  @override
  String get trendDown => '下降';

  @override
  String get trendFlat => '稳定';

  @override
  String get statsVolume => '总量概览';

  @override
  String get statsAllTime => '累计';

  @override
  String get statsThisWeek => '本周';

  @override
  String get statsThisMonth => '本月';

  @override
  String get statsTreatedSection => '发膜与护理';

  @override
  String get statsTreatedTotal => '护理次数';

  @override
  String get statsTreatedInterval => '平均间隔';

  @override
  String get statsTreatedLast => '上一次';

  @override
  String get statsTreatedToday => '今天';

  @override
  String get statsTreatedYesterday => '昨天';

  @override
  String statsTreatedDaysAgo(int days) {
    return '$days 天前';
  }

  @override
  String get statsCurrentStreak => '当前连续记录';

  @override
  String get statsBestStreak => '最佳连续记录';

  @override
  String get statsStreakUnit => '次';

  @override
  String get statsIntervalChart => '间隔历史';

  @override
  String get statsIntervalsSummary => '洗发间隔（天）';

  @override
  String get monthTitle => '本月洗发次数';

  @override
  String get emptyNoWashes => '还没有洗发记录';

  @override
  String get emptyNoWashesMsg => '开始记录洗发，进度将显示在这里。';

  @override
  String get emptyAddFirst => '添加首次记录';
}
