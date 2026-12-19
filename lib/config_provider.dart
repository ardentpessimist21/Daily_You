// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui';
import 'package:daily_you/language_option.dart';
import 'package:daily_you/storage/secret_store.dart';
import 'package:daily_you/time_manager.dart';
import 'package:easy_debounce/easy_debounce.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:logging/logging.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Setting<T> {
  const Setting(this.key, this.defaultValue,
      {this.secure = false, this.secretStore = false});

  final String key;
  final T defaultValue;
  final bool secure;
  final bool secretStore;
}

class Settings {
  static const configVersion = Setting<String>("configVersion", "3");
  static const theme = Setting<String>("theme", "system");
  static const syncLogs = Setting<bool>("syncLogs", false);
  static const syncImages = Setting<bool>("syncImages", false);
  static const syncVideo = Setting<bool>("syncVideo", false);
  static const syncAudio = Setting<bool>("syncAudio", false);
  static const imageSyncFolderUri = Setting<String>("imageSyncFolderUri", "");
  static const videoSyncFolderUri = Setting<String>("videoSyncFolderUri", "");
  static const logSyncFolderUri = Setting<String>("logSyncFolderUri", "");
  static const audioSyncFolderUri = Setting<String>("audioSyncFolderUri", "");
  static const startingDayOfWeek =
      Setting<String>("startingDayOfWeek", "system");
  static const galleryPageViewMode =
      Setting<String>("galleryPageViewMode", "grid");
  static const veryHappyIcon = Setting<String>("veryHappyIcon", "☺️");
  static const happyIcon = Setting<String>("happyIcon", "🙂");
  static const neutralIcon = Setting<String>("neutralIcon", "😐");
  static const sadIcon = Setting<String>("sadIcon", "😕");
  static const verySadIcon = Setting<String>("verySadIcon", "😔");
  static const followSystemColor = Setting<bool>("followSystemColor", true);
  static const accentColor = Setting<int>("accentColor", 0xff62A0EA);
  static const dailyReminders = Setting<bool>("dailyReminders", false);
  static const setReminderTime = Setting<bool>("setReminderTime", false);
  static const scheduledReminderHour =
      Setting<int>("scheduledReminderHour", 12);
  static const scheduledReminderMinute =
      Setting<int>("scheduledReminderMinute", 0);
  static const reminderStartHour = Setting<int>("reminderStartHour", 9);
  static const reminderStartMinute = Setting<int>("reminderStartMinute", 0);
  static const reminderEndHour = Setting<int>("reminderEndHour", 21);
  static const reminderEndMinute = Setting<int>("reminderEndMinute", 0);
  static const alwaysRemind = Setting<bool>("alwaysRemind", false);
  static const onThisDayNotifications =
      Setting<bool>("onThisDayNotifications", false);
  static const onThisDayNotificationHour =
      Setting<int>("onThisDayNotificationHour", 12);
  static const onThisDayNotificationMinute =
      Setting<int>("onThisDayNotificationMinute", 0);
  static const dismissedNotificationOnboarding =
      Setting<bool>("dismissedNotificationOnboarding", false);
  static const defaultTemplate = Setting<int>("defaultTemplate", -1);
  static const imageQualityLevel =
      Setting<String>("imageQualityLevel", ImageQuality.medium);
  static const audioQualityLevel =
      Setting<String>("audioQualityLevel", AudioQuality.medium);
  static const videoQualityLevel =
      Setting<String>("videoQualityLevel", VideoQuality.medium);
  static const suppressLargeAttachmentWarning =
      Setting<bool>("suppressLargeAttachmentWarning", false);
  static const overrideLanguage =
      Setting<Map<String, dynamic>?>("overrideLanguage", null);
  static const showFlashbacks = Setting<bool>("showFlashbacks", true);
  static const excludeBadDaysFromFlashbacks =
      Setting<bool>("excludeBadDaysFromFlashbacks", false);
  static const showflashbackYearsAgo =
      Setting<bool>("showflashbackYearsAgo", true);
  static const showflashback6MonthsAgo =
      Setting<bool>("showflashback6MonthsAgo", true);
  static const showflashback1MonthAgo =
      Setting<bool>("showflashback1MonthAgo", true);
  static const showflashback1WeekAgo =
      Setting<bool>("showflashback1WeekAgo", true);
  static const showflashbackGoodDay =
      Setting<bool>("showflashbackGoodDay", true);
  static const showflashbackRandomDay =
      Setting<bool>("showflashbackRandomDay", true);
  static const hideImagesInGallery =
      Setting<bool>("hideImagesInGallery", false);
  static const hideImagesInCalendar =
      Setting<bool>("hideImagesInCalendar", false);
  static const hideImagesInFlashbacks =
      Setting<bool>("hideImagesInFlashbacks", false);
  static const timelineShowFullEntries =
      Setting<bool>("timelineShowFullEntries", false);
  static const homeGreetingEnabled = Setting<bool>("homeGreetingEnabled", true);
  static const homeGreetingName = Setting<String>("homeGreetingName", "");
  static const homeGreetingStyle =
      Setting<String>("homeGreetingStyle", "classic");
  static const homeGreetingLastLine =
      Setting<String>("homeGreetingLastLine", "");
  // Profile (Update P): birthday as yyyy-MM-dd, and the first-run screens
  // still to show on a new journal
  static const profileBirthday = Setting<String>("profileBirthday", "");
  static const profileSetupPending =
      Setting<bool>("profileSetupPending", false);
  // Home profile header (3.7.0.80): on/off, and the picture and cover
  // (file names, crop, which icons sit on light parts of the cover) as JSON
  static const profileHeaderEnabled =
      Setting<bool>("profileHeaderEnabled", true);
  static const profilePhotos = Setting<String>("profilePhotos", "{}");
  static const flashbackStyle = Setting<String>("flashbackStyle", "cards");
  static const flashbackIconSeenDay =
      Setting<String>("flashbackIconSeenDay", "");

