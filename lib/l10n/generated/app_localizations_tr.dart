// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Daily You';

  @override
  String get dailyReminderTitle => 'Bugünü Kayıtla!';

  @override
  String get dailyReminderDescription => 'Günlük kaydı oluştur…';

  @override
  String get actionTakePhoto => 'Fotoğraf çek';

  @override
  String get actionTakeVideo => 'Take video';

  @override
  String get actionRecordAudio => 'Record audio';

  @override
  String get actionAddImage => 'Add image';

  @override
  String get actionAddVideo => 'Add video';

  @override
  String get actionAddAudio => 'Add audio';

  @override
  String get actionToday => 'Bugün';

  @override
  String get actionOtherDay => 'Başka gün';

  @override
  String get pageHomeTitle => 'Ana';

  @override
  String get jumpToMonthTitle => 'Aya git';

  @override
  String get jumpToLogTitle => 'Günlüğe git';

  @override
  String get flashbacksTitle => 'Geçmiş';

  @override
  String get settingsFlashbacksExcludeBadDays => 'Kötü günleri çıkar';

  @override
  String get flaskbacksEmpty => 'Henüz Geçmiş Yok…';

  @override
  String get flashbackGoodDay => 'İyi Bir Gün';

  @override
  String get flashbackRandomDay => 'Rastgele Bir Gün';

  @override
  String flashbackWeek(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hafta önce',
      one: '$count hafta önce',
    );
    return '$_temp0';
  }

  @override
  String flashbackMonth(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ay önce',
      one: '$count ay önce',
    );
    return '$_temp0';
  }

  @override
  String flashbackYear(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count yıl önce',
      one: '$count yıl önce',
    );
    return '$_temp0';
  }

  @override
  String get flashbackOnThisDay => 'Bu Günde';

  @override
  String get pageGalleryTitle => 'Galeri';

  @override
  String get searchLogsHint => 'Kayıt Ara…';

  @override
  String logCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kayıt',
      one: '$count kayıt',
    );
    return '$_temp0';
  }

  @override
  String dayCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün',
      one: '$count gün',
    );
    return '$_temp0';
  }

  @override
  String wordCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sözcük',
      one: '$count sözcük',
    );
    return '$_temp0';
  }

  @override
  String get noLogs => 'Kayıt yok…';

  @override
  String get noResults => 'No Results…';

  @override
  String get sortDateTitle => 'Tarih';

  @override
  String get sortOrderAscendingTitle => 'Artan';

  @override
  String get sortOrderDescendingTitle => 'Azalan';

  @override
  String get pageStatisticsTitle => 'Sayımlama';

  @override
  String get statisticsNotEnoughData => 'Yeterli veri yok…';

  @override
  String get statisticsRangeOneMonth => '1 ay';

  @override
  String get statisticsRangeSixMonths => '6 ay';

  @override
  String get statisticsRangeOneYear => '1 yıl';

  @override
  String get statisticsRangeAllTime => 'Tüm Zamanlar';

  @override
  String chartSummaryTitle(Object tag) {
    return '$tag Özeti';
  }

  @override
  String chartByDayTitle(Object tag) {
    return 'Günlük $tag';
  }

  @override
  String chartOverTimeTitle(Object tag) {
    return '$tag Zaman İçerisinde';
  }

  @override
  String get chartGroupingLabel => 'Gruplama ölçütü';

  @override
  String get chartGroupingDay => 'Gün';

  @override
  String get chartGroupingWeek => 'Hafta';

  @override
  String get chartGroupingMonth => 'Ay';

  @override
  String get chartGroupingYear => 'Yıl';

  @override
  String get chartSmoothingLabel => 'Düzeltme';

  @override
  String streakCurrent(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mevcut seri $count',
    );
    return '$_temp0';
  }

  @override
  String streakLongest(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'En uzun seri $count',
    );
    return '$_temp0';
  }

  @override
  String streakGreatDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Great Days $count',
    );
    return '$_temp0';
  }

  @override
  String streakSinceBadDay(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Geçen son kötü gün $count',
    );
    return '$_temp0';
  }

  @override
  String get errorExternalStorageAccessTitle =>
      'Harici Depolamaya Erişilemiyor';

  @override
  String get errorExternalStorageAccessDescription =>
      'Ağ depolama alanını kullanıyorsanız, hizmetin çevrim içi olduğundan ve ağ erişiminiz olduğundan emin olun.\n\nAksi takdirde, uygulama harici klasör için izinleri kaybetmiş olabilir. Ayarlara gidin ve erişim vermek için harici klasörü yeniden seçin.\n\nUyarı, harici depolama konumuna erişimi geri yükleyene kadar değişiklikler eşlenemeyecektir!';

  @override
  String get errorExternalStorageAccessContinue =>
      'Yerel Veri Tabanı ile Devam Edin';

  @override
  String get databaseMigrationErrorTitle => 'Verinizi Taşıyamadık';

  @override
  String get databaseMigrationErrorDescription =>
      'Your entries are safe but couldn\'t be moved to the app\'s storage.\n\nTry again, and report the issue if it keeps happening.';

  @override
  String get databaseMigrationErrorRetry => 'Yeniden Dene';

  @override
  String get databaseNewerErrorTitle => 'Update Required';

  @override
  String get databaseNewerErrorDescription =>
      'Your data was saved by a newer version of Daily You. This version can\'t open it safely. Update the app to continue.';

  @override
  String get errorReport => 'Sorun Bildir';

  @override
  String get lastModified => 'Değişiklik';

  @override
  String get writeSomethingHint => 'Bir şeyler yaz…';

  @override
  String get titleHint => 'Başlık…';

  @override
  String get deleteLogTitle => 'Kaydı Sil';

  @override
  String get deleteLogDescription => 'Bu kaydı silmek istiyor musunuz?';

  @override
  String get deletePhotoTitle => 'Fotoğrafı Sil';

  @override
  String get deletePhotoDescription => 'Bu fotoğrafı silmek istiyor musunuz?';

  @override
  String get deleteAttachmentTitle => 'Delete Attachment';

  @override
  String get deleteAttachmentDescription =>
      'Do you want to delete this attachment?';

  @override
  String get largeAttachmentWarningTitle => 'Large attachment';

  @override
  String get largeAttachmentWarningDescription =>
      'This attachment is large and will increase your backup size.';

  @override
  String get dontShowAgain => 'Don\'t show again';

  @override
  String get pageSettingsTitle => 'Ayarlar';

  @override
  String get settingsAppearanceTitle => 'Görünüm';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Aydınlık';

  @override
  String get themeDark => 'Karanlık';

  @override
  String get themeAmoled => 'AMOLED';

  @override
  String get settingsFirstDayOfWeek => 'Haftanın İlk Günü';

  @override
  String get settingsCalendarSystem => 'Takvim Sistemi';

  @override
  String get calendarSystemGregorian => 'Miladi';

  @override
  String get calendarSystemJalali => 'Celali';

  @override
  String get settingsUseSystemAccentColor => 'Sistem Vurgu Rengini Kullan';

  @override
  String get settingsCustomAccentColor => 'Özel Vurgu Rengi';

  @override
  String get settingsShowMarkdownToolbar => 'Markdown araç çubuğunu göster';

  @override
  String get settingsShowFlashbacks => 'Bilgi Kartlarını Göster';

  @override
  String get settingsChangeMoodIcons => 'Ruh Hali Simgelerini Değiştir';

  @override
  String get moodIconPrompt => 'Bir simge belirleyin';

  @override
  String get settingsFlashbacksViewLayout => 'Geçmiş Görünüm Düzeni';

  @override
  String get settingsGalleryViewLayout => 'Galeri Görünüm Düzeni';

  @override
  String get settingsHideImagesInGallery => 'Görüntüleri Galeride Gizle';

  @override
  String get settingsHideImages => 'Resimleri Gizle';

  @override
  String get settingsTimelineShowFullEntries => 'Show Full Entries In Timeline';

  @override
  String get settingsTimelineShowFullEntriesHint =>
      'Show the whole text of each entry instead of a short preview';

  @override
  String get timelineNewestFirst => 'Newest first';

  @override
  String get timelineOldestFirst => 'Oldest first';

  @override
  String get timelineShowFullEntries => 'Show full entries';

  @override
  String get timelineShowPreviews => 'Show previews';

  @override
  String get timelineAddEntry => 'Add entry for this day';

  @override
  String get favouriteAdd => 'Add to favourites';

  @override
  String get favouriteRemove => 'Remove from favourites';

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String get greetingNight => 'Good night';

  @override
  String get settingsHomeGreeting => 'Greeting On Home';

  @override
  String get settingsHomeGreetingHint => 'Show a greeting instead of \"Home\"';

  @override
  String get settingsGreetingStyle => 'Greeting Style';

  @override
  String get greetingStyleClassic => 'Classic';

  @override
  String get greetingStylePlayful => 'Playful';

  @override
  String get settingsYourName => 'Your Name';

  @override
  String get settingsYourNameHint => 'Leave empty for no name';

  @override
  String get settingsFlashbackStyle => 'Flashback Style';

  @override
  String get flashbackStyleCards => 'Cards';

  @override
  String get flashbackStyleChips => 'Chips';

  @override
  String get flashbackStyleIcon => 'Icon (✨)';

  @override
  String bulkSelected(int count) {
    return '$count selected';
  }

  @override
  String get bulkChangeMood => 'Change mood';

  @override
  String get bulkChangeTags => 'Change tags';

  @override
  String get bulkNoMood => 'No mood';

  @override
  String get bulkNoTags => 'No tags yet';

  @override
  String bulkForEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'For $count entries',
      one: 'For 1 entry',
    );
    return '$_temp0';
  }

  @override
  String bulkTagsHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Outlined tags are on some of the $count entries. Tap to put a tag on all of them, tap again to remove it from all.',
      one: 'Tap a tag to add or remove it.',
    );
    return '$_temp0';
  }

  @override
  String bulkTagsOnSome(int count, String tags) {
    return 'On some of the $count entries: $tags. Tap one to add it to all.';
  }

  @override
  String bulkDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count entries?',
      one: 'Delete 1 entry?',
    );
    return '$_temp0';
  }

  @override
  String get bulkDeleteDescription =>
      'Their photos and other attachments are deleted too. This can\'t be undone.';

  @override
  String get bulkMoodChanged => 'Mood changed';

  @override
  String get bulkTagsUpdated => 'Tags updated';

  @override
  String get editorUndo => 'Undo';

  @override
  String get editorRedo => 'Redo';

  @override
  String get editorTimestamp => 'Timestamp';

  @override
  String get editorDateAndTime => 'Date and time';

  @override
  String get editorList => 'List';

  @override
  String get editorNumberedList => 'Numbered list';

  @override
  String get editorChecklist => 'Checklist';

  @override
  String get editorTickedCheckbox => 'Ticked checkbox';

  @override
  String get editorHeading => 'Heading';

  @override
  String get editorHeading1 => 'Heading 1';

  @override
  String get editorBold => 'Bold';

  @override
  String get editorItalic => 'Italic';

  @override
  String get editorHighlight => 'Highlight';

  @override
  String get editorStrikethrough => 'Strikethrough';

  @override
  String get editorQuote => 'Quote';

  @override
  String get editorDivider => 'Divider line';

  @override
  String get editorLink => 'Link';

  @override
  String get editorPasteLink => 'Paste copied link';

  @override
  String get restoreSettingsTitle => 'Restore settings too?';

  @override
  String get restoreSettingsBody =>
      'This backup also has your settings: theme, editor buttons, mood icons and more. Passwords, app lock and backup or sync folders aren\'t included.';

  @override
  String get restoreSettingsYes => 'Restore settings';

  @override
  String get restoreSettingsLogsOnly => 'Logs only';

  @override
  String get editorTime => 'Time';

  @override
  String get editorBulletList => 'Bullet list';

  @override
  String get editorHeading2 => 'Heading 2';

  @override
  String get editorHeadingMenu => 'Pick a heading (H1–H6)';

  @override
  String get editorAddLink => 'Add link';

  @override
  String get editorNothing => 'Nothing';

  @override
  String editorButtonsTapHold(String tap, String hold) {
    return 'tap: $tap · hold: $hold';
  }

  @override
  String get editorButtonsActionsHint =>
      'Tap a button to choose what a tap and a long-press do.';

  @override
  String get editorButtonTap => 'Tap';

  @override
  String get editorButtonHold => 'Long-press';

  @override
  String get editorButtonDefaults => 'Use defaults';

  @override
  String get editorCustomButtonPickIcon => 'Pick an icon';

  @override
  String get editorCustomButtonIcon => 'Icon';

  @override
  String get settingsEditorButtons => 'Editor Buttons';

  @override
  String get settingsEditorButtonsHint =>
      'Arrange the toolbar and the popup that appears when you select text';

  @override
  String get editorButtonsToolbar => 'Toolbar';

  @override
  String get editorButtonsToolbarHint =>
      'Drag to reorder. Tap the eye to hide a button. Buttons that don\'t fit go under •••.';

  @override
  String get editorButtonsPopup => 'Selection popup';

  @override
  String get editorButtonsPopupHint =>
      'Shown before Copy and Paste when you select text. Drag to reorder.';

  @override
  String editorButtonsHold(String action) {
    return 'hold: $action';
  }

  @override
  String get editorButtonsReset => 'Reset to default';

  @override
  String get editorButtonsCustomHint =>
      'Your own buttons insert text or Markdown with one tap. Tap one to edit it.';

  @override
  String get editorCustomButtonAdd => 'Add custom button';

  @override
  String get editorCustomButtonEdit => 'Edit button';

  @override
  String get editorCustomButtonName => 'Name';

  @override
  String get editorCustomButtonNameHint => 'e.g. Gratitude';

  @override
  String get editorCustomButtonSymbol => 'Button shows';

  @override
  String get editorCustomButtonSymbolHint => 'An emoji or 1–2 letters, e.g. 🙏';

  @override
  String get editorCustomButtonText => 'Inserts';

  @override
  String get editorCustomButtonTextHint =>
      'Text or Markdown, e.g. ## Grateful for';

  @override
  String get editorCustomButtonDelete => 'Delete button';

  @override
  String get editorCustomButtonUnnamed => 'Custom button';

  @override
  String get settingsWritingPrompts => 'Writing Prompts';

  @override
  String get settingsWritingPromptsHint =>
      'Show a gentle question in empty new entries';

  @override
  String bulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries deleted',
      one: '1 entry deleted',
    );
    return '$_temp0';
  }

  @override
  String get pageCalendarTitle => 'Takvim';

  @override
  String get viewLayoutList => 'Liste';

  @override
  String get viewLayoutGrid => 'Izgara';

  @override
  String get settingsNotificationsTitle => 'Bildirimler';

  @override
  String get settingsDailyReminderOnboarding =>
      'Süreklilik için günlük hatırlatıcıları etkinleştirin!';

  @override
  String get settingsNotificationsPermissionsPrompt =>
      '\'Takvim alarmları\' izninden bildirimi rastgele bir anda veya tercih ettiğiniz zamanda göndermesi isteyecektir.';

  @override
  String get settingsDailyReminderTitle => 'Günlük Hatırlatma';

  @override
  String get settingsOnThisDayDescription => 'Geçmiş anılarını ziyaret et';

  @override
  String get settingsDailyReminderDescription => 'Her gün nazik bir hatırlatma';

  @override
  String get settingsReminderTime => 'Hatırlatma Zamanı';

  @override
  String get settingsFixedReminderTimeTitle => 'Sabit Hatırlatma Zamanı';

  @override
  String get settingsFixedReminderTimeDescription =>
      'Hatırlatma için sabit bir zaman seçin';

  @override
  String get settingsAlwaysSendReminderTitle => 'Daima Hatırlatma Gönder';

  @override
  String get settingsAlwaysSendReminderDescription =>
      'Bir kayıt açılmış olsa bile hatırlatma gönder';

  @override
  String get settingsCustomizeNotificationTitle => 'Bildirimleri Özelleştirin';

  @override
  String get settingsTemplatesTitle => 'Şablonlar';

  @override
  String get settingsDefaultTemplate => 'Varsayılan Şablon';

  @override
  String get manageTemplates => 'Şablonları Yönet';

  @override
  String get addTemplate => 'Bir Şablon Ekle';

  @override
  String get newTemplate => 'Yeni şablon';

  @override
  String get noTemplateTitle => 'Hiçbiri';

  @override
  String get noTemplatesDescription => 'Henüz şablon oluşturulmadı…';

  @override
  String get templateVariableTime => 'Zaman';

  @override
  String get templateDefaultTimestampTitle => 'Zaman Damgası';

  @override
  String templateDefaultTimestampBody(Object date, Object time) {
    return '$date - $time:';
  }

  @override
  String get templateDefaultSummaryTitle => 'Gün Özeti';

  @override
  String get templateDefaultSummaryBody =>
      '### Gün özeti\n- \n\n### Alıntı\n> ';

  @override
  String get templateDefaultReflectionTitle => 'Yansıma';

  @override
  String get templateDefaultReflectionBody =>
      '### Bugün hakkında neyi sevdiniz?\n- \n\n### Ne için şükrediyorsunuz?\n- \n\n### Neyi dört gözle bekliyorsunuz?\n- ';

  @override
  String get settingsTagsTitle => 'Etiketler';

  @override
  String get manageTags => 'Etiketleri Yönet';

  @override
  String get tagTypeLabelTitle => '';

  @override
  String get tagTypeTrackerTitle => 'İzleyici';

  @override
  String get nameHint => 'İsim';

  @override
  String get tagColorLabel => 'Renk';

  @override
  String get iconPickerTitle => 'Simge Seç';

  @override
  String get iconPickerIconsTab => 'Simgeler';

  @override
  String get iconPickerCustomTab => 'Özel';

  @override
  String get iconPickerSearchHint => 'Simge ara…';

  @override
  String get colorPickerTitle => 'Renk Seç';

  @override
  String get colorPickerPaletteTab => 'Renkler';

  @override
  String get iconGroupMoodPeople => 'Ruh Hâli & İnsanlar';

  @override
  String get iconGroupHealth => 'Sağlık';

  @override
  String get iconGroupWorkFinance => 'İş & Finans';

  @override
  String get iconGroupHabitsGoals => 'Alışkanlıklar & Hedefler';

  @override
  String get iconGroupNature => 'Doğa';

  @override
  String get iconGroupFoodDrink => 'Yemek & İçecek';

  @override
  String get iconGroupHome => 'Ev';

  @override
  String get iconGroupTravel => 'Yolculuk';

  @override
  String get iconGroupSymbols => 'Semboller';

  @override
  String get tagCategoryLabel => 'Kategori';

  @override
  String get tagLabel => 'Tag';

  @override
  String get tagCategoryUncategorized => 'Kategori edilmemiş';

  @override
  String get newCategoryTitle => 'Yeni Kategori';

  @override
  String get shareButtonLabel => 'Share';

  @override
  String get importErrorDescription => 'Failed to import file!';

  @override
  String get exportErrorDescription => 'Failed to export file!';

  @override
  String get deleteTitle => 'Sil';

  @override
  String deleteTagMessage(num count, Object name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: ' It is used in $count logs.',
      one: ' It is used in 1 log.',
      zero: '',
    );
    return 'Delete \"$name\"?$_temp0';
  }

  @override
  String deleteCategoryMessage(num count, Object name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: ' Its $count tags will also be deleted.',
      one: ' Its 1 tag will also be deleted.',
      zero: '',
    );
    return 'Delete \"$name\"?$_temp0';
  }

  @override
  String deleteTemplateMessage(Object name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get filterTagsTitle => 'Filtre';

  @override
  String get tagFilterModeAny => 'Herhangi Bir Etiket';

  @override
  String get tagFilterModeAll => 'Bütün Etiketler';

  @override
  String get clearAllFilters => 'Hepsini Temizle';

  @override
  String get noTagsFilterLabel => 'Etiket Yok';

  @override
  String get addTagsTitle => 'Etiketler Ekle';

  @override
  String get addTagsSearchHint => 'Etiketleri ara…';

  @override
  String get tagPickerSortManualLabel => 'Manuel sıralama';

  @override
  String get tagPickerSortUsageLabel => 'Kullanıma göre sırala';

  @override
  String get tagPickerFrequent => 'Frequent';

  @override
  String get tagPickerFrequentWindow => 'Last 60 days';

  @override
  String tagsSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String get tagsMoveToCategory => 'Move to category';

  @override
  String tagsMovedToCategory(int count, String category) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tags',
      one: '1 tag',
    );
    return 'Moved $_temp0 to $category';
  }

  @override
  String get favouriteTagLockedNote =>
      'Set with the star button. Only the colour can be changed.';

  @override
  String get tagFavoriteName => 'Favori';

  @override
  String get tagEnergyName => 'Enerji';

  @override
  String get tagCategoryActivitiesName => 'Aktiviteler';

  @override
  String get tagExerciseName => 'Egzersiz';

  @override
  String get tagSocializingName => 'Sosyalleşme';

  @override
  String get tagHobbyName => 'Hobi';

  @override
  String get tagEntertainmentName => 'Eğlence';

  @override
  String get tagDiningName => 'Yemek';

  @override
  String get tagChoresName => 'Ev işleri';

  @override
  String get tagCategoryEmotionsName => 'Duygular';

  @override
  String get tagExcitedName => 'Heyecanlı';

  @override
  String get tagGratefulName => 'Minnettar';

  @override
  String get tagCalmName => 'Sakin';

  @override
  String get tagTiredName => 'Yorgun';

  @override
  String get tagAnxiousName => 'Kaygılı';

  @override
  String get tagAnnoyedName => 'Sinirli';

  @override
  String get welcomeLogBodyText =>
      '## Welcome to Daily You\n\n> Every day is worth remembering, capture it!\n\n**Daily You** is free, [open source](https://github.com/Demizo/Daily_You), and community supported. Built around the belief that your diary should be yours, not a product:\n\n- No ads\n- No locked features\n- No tracking or data collection\n\nWhether you\'re journaling, reflecting, or just noting what made you smile, **Daily You** gives you a private space that\'s _truly your own_.';

  @override
  String get settingsStorageTitle => 'Depolama';

  @override
  String get settingsImageQuality => 'Görüntü Kalitesi';

  @override
  String get settingsMediaQualityTitle => 'Media Quality';

  @override
  String get imageQualityHigh => 'Yüksek';

  @override
  String get imageQualityMedium => 'Orta';

  @override
  String get imageQualityLow => 'Düşük';

  @override
  String get imageQualityNoCompression => 'Sıkıştırmadan';

  @override
  String get settingsStorageUsage => 'Storage Usage';

  @override
  String get settingsLogFolder => 'Kayıt Klasörü';

  @override
  String get settingsImageFolder => 'Görüntü Klasörü';

  @override
  String get settingsExternalSyncTitle => 'Sync with External Location';

  @override
  String get chooseFolderHint => 'Choose a folder';

  @override
  String get warningTitle => 'Uyarı';

  @override
  String get logFolderWarningDescription =>
      'Seçilen klasör zaten bir \'Daily_you.db\' dosyası içeriyorsa, mevcut günlüklerinizin üzerine yazmak için kullanılacaktır!';

  @override
  String get errorTitle => 'Hata';

  @override
  String get logFolderErrorDescription => 'Günlük klasörü değiştirilemedi!';

  @override
  String get imageFolderErrorDescription => 'Görüntü klasörü değiştirilemedi!';

  @override
  String get syncErrorDescription =>
      'Failed to sync with the external location!';

  @override
  String get backupErrorDescription => 'Yedekleme oluşturulamadı!';

  @override
  String get restoreErrorDescription => 'Yedekleme geri yüklenemedi!';

  @override
  String get settingsBackupRestoreTitle => 'Yedekleme ve Geri yükleme';

  @override
  String get settingsBackup => 'Yedekle';

  @override
  String get settingsBackupFolder => 'Backup folder';

  @override
  String get settingsBackupFolderUnset => 'Chosen on your first backup';

  @override
  String get settingsRestore => 'Geri yükleme';

  @override
  String get settingsRestorePromptDescription =>
      'Bir yedeklemeyi geri yüklemek mevcut verilerinizin üzerine yazacaktır!';

  @override
  String get settingsBackupPasswordProtect => 'Password Protect Backups';

  @override
  String get backupEncryptedTitle => 'Encrypted Backup';

  @override
  String get backupEncryptedContent => 'This backup is password protected.';

  @override
  String get settingsAutoBackup => 'Automatic Backups';

  @override
  String get settingsAutoBackupLocation => 'Backup Location';

  @override
  String get settingsAutoBackupInterval => 'Backup Interval';

  @override
  String get settingsAutoBackupIntervalDaily => 'Daily';

  @override
  String get settingsAutoBackupIntervalWeekly => 'Weekly';

  @override
  String get settingsAutoBackupIntervalMonthly => 'Monthly';

  @override
  String get settingsAutoBackupMaxCount => 'Backups To Keep';

  @override
  String get settingsAutoBackupRequireCharging => 'Only While Charging';

  @override
  String settingsBackupLast(Object time) {
    return 'Last backup $time';
  }

  @override
  String get settingsBackupNever => 'Never backed up';

  @override
  String settingsAutoBackupNext(Object time) {
    return 'Next backup $time';
  }

  @override
  String get settingsAutoBackupKeepAll => 'All';

  @override
  String get autoBackupFailedTitle => 'Backup Failed';

  @override
  String tranferStatus(Object percent) {
    return 'Aktarılıyor… $percent%';
  }

  @override
  String creatingBackupStatus(Object percent) {
    return 'Yedekleme Oluşturuluyor… $percent%';
  }

  @override
  String restoringBackupStatus(Object percent) {
    return 'Yedekleme Geri Yükleniyor… $percent%';
  }

  @override
  String encryptingBackupStatus(Object percent) {
    return 'Encrypting Backup… $percent%';
  }

  @override
  String decryptingBackupStatus(Object percent) {
    return 'Decrypting Backup… $percent%';
  }

  @override
  String get cleanUpStatus => 'Temizleniyor…';

  @override
  String migratingImagesStatus(Object current, Object total) {
    return 'Fotoğraflar aktarılıyor… $current/$total';
  }

  @override
  String get settingsExport => 'Dışa aktar';

  @override
  String get settingsExportToAnotherFormat => 'Başka Bir Formatta Dışarı Aktar';

  @override
  String get settingsExportFormatDescription =>
      'Bu yedek olarak kullanılmamalıdır!';

  @override
  String get exportLogs => 'Kayıtları dışa aktar';

  @override
  String get exportImages => 'Görselleri dışa aktar';

  @override
  String get exportIncludeTitle => 'Include';

  @override
  String get settingsImport => 'İçe aktar';

  @override
  String get settingsImportFromAnotherApp => 'Başka Bir Uygulamadan İçe Aktar';

  @override
  String get settingsTranslateCallToAction => 'Herkes bir günlüğe erişebilir!';

  @override
  String get settingsHelpTranslate => 'Çeviri Yardımı';

  @override
  String get importLogs => 'Kayıtları içe aktar';

  @override
  String get importImages => 'Görselleri içe aktar';

  @override
  String get logFormatTitle => 'Biçim Seçin';

  @override
  String get logFormatDescription =>
      'Başka bir uygulamanın formatı tüm özellikleri desteklemeyebilir. Üçüncü taraf formatlar her an değişebileceğinden dolayı lütfen herhangi bir sorunu bildirin. Bu mevcut günlükleri etkilemez!';

  @override
  String get formatDailyYouJson => 'Daily You (JSON)';

  @override
  String get formatDaybook => 'Daybook';

  @override
  String get formatDaylio => 'Daylio';

  @override
  String get formatDiarium => 'Diarium';

  @override
  String get formatDiaro => 'Diaro';

  @override
  String get formatMyBrain => 'My Brain';

  @override
  String get formatOneShot => 'Tek çekim';

  @override
  String get formatPixels => 'Pixels';

  @override
  String get formatMarkdown => 'Markdown';

  @override
  String get settingsDeleteAllLogsTitle => 'Tüm Kayıtları Sil';

  @override
  String get settingsDeleteAllLogsDescription =>
      'Tüm kayıtlarınızı silmek istiyor musunuz?';

  @override
  String settingsDeleteAllLogsPrompt(Object prompt) {
    return 'Onaylamak için \'$prompt\' girin. Bu geri alınamaz!';
  }

  @override
  String get settingsLanguageTitle => 'Dil';

  @override
  String get settingsAppLanguageTitle => 'Uygulama Dili';

  @override
  String get settingsOverrideAppLanguageTitle => 'Uygulama Dilini Özelleştir';

  @override
  String get settingsSecurityTitle => 'Güvenlik';

  @override
  String get settingsSecurityRequirePassword => 'Şifre Gerektir';

  @override
  String get settingsSecurityEnterPassword => 'Şifre Gir';

  @override
  String get settingsSecuritySetPassword => 'Şifre Belirle';

  @override
  String get settingsSecurityChangePassword => 'Şifre Değiştir';

  @override
  String get settingsSecurityPassword => 'Şifre';

  @override
  String get settingsSecurityConfirmPassword => 'Şifreyi Doğrula';

  @override
  String get settingsSecurityOldPassword => 'Eski Şifre';

  @override
  String get settingsSecurityIncorrectPassword => 'Yanlış Şifre';

  @override
  String get settingsSecurityPasswordsDoNotMatch => 'Şifreler eşleşmiyor';

  @override
  String get requiredPrompt => 'Gerekli';

  @override
  String get settingsSecurityBiometricUnlock => 'Biyometrik Açma';

  @override
  String get unlockAppPrompt => 'Uygulamayı aç';

  @override
  String get settingsAboutTitle => 'Hakkında';

  @override
  String get settingsVersion => 'Sürüm';

  @override
  String get settingsLicense => 'Lisans';

  @override
  String get licenseGPLv3 => 'GPL-3.0';

  @override
  String get settingsSourceCode => 'Kaynak Kodu';

  @override
  String get settingsOpenSourceLicenses => 'Open Source Licenses';

  @override
  String get settingsMadeWithLove => '❤️ ile yapılmıştır';

  @override
  String get settingsConsiderSupporting => 'desteklemeyi düşünün';

  @override
  String get imagesTitle => 'Resimler';

  @override
  String get audioTitle => 'Audio';

  @override
  String get videoTitle => 'Video';

  @override
  String get tagMoodTitle => 'Ruh hâli';

  @override
  String get calendarTagDisplayLabel => 'Etiket';

  @override
  String get selectTagTitle => 'Etiket Seç';

  @override
  String get labelPresentLabel => 'Şimdi';

  @override
  String get labelAbsentLabel => 'Absent';

  @override
  String get labelCoverageLabel => 'Coverage';

  @override
  String chartDistributionTitle(Object tag) {
    return '$tag Distribution';
  }

  @override
  String get shareAddToLogPickerTitle => 'Choose a log';

  @override
  String get attachmentAddErrorDescription => 'Failed to add attachment!';

  @override
  String get attachmentLoadFailed => 'Could not open this attachment';

  @override
  String get attachmentNoAppToOpen => 'No app can open this attachment';

  @override
  String get recorderDiscardTitle => 'Discard recording?';

  @override
  String get recorderDiscardDescription => 'This recording will be deleted.';

  @override
  String get recorderDiscardAction => 'Discard';

  @override
  String get recorderPermissionDenied =>
      'Microphone permission is required to record audio';

  @override
  String get recorderErrorDescription => 'Failed to record audio!';

  @override
  String searchMatchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count matches',
      one: '1 match',
    );
    return '$_temp0';
  }

  @override
  String searchMatchPosition(int current, int total) {
    return '$current of $total';
  }

  @override
  String get searchPreviousMatch => 'Previous match';

  @override
  String get searchNextMatch => 'Next match';

  @override
  String get searchClearHighlights => 'Clear highlights';

  @override
  String get galleryJumpToMonth => 'Jump to month';

  @override
  String galleryMonthEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
      zero: 'No entries',
    );
    return '$_temp0';
  }

  @override
  String get jumpToYearTitle => 'Jump to year';

  @override
  String get jumpToDateTitle => 'Jump to date';

  @override
  String get jumpTypeDate => 'Type a date';

  @override
  String get jumpBackToMonths => 'Back to months';

  @override
  String get jumpEnterDate => 'Enter date';

  @override
  String jumpDateInvalid(String format) {
    return 'Enter a date like $format';
  }

  @override
  String get jumpDateOutOfRange => 'That date is outside your journal';

  @override
  String jumpNoEntriesInMonth(String month) {
    return 'No entries in $month. Pick another date.';
  }

  @override
  String jumpNoEntriesOnDay(String date) {
    return 'No entries on $date';
  }

  @override
  String galleryUpcoming(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Upcoming · $count entries',
      one: 'Upcoming · 1 entry',
    );
    return '$_temp0';
  }

  @override
  String get upcomingTitle => 'Upcoming';

  @override
  String get settingsFutureEntries => 'Allow future entries';

  @override
  String get settingsFutureEntriesHint =>
      'Write entries for days ahead, up to 12 months. They stay out of stats and flashbacks until their day.';

  @override
  String get linkCopied => 'Link to entry copied';

  @override
  String get linkEntryMissing => 'That entry no longer exists';

  @override
  String get linkCannotOpen => 'Couldn\'t open this link';

  @override
  String get linkAddTitle => 'Add link';

  @override
  String get linkKindEntry => 'Entry';

  @override
  String get linkKindWebsite => 'Website';

  @override
  String get linkTextToShow => 'Text to show';

  @override
  String get linkChooseEntry => 'Choose an entry';

  @override
  String get linkClear => 'Clear';

  @override
  String get linkWebAddress => 'Web address';

  @override
  String get linkAdd => 'Add';

  @override
  String get linkAnyDate => 'Any date';

  @override
  String get linkCopyToEntry => 'Copy link to entry';

  @override
  String get shareEntry => 'Share';

  @override
  String get editorPlace => 'Place';

  @override
  String get placeAddTitle => 'Add a place';

  @override
  String get placeTypeHint => 'Type a place';

  @override
  String get placePasteCopied => 'Paste copied place';

  @override
  String get placeFindInMaps => 'Find in Google Maps';

  @override
  String get placeFindInMapsHint => 'Pick a place, tap Share, then Daily You';

  @override
  String get placeSaved => 'Saved places';

  @override
  String get placeSavedEmpty =>
      'Add the places you go often, like Home or Work, to put them in an entry with one tap.';

  @override
  String get placeManageSaved => 'Manage saved places';

  @override
  String get placeNewSaved => 'New place';

  @override
  String get placeName => 'Name';

  @override
  String get placeMapLink => 'Map link (optional)';

  @override
  String get placeMapLinkHint =>
      'In Google Maps, tap Share on the place, then Copy, and paste it here.';

  @override
  String get placeHasMapSpot => 'Opens in Maps';

  @override
  String get placeDescription => 'Description (optional)';

  @override
  String get placeDescriptionHint => 'Shows under the name';

  @override
  String get placeSearchNameHint => 'Searches this name in Google Maps';

  @override
  String get placeNoMapSpot => 'Searches its name in Maps';

  @override
  String get settingsLocations => 'Locations';

  @override
  String get settingsShowLocationButtons => 'Show location buttons';

  @override
  String get settingsShowLocationButtonsHint =>
      'In the entry view and the Timeline. Tap one to open it in Maps.';

  @override
  String get placeSearchHint => 'Search places';

  @override
  String placeAddTyped(String name) {
    return 'Add \"$name\"';
  }

  @override
  String get placeAddTypedHint => 'New place, name only';

  @override
  String placeSearchInMaps(String name) {
    return 'Search \"$name\" in Google Maps';
  }

  @override
  String get placeSearchInMapsHint => 'Then tap Share › Daily You';

  @override
  String get placeMatches => 'Matches';

  @override
  String get placeMatchSaved => 'Saved';

  @override
  String placeMatchRecent(String date) {
    return 'Recent · Used $date';
  }

  @override
  String get placeNoMatches => 'No matches';

  @override
  String get placeRecent => 'Recent places';

  @override
  String get placeRecentPinHint => 'Pin to save';

  @override
  String placeRecentUsed(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
    );
    return 'Used $date · $_temp0';
  }

  @override
  String get placePinToSaved => 'Add to saved places';

  @override
  String placePinned(String name) {
    return '$name added to saved places';
  }

  @override
  String get placeAddDescription => 'Tap to add a description';

  @override
  String get placeEdit => 'Edit place';

  @override
  String get placeDelete => 'Delete';

  @override
  String placeDeleteTitle(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String placeDeleteBody(String name) {
    return 'It\'s removed from Saved places. Entries that already use $name keep it.';
  }

  @override
  String get placeInEntry => 'Place in this entry';

  @override
  String get placeInEntryHint => 'Changes stay in this entry.';

  @override
  String get placeRemove => 'Remove';

  @override
  String get placeInTemplate => 'Place for this template';

  @override
  String get placeInTemplateHint =>
      'New entries from this template get this place, unless they already have one.';

  @override
  String get locationRemove => 'Remove location';

  @override
  String locationOpenInMaps(String place) {
    return '$place, open in Maps';
  }

  @override
  String get locationNameTitle => 'Name this place';

  @override
  String get locationNameHint => 'e.g. Jollibee Taipei';

  @override
  String get swipeAgainToExit => 'Swipe again to exit';

  @override
  String get galleryShowList => 'Show as list';

  @override
  String get galleryShowGrid => 'Show as grid';

  @override
  String get unlockWelcome => 'Welcome';

  @override
  String get forgotPasswordButton => 'Forgot password?';

  @override
  String get forgotPasswordTitle => 'Reset your password';

  @override
  String get forgotPasswordUseFingerprint => 'Use fingerprint';

  @override
  String get forgotPasswordUseCode => 'Use recovery code';

  @override
  String get forgotPasswordNoWay =>
      'Fingerprint unlock is off and there\'s no recovery code, so the password can\'t be reset here.';

  @override
  String get forgotPasswordNewPassword => 'Set a new password';

  @override
  String get recoveryCodeLabel => 'Recovery code';

  @override
  String get recoveryCodeWrong => 'That code doesn\'t match';

  @override
  String get recoveryCodeTitle => 'Your recovery code';

  @override
  String get recoveryCodeExplain =>
      'If you forget your password, this code lets you set a new one. It works once, and won\'t be shown again. Keep it somewhere safe away from this phone, like a password manager or on paper.';

  @override
  String get recoveryCodeCopy => 'Copy';

  @override
  String get recoveryCodeCopied => 'Code copied';

  @override
  String get recoveryCodeSaved => 'I\'ve saved it';

  @override
  String get recoveryCodeSetting => 'Recovery code';

  @override
  String get recoveryCodeSettingHasCode =>
      'You have a code. Making a new one cancels the old one.';

  @override
  String get recoveryCodeSettingNoCode =>
      'Make a one-time code to reset a forgotten password';

  @override
  String get settingsJustifyText => 'Justify text';

  @override
  String get settingsJustifyTextHint =>
      'When reading, lines fill the width like a book, with long words split by a hyphen. Off keeps text left-aligned.';

  @override
  String get tagFilterTrackers => 'Trackers';

  @override
  String get settingsSelectionActions => 'Selection actions';

  @override
  String get settingsSelectionActionsHint =>
      'Buttons on the bar when you long-press to select entries in the Gallery or Timeline';

  @override
  String get quickFiltersTitle => 'Quick filters';

  @override
  String get quickFilterFavourite => 'Favourite';

  @override
  String get quickFilterLastEdited => 'Last Edited';

  @override
  String get quickFilterPlaces => 'Places';

  @override
  String get placeFilterSearchHint => 'Search places';

  @override
  String get placeFilterEmpty => 'No entries have a place yet.';

  @override
  String get placeFilterClear => 'Clear place';

  @override
  String get placeFilterAny => 'Any place';

  @override
  String galleryNoEntriesAtPlace(String place) {
    return 'No entries at $place';
  }

  @override
  String get galleryNoEntriesWithPlace => 'No entries with a place';

  @override
  String get quickFilterPin => 'Pin to Quick filters';

  @override
  String get quickFilterUnpin => 'Unpin from Quick filters';

  @override
  String quickFilterPinned(int used, int max) {
    return 'Pinned to Quick filters · $used of $max used';
  }

  @override
  String quickFilterPinsFull(int max) {
    return 'Quick filters hold $max pins. Unpin one to add another.';
  }

  @override
  String quickFilterPinnedSome(int added, int skipped, int max) {
    return 'Pinned $added, $skipped didn\'t fit · $max of $max used';
  }

  @override
  String get quickFilterUnpinned => 'Unpinned from Quick filters';

  @override
  String get pinnedTagsTitle => 'Pinned';

  @override
  String get tagsAddNew => 'Add a category or tag';

  @override
  String get tagsPinnedGallery => 'Pinned · Gallery';

  @override
  String get tagsPinnedAddTags => 'Pinned · Add Tags';

  @override
  String tagPinsFree(int count) {
    return '$count free';
  }

  @override
  String get tagPinsEmptyHint =>
      'Long-press tags and tap Pin to add them here.';

  @override
  String get tagsPinTo => 'Pin to';

  @override
  String get tagsPinListGallery => 'Gallery filter';

  @override
  String get tagsPinListAddTags => 'Add Tags';

  @override
  String tagsPinFreeOf(int free, int max) {
    return '$free of $max free';
  }

  @override
  String tagsUnpinFrom(String list) {
    return 'Unpin from $list';
  }

  @override
  String tagsPinnedTo(String list, int used, int max) {
    return 'Pinned to $list · $used of $max used';
  }

  @override
  String tagsPinsFull(String list, int max) {
    return '$list holds $max pins. Unpin one to add another.';
  }

  @override
  String tagsPinnedSome(int added, String list, int skipped) {
    return 'Pinned $added to $list, $skipped didn\'t fit';
  }

  @override
  String tagsUnpinnedFrom(String list) {
    return 'Unpinned from $list';
  }

  @override
  String get tagsChangeColour => 'Change colour';

  @override
  String tagsColourChanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tags',
      one: '1 tag',
    );
    return 'Changed the colour of $_temp0';
  }

  @override
  String tagsDeleteSelectedMessage(int count, int logs) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tags',
      one: '1 tag',
    );
    String _temp1 = intl.Intl.pluralLogic(
      logs,
      locale: localeName,
      other: ' They\'re used in $logs logs.',
      one: ' They\'re used in 1 log.',
      zero: '',
    );
    return 'Delete $_temp0?$_temp1 This can\'t be undone.';
  }

  @override
  String get tagsDeleteBackupFirst => 'Back up first';

  @override
  String tagsDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tags',
      one: '1 tag',
    );
    return 'Deleted $_temp0';
  }

  @override
  String get tagsSelectAll => 'Select all';

  @override
  String get tagsClearSelection => 'Clear selection';

  @override
  String get tagsExpandAll => 'Expand all';

  @override
  String get tagsCollapseAll => 'Collapse all';

  @override
  String get addTagsSortTitle => 'Sort tags';

  @override
  String get addTagsSortRecent => 'Recent';

  @override
  String get addTagsSortUsage => 'Sort by Usage';

  @override
  String get addTagsSortManual => 'My Order';

  @override
  String get addTagsTrackersOnly => 'Trackers only';

  @override
  String get addTagsAdded => 'Added';

  @override
  String addTagsAddedCount(int count) {
    return '$count added';
  }

  @override
  String get settingsHomeAndCalendarTitle => 'Home and calendar';

  @override
  String get settingsWritingTitle => 'Writing';

  @override
  String get settingsReadingTitle => 'Reading and browsing';

  @override
  String get settingsGroupLookAndFeel => 'Look and feel';

  @override
  String get settingsGroupJournal => 'Journal';

  @override
  String get settingsGroupReminders => 'Reminders and memories';

  @override
  String get settingsGroupYourData => 'Your data';

  @override
  String get settingsStorageTotal => 'total';

  @override
  String get statsPickYear => 'Pick a year';

  @override
  String get statsAllYears => 'All years';

  @override
  String tagCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tags',
      one: '$count tag',
    );
    return '$_temp0';
  }

  @override
  String placeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places',
      one: '$count place',
    );
    return '$_temp0';
  }

  @override
  String photoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count media',
    );
    return '$_temp0';
  }

  @override
  String get statsTapHint => 'Tap a count to explore';

  @override
  String get statsEntriesLabel => 'entries';

  @override
  String get statsMostUsedWords => 'Most used words';

  @override
  String get statsWordsList => 'List';

  @override
  String get statsWordsCloud => 'Cloud';

  @override
  String get statsTopTags => 'Top tags';

  @override
  String get statsAllCategories => 'All categories';

  @override
  String get statsUncategorised => 'Uncategorised';

  @override
  String get statsLeastUsed => 'Least used first';

  @override
  String get statsMostUsed => 'Most used first';

  @override
  String get statsTopPlaces => 'Top places';

  @override
  String get statsPhotosTitle => 'Media';

  @override
  String get statsPhotosLabel => 'photos';

  @override
  String get statsVideosLabel => 'videos';

  @override
  String get statsAudioLabel => 'audio';

  @override
  String get statsBusiestDay => 'Busiest day';

  @override
  String get statsYourDays => 'Your days';

  @override
  String get statsWritten => 'Written';

  @override
  String get statsBestMonth => 'Best month';

  @override
  String get statsDaysWritten => 'Days written';

  @override
  String get statsMissingDays => 'Missing days';

  @override
  String get statsNewest => 'Newest';

  @override
  String get statsLongest => 'Longest';

  @override
  String get statsNow => 'Now';

  @override
  String get statsSinceLastEntry => 'Since your last entry';

  @override
  String get statsNoEntries => 'no entries';

  @override
  String get statsNone => 'none';

  @override
  String get statsNoMood => 'no mood';

  @override
  String get statsNoEntry => 'no entry';

  @override
  String get statsOpen => 'Open';

  @override
  String statsDaysOf(int count, int total) {
    return '$count of $total days';
  }

  @override
  String statsOfDaysIn(int total, String year) {
    return 'of $total in $year';
  }

  @override
  String statsDaysUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return '$_temp0';
  }

  @override
  String statsSince(String date) {
    return 'since $date';
  }

  @override
  String get quickFilterPhotos => 'Photos';

  @override
  String get quickFilterAudio => 'Audio';

  @override
  String get quickFilterVideo => 'Video';

  @override
  String get quickFilterAnyMedia => 'Any media';

  @override
  String get quickFilterNoMedia => 'No media';

  @override
  String get jumpRange => 'Range';

  @override
  String get jumpRangeHint => 'Tap a first month, then a last one';

  @override
  String get jumpShowAll => 'Show all';

  @override
  String get jumpDone => 'Done';

  @override
  String get galleryMonthFilterClear => 'Show all months';

  @override
  String galleryNoEntriesInMonths(String months) {
    return 'No entries in $months';
  }

  @override
  String get galleryFilterDate => 'Date';

  @override
  String get galleryFilterMood => 'Mood';

  @override
  String get galleryFilterMedia => 'Media';

  @override
  String get galleryFilterTags => 'Tags';

  @override
  String get galleryFilterKeywords => 'Keywords';

  @override
  String galleryFilterCount(String name, int count) {
    return '$name · $count';
  }

  @override
  String galleryShowLogs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count Logs',
      one: 'Show 1 Log',
    );
    return '$_temp0';
  }

  @override
  String get galleryNoLogsMatch => 'No Logs Match';

  @override
  String get galleryNoLogsMatchHint => 'Try fewer filters';

  @override
  String get galleryFilterNoMood => 'No mood';

  @override
  String get galleryFiltersFold => 'Show icons only';

  @override
  String get galleryFiltersUnfold => 'Show filter names';

  @override
  String get galleryNoTrackers => 'No trackers yet';

  @override
  String get keywordsHint => 'Type a word, then Enter';

  @override
  String get keywordsAll => 'All keywords';

  @override
  String get keywordsAny => 'Any keyword';

  @override
  String get keywordsMatchCase => 'Match case';

  @override
  String get keywordsNoText => 'No Text';

  @override
  String get filterByMonth => 'Filter by month';

  @override
  String get filterByYear => 'Filter by year';

  @override
  String get filterByRange => 'Filter by range';

  @override
  String get filterByDate => 'Filter by date';

  @override
  String get pickDaysTitle => 'Pick days';

  @override
  String get pickDaysHint => 'Tap a first day, then a last one';

  @override
  String get filterYearLongPressTip =>
      'Tip: long-press a year to filter all of it';

  @override
  String get filterMonthLongPressTip => 'Tip: long-press a month to pick days';

  @override
  String filterShowing(String range) {
    return 'Showing $range';
  }

  @override
  String filterFromDay(String date) {
    return 'From $date · tap the last day';
  }

  @override
  String filterFromMonth(String month) {
    return 'From $month · tap the last month';
  }

  @override
  String filterFromYear(String year) {
    return 'From $year · long-press the last year';
  }

  @override
  String get favouriteNotYet => 'Star an entry first';

  @override
  String get formatCsv => 'CSV';

  @override
  String get formatJson => 'JSON';

  @override
  String get formatDayOne => 'Day One';

  @override
  String get importSkippedFutureTitle => 'Some entries left out';

  @override
  String importSkippedFuture(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count entries are dated after today, so they weren\'t imported. A date in the future usually means a wrong date or time zone in the file.',
      one:
          '1 entry is dated after today, so it wasn\'t imported. A date in the future usually means a wrong date or time zone in the file.',
    );
    return '$_temp0';
  }

  @override
  String get statsInfluencesTitle => 'Influences Mood';

  @override
  String get statsInfluencesEmpty =>
      'Tags show here once they\'ve been on enough days with a mood to tell.';

  @override
  String get statsInfluenceLifts => 'lifts mood';

  @override
  String get statsInfluenceLowers => 'lowers mood';

  @override
  String get statsInfluenceWithout => 'without';

  @override
  String get statsInfluenceWith => 'with';

  @override
  String statsMoodOnTagDays(String tag) {
    return 'Mood with $tag';
  }

  @override
  String get statsMostUsedTags => 'Most used';

  @override
  String get statsMyTags => 'My tags';

  @override
  String get statsCustomizeMyTags => 'Customize My tags';

  @override
  String get statsAddTileTag => 'Tag';

  @override
  String statsShareOfDays(int percent) {
    return '$percent% of days';
  }

  @override
  String get statsMyTagsEmpty => 'No tags yet. Tap + Tag to add some.';

  @override
  String get statsWritingTitle => 'Writing';

  @override
  String get statsDayStreak => 'Day Streak';

  @override
  String statsLongestStreakPill(int count) {
    return 'Longest Streak $count';
  }

  @override
  String statsGreatDaysPill(int count) {
    return 'Great Days $count';
  }

  @override
  String statsDaysOfDays(int written, int total) {
    return '$written of $total Days';
  }

  @override
  String get statsWordsTile => 'Words';

  @override
  String get statsLogsTile => 'Logs';

  @override
  String get statsWordsPerLogTile => 'Words per Log';

  @override
  String get statsDaysLoggedTile => 'Days Logged';

  @override
  String get statsLongestLogTile => 'Longest Log';

  @override
  String statsLongestLogWords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words',
      one: '1 word',
    );
    return '$_temp0';
  }

  @override
  String statsMostActiveDayTile(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Most Active Days',
      one: 'Most Active Day',
    );
    return '$_temp0';
  }

  @override
  String get statsMoodCleanupTitle => 'Check imported moods';

  @override
  String statsMoodCleanupIntro(String mood) {
    return 'Some apps save \"no rating\" as the lowest mood. These imported logs have $mood and haven\'t been edited since they came in. Check them, then set them to no mood if they weren\'t really rated.';
  }

  @override
  String statsMoodCleanupCount(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count logs',
      one: '1 log',
    );
    return '$_temp0 · $from – $to';
  }

  @override
  String get statsMoodCleanupAction => 'Set to no mood';

  @override
  String get statsMoodCleanupNone =>
      'Nothing to fix: no imported logs look like \"no rating\" saved as the lowest mood.';

  @override
  String statsMoodCleanupDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count logs set to no mood',
      one: '1 log set to no mood',
    );
    return '$_temp0';
  }

  @override
  String get statsUndo => 'Undo';

  @override
  String get syncCopiesTitle => 'Sync copies';

  @override
  String syncCopiesToReview(int count, String from) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count to review',
      one: '1 to review',
    );
    return '$_temp0 · $from';
  }

  @override
  String get syncCopiesNone => 'No copies to review';

  @override
  String get syncCopiesIntro =>
      'When both devices change the journal before syncing, the other version is kept here as a copy. Nothing is deleted unless you say so.';

  @override
  String get syncCopyFromPc => 'from your PC';

  @override
  String get syncCopyFromPhone => 'from your phone';

  @override
  String get syncCopyFromOther => 'from another device';

  @override
  String get syncCopyTitlePc => 'Copy from your PC';

  @override
  String get syncCopyTitlePhone => 'Copy from your phone';

  @override
  String get syncCopyTitleOther => 'Copy from another device';

  @override
  String get syncCopyMissing => 'Missing here';

  @override
  String syncCopyMissingHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count logs are only in the copy',
      one: '1 log is only in the copy',
    );
    return '$_temp0';
  }

  @override
  String get syncCopyBringBack => 'Bring back';

  @override
  String get syncCopyBringBackAll => 'Bring back all';

  @override
  String syncCopyDifferent(String device) {
    return 'Different on your $device';
  }

  @override
  String get syncCopyDeviceOther => 'other device';

  @override
  String get syncCopyDevicePc => 'PC';

  @override
  String get syncCopyDevicePhone => 'phone';

  @override
  String get syncCopyYours => 'Yours';

  @override
  String syncCopyTheirs(String device) {
    return '$device\'s';
  }

  @override
  String get syncCopyKeepMine => 'Keep mine';

  @override
  String syncCopyUseTheirs(String device) {
    return 'Use $device\'s';
  }

  @override
  String get syncCopyKeepBoth => 'Keep both';

  @override
  String get syncCopyApply => 'Apply';

  @override
  String get syncCopyNothing =>
      'Nothing missing or different: this copy matches your journal.';

  @override
  String syncCopyBroughtBack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Brought back $count changes',
      one: 'Brought back 1 change',
    );
    return '$_temp0';
  }

  @override
  String get syncCopyDeleteTitle => 'Delete this copy?';

  @override
  String get syncCopyDeleteBody =>
      'Everything you chose is in your journal now. The copy isn\'t needed unless you want to look again.';

  @override
  String get syncCopyKeepIt => 'Keep it';

  @override
  String get syncCopyDelete => 'Delete';

  @override
  String get syncCopyUnreadable => 'This copy couldn\'t be opened.';

  @override
  String get windowsUnlockHint => 'Enter to unlock';

  @override
  String statsInfluencesOf(String subject) {
    return 'Influences $subject';
  }

  @override
  String get statsOfDaysLabel => 'of Days';

  @override
  String get statsAverageTitle => 'Average';

  @override
  String get statsHighestTitle => 'Highest';

  @override
  String get statsLowestTitle => 'Lowest';

  @override
  String get statsDaysLoggedTitle => 'Days Logged';

  @override
  String get statsLongestStreakTitle => 'Longest Streak';
}