  /// The header's Streak, Great Days and Logs as last shown ("s,g,l"), so a
  /// rise plays its roll + "+1" animation once (3.7.0.82).
  static const profileStatsShown = Setting<String>("profileStatsShown", "");
  static const editorToolbarOrder = Setting<String>("editorToolbarOrder", "");
  static const editorToolbarHidden = Setting<String>("editorToolbarHidden", "");
  static const editorPopupItems =
      Setting<String>("editorPopupItems", "default");
  static const editorCustomButtons =
      Setting<String>("editorCustomButtons", "[]");
  static const editorButtonActions =
      Setting<String>("editorButtonActions", "{}");
  static const writingPrompts = Setting<bool>("writingPrompts", true);
  static const allowFutureEntries = Setting<bool>("allowFutureEntries", false);
  static const savedPlaces = Setting<String>("savedPlaces", "[]");
  static const justifyText = Setting<bool>("justifyText", true);
  static const showLocationButtons = Setting<bool>("showLocationButtons", true);
  static const timelineOldestFirst =
      Setting<bool>("timelineOldestFirst", false);
  static const selectionActionsHidden =
      Setting<String>("selectionActionsHidden", "[]");
  static const quickFilterPins = Setting<String>("quickFilterPins", "[]");
  static const quickFiltersCompact =
      Setting<bool>("quickFiltersCompact", false);

  /// Gallery filter pill row folded to icons only (3.7.0.64).
  static const galleryFilterIconsOnly =
      Setting<bool>("galleryFilterIconsOnly", false);

  /// One-time tips in the Gallery's Date picker (3.7.0.64).
  static const filterYearTipSeen = Setting<bool>("filterYearTipSeen", false);
  static const filterMonthTipSeen = Setting<bool>("filterMonthTipSeen", false);

  /// Where the scrolling editor toolbar was left (3.7.0.64), in pixels.
  static const editorToolbarScroll = Setting<int>("editorToolbarScroll", 0);
  static const addTagsPins = Setting<String>("addTagsPins", "[]");
  static const addTagsPinsCompact = Setting<bool>("addTagsPinsCompact", false);
  static const addTagsSortMode = Setting<String>("addTagsSortMode", "usage");
  static const lastDismissedSupportBannerDate =
      Setting<String?>("lastDismissedSupportBannerDate", null);
  static const calendarShowMood = Setting<bool>("calendarShowMood", true);
  // Mood-coloured calendar (3.7.0.57): fill calendar days with their mood
  // colour, and each mood's colour (ARGB) and name ("" = default name)
  static const calendarMoodColors = Setting<bool>("calendarMoodColors", true);
  static const moodColorVeryPleasant =
      Setting<int>("moodColorVeryPleasant", 0xFF43A047);
  static const moodColorPleasant =
      Setting<int>("moodColorPleasant", 0xFF7CB342);
  static const moodColorNeutral = Setting<int>("moodColorNeutral", 0xFFFBC02D);
  static const moodColorUnpleasant =
      Setting<int>("moodColorUnpleasant", 0xFFF4511E);
  static const moodColorVeryUnpleasant =
      Setting<int>("moodColorVeryUnpleasant", 0xFFE53935);
  static const moodNameVeryPleasant =
      Setting<String>("moodNameVeryPleasant", "");
  static const moodNamePleasant = Setting<String>("moodNamePleasant", "");
  static const moodNameNeutral = Setting<String>("moodNameNeutral", "");
  static const moodNameUnpleasant = Setting<String>("moodNameUnpleasant", "");
  static const moodNameVeryUnpleasant =
      Setting<String>("moodNameVeryUnpleasant", "");
  // Quick entry (Update Q): the pinned notification, and whether the sheet
  // stays open (and clears) after Save/Add
  static const quickEntryNotification =
      Setting<bool>("quickEntryNotification", false);
  static const quickEntryKeepOpen = Setting<bool>("quickEntryKeepOpen", false);
  // Floating button (Update F)
  static const floatingButton = Setting<bool>("floatingButton", false);
  static const floatingOpacity = Setting<int>("floatingOpacity", 80);
  static const floatingHideDnd = Setting<bool>("floatingHideDnd", true);
  static const floatingBringBack =
      Setting<String>("floatingBringBack", "unlock");
  static const floatingBadge = Setting<bool>("floatingBadge", true);
  static const floatingBadgeTimes = Setting<int>("floatingBadgeTimes", 1);
  static const floatingBadgeMode =
      Setting<String>("floatingBadgeMode", "random");
  static const floatingBadgeStart = Setting<int>("floatingBadgeStart", 540);
  static const floatingBadgeEnd = Setting<int>("floatingBadgeEnd", 1260);
  static const floatingNudge = Setting<bool>("floatingNudge", true);
  // 3.7.0.85: how far in the button can be grabbed, and moving it above an
  // open keyboard
  static const floatingTouchArea = Setting<String>("floatingTouchArea", "wide");
  static const floatingAboveKeyboard =
      Setting<bool>("floatingAboveKeyboard", true);
  // Writing prompt packs and the last prompts shown (3.7.0.85)
  static const promptPackTime = Setting<bool>("promptPackTime", true);
  static const promptPackGratitude = Setting<bool>("promptPackGratitude", true);
  static const promptPackWork = Setting<bool>("promptPackWork", false);
  static const promptPackHealth = Setting<bool>("promptPackHealth", false);
  static const promptPackReflection =
      Setting<bool>("promptPackReflection", true);
  static const promptPackQuotes = Setting<bool>("promptPackQuotes", false);
  static const recentPrompts = Setting<String>("recentPrompts", "");
  static const calendarTagOverlay = Setting<int?>("calendarTagOverlay", null);
  static const calendarSystem = Setting<String>("calendarSystem", "system");
  static const moodOverTimeGrouping =
      Setting<String?>("moodOverTimeGrouping", null);
  static const moodOverTimeSmoothing =
      Setting<bool>("moodOverTimeSmoothing", true);
  static const statsRange = Setting<String>("statsRange", "allTime");
  static const statsSubject = Setting<String>("statsSubject", "mood");
  // Statistics counts (3.7.0.48): how many times the "Tap a count" hint
  // has shown (3 = never again), and Most used words' List or Cloud
  static const statsTapHintShown = Setting<int>("statsTapHintShown", 0);
  static const statsWordsView = Setting<String>("statsWordsView", "list");
  // Statistics tag tiles (3.7.0.76): "mostUsed" or "mine", and My tags as
  // JSON {"tags":[ids],"updated":ms}; mirrored to the sync folder
  static const statsTagTiles = Setting<String>("statsTagTiles", "mostUsed");
  static const statsMyTags = Setting<String>("statsMyTags", "");
  // Sync copies (3.7.0.76): names of copies already reviewed (JSON list)
  static const syncCopiesReviewed = Setting<String>("syncCopiesReviewed", "");
  // Syncthing (3.7.0.86): this device's Syncthing, kept out of backups
  // since each device has its own address, key and folder
  static const syncthingAddress =
      Setting<String>("syncthingAddress", "127.0.0.1:8384", secure: true);
  static const syncthingApiKey =
      Setting<String>("syncthingApiKey", "", secure: true, secretStore: true);
  static const syncthingFolderId =
      Setting<String>("syncthingFolderId", "", secure: true);
  static const syncWaitOnOpen =
      Setting<bool>("syncWaitOnOpen", true, secure: true);
  static const syncSendAfterSave =
      Setting<bool>("syncSendAfterSave", true, secure: true);
  static const syncEditingLock =
      Setting<bool>("syncEditingLock", true, secure: true);
  static const syncAutoMerge =
      Setting<bool>("syncAutoMerge", true, secure: true);
  static const tagPickerSortMode =
      Setting<String>("tagPickerSortMode", "manual");
  static const requirePassword =
      Setting<bool>("requirePassword", false, secure: true);
  static const biometricUnlock =
      Setting<bool>("biometricUnlock", false, secure: true);
  static const passwordHash =
      Setting<String>("passwordHash", "", secure: true, secretStore: true);
  static const recoveryCodeHash =
      Setting<String>("recoveryCodeHash", "", secure: true, secretStore: true);
  static const passwordIsPin =
      Setting<bool>("passwordIsPin", false, secure: true);
  static const backupPasswordEnabled =
      Setting<bool>("backupPasswordEnabled", false, secure: true);
  static const backupPassword =
      Setting<String>("backupPassword", "", secure: true, secretStore: true);
  static const autoBackupEnabled = Setting<bool>("autoBackupEnabled", false);
  static const autoBackupLocationUri =
      Setting<String>("autoBackupLocationUri", "");
  // Where the Backup button saves, picked on the first backup (3.7.0.39)
  static const backupLocationUri = Setting<String>("backupLocationUri", "");
  static const autoBackupInterval =
      Setting<String>("autoBackupInterval", "weekly");
  static const autoBackupRequireCharging =
      Setting<bool>("autoBackupRequireCharging", false);
  static const autoBackupMaxCount = Setting<int>("autoBackupMaxCount", 3);
  static const lastBackup = Setting<String>("lastBackup", "", secure: true);
  static const lastAutoBackup =
      Setting<String>("lastAutoBackup", "", secure: true);

  static const List<Setting<Object?>> all = [
    configVersion,
    theme,
    syncLogs,
    logSyncFolderUri,
    syncImages,
    syncVideo,
    syncAudio,
    imageSyncFolderUri,
    videoSyncFolderUri,
    audioSyncFolderUri,
    startingDayOfWeek,
    galleryPageViewMode,
    veryHappyIcon,
    happyIcon,
    neutralIcon,
    sadIcon,
    verySadIcon,
    followSystemColor,
    accentColor,
    dailyReminders,
    setReminderTime,
    scheduledReminderHour,
    scheduledReminderMinute,
    reminderStartHour,
    reminderStartMinute,
    reminderEndHour,
    reminderEndMinute,
    alwaysRemind,
    onThisDayNotifications,
    onThisDayNotificationHour,
    onThisDayNotificationMinute,
    dismissedNotificationOnboarding,
    defaultTemplate,
    imageQualityLevel,
    audioQualityLevel,
    videoQualityLevel,
    suppressLargeAttachmentWarning,
    overrideLanguage,
    showFlashbacks,
    excludeBadDaysFromFlashbacks,
    showflashbackYearsAgo,
    showflashback6MonthsAgo,
    showflashback1MonthAgo,
    showflashback1WeekAgo,
    showflashbackGoodDay,
    showflashbackRandomDay,
    hideImagesInGallery,
    hideImagesInCalendar,
    hideImagesInFlashbacks,
    timelineShowFullEntries,
    timelineOldestFirst,
    selectionActionsHidden,
    quickFilterPins,
    quickFiltersCompact,
    galleryFilterIconsOnly,
    filterYearTipSeen,
    filterMonthTipSeen,
    editorToolbarScroll,
    addTagsPins,
    addTagsPinsCompact,
    addTagsSortMode,
    homeGreetingEnabled,
    homeGreetingName,
    homeGreetingStyle,
    homeGreetingLastLine,
    profileBirthday,
    profileSetupPending,
    profileHeaderEnabled,
    profilePhotos,
    flashbackStyle,
    flashbackIconSeenDay,
    profileStatsShown,
    editorToolbarOrder,
    editorToolbarHidden,
    editorPopupItems,
    editorCustomButtons,
    editorButtonActions,
    writingPrompts,
    allowFutureEntries,
    savedPlaces,
    showLocationButtons,
    justifyText,
    lastDismissedSupportBannerDate,
    calendarShowMood,
    calendarMoodColors,
    moodColorVeryPleasant,
    moodColorPleasant,
    moodColorNeutral,
    moodColorUnpleasant,
    moodColorVeryUnpleasant,
    moodNameVeryPleasant,
    moodNamePleasant,
    moodNameNeutral,
    moodNameUnpleasant,
    moodNameVeryUnpleasant,
    quickEntryNotification,
    quickEntryKeepOpen,
    floatingButton,
    floatingOpacity,
    floatingHideDnd,
    floatingBringBack,
    floatingBadge,
    floatingBadgeTimes,
    floatingBadgeMode,
    floatingBadgeStart,
    floatingBadgeEnd,
    floatingNudge,
    floatingTouchArea,
    floatingAboveKeyboard,
    promptPackTime,
    promptPackGratitude,
    promptPackWork,
    promptPackHealth,
    promptPackReflection,
    promptPackQuotes,
    recentPrompts,
    calendarTagOverlay,
    calendarSystem,
    moodOverTimeGrouping,
    moodOverTimeSmoothing,
    statsRange,
    statsSubject,
    statsTapHintShown,
    statsWordsView,
    statsTagTiles,
    statsMyTags,
    syncCopiesReviewed,
    syncthingAddress,
    syncthingApiKey,
    syncthingFolderId,
    syncWaitOnOpen,
    syncSendAfterSave,
    syncEditingLock,
    syncAutoMerge,
    tagPickerSortMode,
    requirePassword,
    biometricUnlock,
    passwordHash,
    recoveryCodeHash,
    passwordIsPin,
    backupPasswordEnabled,
    backupPassword,
    autoBackupEnabled,
    autoBackupLocationUri,
    backupLocationUri,
    autoBackupInterval,
    autoBackupRequireCharging,
    autoBackupMaxCount,
    lastBackup,
    lastAutoBackup,
  ];

  static const moodIcons = <int, Setting<String>>{
    2: veryHappyIcon,
    1: happyIcon,
    0: neutralIcon,
    -1: sadIcon,
    -2: verySadIcon,
  };
}

class ImageQuality {
  static const String noCompression = "noCompression";
  static const String high = "high";
  static const String medium = "medium";
  static const String low = "low";
}

class AudioQuality {
  static const String high = "high";
  static const String medium = "medium";
  static const String low = "low";
}

class VideoQuality {
  static const String high = "high";
  static const String medium = "medium";
  static const String low = "low";
}

class ConfigProvider with ChangeNotifier {
  static final ConfigProvider instance = ConfigProvider._init();

  ConfigProvider._init();

  final Logger _logger = Logger('ConfigProvider');

  String configFilePath = '';

  Map<String, dynamic> _config = {};

  static final Set<String> _secureKeys = {
    for (final setting in Settings.all)
      if (setting.secure) setting.key,
  };

  static final imageQualityCompressionMapping = {
    ImageQuality.noCompression: 100,
    ImageQuality.high: 90,
    ImageQuality.medium: 80,
    ImageQuality.low: 75,
  };

  static final imageQualityMaxSizeMapping = {
    ImageQuality.noCompression: null,
    ImageQuality.high: 2100.0,
    ImageQuality.medium: 1600.0,
    ImageQuality.low: 1024.0,
  };

  static final audioQualityBitRateMapping = {
    AudioQuality.low: 32000,
    AudioQuality.medium: 64000,
    AudioQuality.high: 128000,
  };

  static const audioSampleRate = 44100;

  static final audioQualityChannelsMapping = {
    AudioQuality.low: 1,
    AudioQuality.medium: 1,
    AudioQuality.high: 2,
  };

  T get<T>(Setting<T> setting) {
    final value = _config[setting.key];
    return value is T ? value : setting.defaultValue;
  }

  Future<void> set<T>(Setting<T> setting, T value) async {
    _config[setting.key] = value;
    notifyListeners();

    if (setting.secretStore) {
      await SecretStore.instance.write(setting.key, json.encode(value));
    } else if (setting.secure) {
      final prefs = await SharedPreferences.getInstance();
      // Store as JSON for type safety
      await prefs.setString(setting.key, json.encode(value));
    } else {
      await writeConfig();
    }
  }

  Future<void> init() async {
    initializeDateFormatting();

    final dbPath = await getApplicationSupportDirectory();
    if (!dbPath.existsSync()) dbPath.createSync(recursive: true);
    configFilePath = join(dbPath.path, 'config.json');

    if (Platform.isAndroid) {
      await _migrateConfigFromExternalStorage(dbPath);
    }

    await readConfig();
    await loadSecureConfig();
    await migrateSecretToSecretStore(Settings.passwordHash);
    await loadSecretStoreConfig();
    await migrateSyncSettings();
    await _pruneUnknownKeys();
  }

  Future<void> _migrateConfigFromExternalStorage(Directory newDir) async {
    final newFile = File(join(newDir.path, 'config.json'));
    if (newFile.existsSync()) return;

    final oldDir = await getExternalStorageDirectory();
    if (oldDir == null) return;
    final oldFile = File(join(oldDir.path, 'config.json'));
    if (!oldFile.existsSync()) return;

    // Never let a migration failure abort startup; settings fall back to
    // defaults via readConfig() if the config can't be moved.
    try {
      _logger
          .info('Config migration started: ${oldFile.path} -> ${newFile.path}');
      await oldFile.copy(newFile.path);
      if (newFile.existsSync() && newFile.lengthSync() > 0) {
        await oldFile.delete();
        _logger.info('Config migration finished successfully');
      } else {
        _logger.severe(
            'Config migration failed: copied file missing or empty, kept original');
      }
    } catch (error, stackTrace) {
      _logger.severe('Config migration failed', error, stackTrace);
    }
  }

  Future<void> migrateSyncSettings() async {
    if (_config[Settings.configVersion.key] ==
        Settings.configVersion.defaultValue) {
      return;
    }

    final logFolder = _legacyFolder('useExternalDb', 'externalDbUri');
    final imageFolder = _legacyFolder('useExternalImg', 'externalImgUri');
    if (logFolder != null) {
      _config[Settings.logSyncFolderUri.key] = logFolder;
      _config[Settings.syncLogs.key] = true;
      _config[Settings.syncVideo.key] = true;
      _config[Settings.syncAudio.key] = true;
    }
    if (imageFolder != null) {
      _config[Settings.syncImages.key] = true;
      _config[Settings.imageSyncFolderUri.key] = imageFolder;
    }

    _config[Settings.configVersion.key] = Settings.configVersion.defaultValue;
    await writeConfig();
  }

  String? _legacyFolder(String enabledKey, String uriKey) {
    final uri = _config[uriKey];
    return _config[enabledKey] == true && uri is String && uri.isNotEmpty
        ? uri
        : null;
  }

  Future<void> _pruneUnknownKeys() async {
    final declaredKeys = {for (final setting in Settings.all) setting.key};
    final unknownKeys =
        _config.keys.where((key) => !declaredKeys.contains(key)).toList();
    if (unknownKeys.isEmpty) return;

    _config.removeWhere((key, _) => unknownKeys.contains(key));
    await writeConfig();
  }

  Future<void> loadSecureConfig() async {
    final prefs = await SharedPreferences.getInstance();
    for (final setting in Settings.all
        .where((setting) => setting.secure && !setting.secretStore)) {
      final stored = prefs.getString(setting.key);
      if (stored == null) {
        _config[setting.key] = setting.defaultValue;
        // Store as JSON for type safety
        await prefs.setString(setting.key, json.encode(setting.defaultValue));
        continue;
      }
      _decodeInto(setting, stored);
    }
  }

  Future<void> loadSecretStoreConfig() async {
    final prefs = await SharedPreferences.getInstance();
    for (final setting
        in Settings.all.where((setting) => setting.secretStore)) {
      final stored =
          await _readSecret(setting.key) ?? prefs.getString(setting.key);
      if (stored == null) {
        _config[setting.key] = setting.defaultValue;
        continue;
      }
      _decodeInto(setting, stored);
    }
  }

  Future<String?> _readSecret(String key) async {
    try {
      return await SecretStore.instance.read(key);
    } catch (error, stackTrace) {
      _logger.warning(
          'Could not read $key from secret storage', error, stackTrace);
      return null;
    }
  }

  void _decodeInto(Setting<Object?> setting, String stored) {
    try {
      _config[setting.key] = json.decode(stored);
    } catch (error, stackTrace) {
      _logger.warning('${setting.key} is not valid JSON, reading it raw', error,
          stackTrace);
      _config[setting.key] = stored;
    }
  }

  Future<void> migrateSecretToSecretStore(Setting<Object?> setting) async {
    final prefs = await SharedPreferences.getInstance();
    if (await _readSecret(setting.key) != null) return;

    final legacyValue = prefs.getString(setting.key);
    if (legacyValue == null) return;

    try {
      await SecretStore.instance.write(setting.key, legacyValue);
      if (await SecretStore.instance.read(setting.key) == legacyValue) {
        await prefs.remove(setting.key);
      } else {
        _logger
            .severe('Secret migration verification failed for ${setting.key}');
      }
    } catch (error, stackTrace) {
      _logger.severe(
          'Secret migration failed for ${setting.key}', error, stackTrace);
    }
  }

  Future<void> readConfig() async {
    final configFile = File(configFilePath);

    if (!await configFile.exists()) {
      _config = {};
      return;
    }

    try {
      final content = await configFile.readAsString();
      final decoded = json.decode(content);

      if (decoded is Map<String, dynamic>) {
        _config = decoded;
      } else {
        throw const FormatException('Config is not a map');
      }
    } catch (error, stackTrace) {
      // Corrupted config: reset to defaults
      _logger.severe('Config could not be read, falling back to defaults',
          error, stackTrace);
      _config = {};
    }
  }

  /// The save in progress; the next one waits for it (Update D), so two
  /// saves never write and rename `config.json.tmp` at the same time.
  Future<void> _saving = Future.value();

  Future<void> writeConfig() async {
    EasyDebounce.debounce("save-config", Duration(seconds: 1), () {
      _saving = _saving.then((_) => _saveNow()).catchError((Object error) {
        _logger.warning('Settings could not be saved', error);
      });
    });
  }

  Future<void> _saveNow() async {
    final filteredConfig = Map<String, dynamic>.from(_config)
      ..removeWhere((key, _) => _secureKeys.contains(key));

    final tempFile = File('$configFilePath.tmp');

    final jsonString = json.encode(filteredConfig);

    await tempFile.writeAsString(jsonString, flush: true);
    await tempFile.rename(configFilePath);
  }

  /// Name of the settings file inside a backup.
  static const String backupSettingsFileName = 'settings.json';

  /// Settings that stay out of backups: passwords and app lock, and
  /// anything tied to this device (sync and auto-backup folders, and the
  /// switches that need them), plus bookkeeping.
  static final Set<String> _notBackedUp = {
    ..._secureKeys,
    Settings.configVersion.key,
    Settings.syncLogs.key,
    Settings.syncImages.key,
    Settings.syncVideo.key,
    Settings.syncAudio.key,
    Settings.logSyncFolderUri.key,
    Settings.imageSyncFolderUri.key,
    Settings.videoSyncFolderUri.key,
    Settings.audioSyncFolderUri.key,
    Settings.autoBackupEnabled.key,
    Settings.autoBackupLocationUri.key,
    // A folder link only works on the phone it was picked on
    Settings.backupLocationUri.key,
  };

  /// The settings a backup carries, as saved in its settings file.
  Map<String, dynamic> settingsForBackup() {
    final declared = {for (final setting in Settings.all) setting.key};
    return {
      for (final entry in _config.entries)
        if (declared.contains(entry.key) && !_notBackedUp.contains(entry.key))
          entry.key: entry.value,
    };
  }

  /// Applies settings from a backup's settings file. Unknown keys and
  /// settings that never go in backups are ignored. Returns how many
  /// settings were applied.
  Future<int> restoreSettingsFromBackup(Object? saved) async {
    if (saved is! Map) return 0;
    final declared = {for (final setting in Settings.all) setting.key};
    var applied = 0;
    for (final entry in saved.entries) {
      final key = entry.key;
      if (key is! String ||
          !declared.contains(key) ||
          _notBackedUp.contains(key)) {
        continue;
      }
      _config[key] = entry.value;
      applied++;
    }
    if (applied > 0) {
      notifyListeners();
      await writeConfig();
    }
    return applied;
  }

  bool is24HourFormat() {
    if (PlatformDispatcher.instance.alwaysUse24HourFormat) return true;
    String formattedTime =
        DateFormat.jm(PlatformDispatcher.instance.locale.toString())
            .format(DateTime.now());
    // If the output contains text, it's a 12-hour format
    return !formattedTime.contains(RegExp(r'[A-Za-z]'));
  }

  int getFirstDayOfWeekIndex(BuildContext context) {
    final startingDay = get(Settings.startingDayOfWeek);
    if (startingDay == 'system') {
      return DateFormat.yMd(TimeManager.currentLocale(context))
          .dateSymbols
          .FIRSTDAYOFWEEK;
    } else {
      return TimeManager.dayOfWeekIndexMapping.keys.firstWhere(
          (k) => TimeManager.dayOfWeekIndexMapping[k] == startingDay);
    }
  }

  Locale? getOverrideLanguage() {
    LanguageOption? currentOverride =
        LanguageOption.fromJsonOrNull(get(Settings.overrideLanguage));
    if (currentOverride != null) {
      return currentOverride.toLocale();
    }
    return null;
  }
}
