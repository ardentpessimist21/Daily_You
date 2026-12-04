// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class AppLocalizationsUk extends AppLocalizations {
  AppLocalizationsUk([String locale = 'uk']) : super(locale);

  @override
  String get appTitle => 'Daily You';

  @override
  String get dailyReminderTitle => 'Напиши про день!';

  @override
  String get dailyReminderDescription => 'Час написати про сьогодні…';

  @override
  String get actionTakePhoto => 'Зробити фото';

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
  String get actionToday => 'Сьогодні';

  @override
  String get actionOtherDay => 'Іншого дня';

  @override
  String get pageHomeTitle => 'Домашня';

  @override
  String get jumpToMonthTitle => 'Перейти до місяця';

  @override
  String get jumpToLogTitle => 'Перейти до журналу';

  @override
  String get flashbacksTitle => 'Спогади';

  @override
  String get settingsFlashbacksExcludeBadDays => 'Виключити погані дні';

  @override
  String get flaskbacksEmpty => 'Ще немає спогадів…';

  @override
  String get flashbackGoodDay => 'Хороший день';

  @override
  String get flashbackRandomDay => 'Випадковий день';

  @override
  String flashbackWeek(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count тижнів тому',
      few: '$count тижні тому',
      one: '$count тиждень тому',
    );
    return '$_temp0';
  }

  @override
  String flashbackMonth(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count місяців тому',
      few: '$count місяці тому',
      one: '$count місяць тому',
    );
    return '$_temp0';
  }

  @override
  String flashbackYear(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count років тому',
      few: '$count роки тому',
      one: '$count рік тому',
    );
    return '$_temp0';
  }

  @override
  String get flashbackOnThisDay => 'Цього дня';

  @override
  String get pageGalleryTitle => 'Галерея';

  @override
  String get searchLogsHint => 'Шукати запис…';

  @override
  String logCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count записів',
      few: '$count записи',
      one: '$count запис',
    );
    return '$_temp0';
  }

  @override
  String dayCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count днів',
      few: '$count дні',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String wordCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count слова',
      one: '$count слово',
    );
    return '$_temp0';
  }

  @override
  String get noLogs => 'Немає записів…';

  @override
  String get noResults => 'Немає результатів…';

  @override
  String get sortDateTitle => 'За датою';

  @override
  String get sortOrderAscendingTitle => 'За зростанням';

  @override
  String get sortOrderDescendingTitle => 'За зменшенням';

  @override
  String get pageStatisticsTitle => 'Статистика';

  @override
  String get statisticsNotEnoughData => 'Недостатньо даних…';

  @override
  String get statisticsRangeOneMonth => '1 місяць';

  @override
  String get statisticsRangeSixMonths => '6 місяців';

  @override
  String get statisticsRangeOneYear => '1 рік';

  @override
  String get statisticsRangeAllTime => 'За весь час';

  @override
  String chartSummaryTitle(Object tag) {
    return '$tag зведений';
  }

  @override
  String chartByDayTitle(Object tag) {
    return '$tag за днем тижня';
  }

  @override
  String chartOverTimeTitle(Object tag) {
    return '$tag За часом';
  }

  @override
  String get chartGroupingLabel => 'Згрупувати за';

  @override
  String get chartGroupingDay => 'День';

  @override
  String get chartGroupingWeek => 'Тиждень';

  @override
  String get chartGroupingMonth => 'Місяць';

  @override
  String get chartGroupingYear => 'Рік';

  @override
  String get chartSmoothingLabel => 'Згладжування';

  @override
  String streakCurrent(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Поточний ланцюжок: $count',
    );
    return '$_temp0';
  }

  @override
  String streakLongest(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Найдовший ланцюжок: $count',
    );
    return '$_temp0';
  }

  @override
  String streakGreatDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Чудові дні $count',
    );
    return '$_temp0';
  }

  @override
  String streakSinceBadDay(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Пройшло днів з останнього поганого дня: $count',
    );
    return '$_temp0';
  }

  @override
  String get errorExternalStorageAccessTitle =>
      'Не вдається отримати доступ до зовнішнього сховища';

  @override
  String get errorExternalStorageAccessDescription =>
      'Якщо ви використовуєте мережеве сховище, перевірте інтернет і доступ до сервісу сховища.\n\nТакож DailyYou могла втратити дозволи на доступ до зовнішньої теки. Перейдіть до налаштувань і знову виберіть зовнішню теку, щоб надати до неї доступ.\n\nУвага, зміни не будуть синхронізовані, доки ви не відновите доступ до зовнішнього сховища!';

  @override
  String get errorExternalStorageAccessContinue =>
      'Використовувати натомість локальне сховище';

  @override
  String get databaseMigrationErrorTitle => 'Не вдалося перемістити ваші дані';

  @override
  String get databaseMigrationErrorDescription =>
      'Ваші записи в безпеці, але не можуть бути переміщенні до сховища додатка.\n\nСпробуйте знову та повідомте про проблему, якщо вона повториться.';

  @override
  String get databaseMigrationErrorRetry => 'Спробувати знову';

  @override
  String get databaseNewerErrorTitle => 'Update Required';

  @override
  String get databaseNewerErrorDescription =>
      'Your data was saved by a newer version of Daily You. This version can\'t open it safely. Update the app to continue.';

  @override
  String get errorReport => 'Повідомити про проблему';

  @override
  String get lastModified => 'Востаннє змінено';

  @override
  String get writeSomethingHint => 'Щось таки написати ж треба…';

  @override
  String get titleHint => 'Назва…';

  @override
  String get deleteLogTitle => 'Видалити запис';

  @override
  String get deleteLogDescription => 'Точно хочете видалити цей запис?';

  @override
  String get deletePhotoTitle => 'Видалити фото';

  @override
  String get deletePhotoDescription => 'Все ж таки видалити це фото?';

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
  String get pageSettingsTitle => 'Налаштування';

  @override
  String get settingsAppearanceTitle => 'Зовнішній вигляд';

  @override
  String get settingsTheme => 'Тема';

  @override
  String get themeSystem => 'Як у системі';

  @override
  String get themeLight => 'Світла';

  @override
  String get themeDark => 'Темна';

  @override
  String get themeAmoled => 'Я бачу вас цікавить пітьма (OLED)';

  @override
  String get settingsFirstDayOfWeek => 'Перший день тижня';

  @override
  String get settingsCalendarSystem => 'Календарна система';

  @override
  String get calendarSystemGregorian => 'Григоріанський';

  @override
  String get calendarSystemJalali => 'Jalali';

  @override
  String get settingsUseSystemAccentColor =>
      'Використовувати колір акценту як в системі';

  @override
  String get settingsCustomAccentColor => 'Обрати свій колір акценту';

  @override
  String get settingsShowMarkdownToolbar =>
      'Відображати панель форматування тексту';

  @override
  String get settingsShowFlashbacks => 'Показати флешбеки';

  @override
  String get settingsChangeMoodIcons => 'Змініть емоджи настроїв';

  @override
  String get moodIconPrompt => 'Введіть іконку (емоджи)';

  @override
  String get settingsFlashbacksViewLayout => 'Макет перегляду флешбеків';

  @override
  String get settingsGalleryViewLayout => 'Макет перегляду галереї';

  @override
  String get settingsHideImagesInGallery => 'Приховати зображення в галереї';

  @override
  String get settingsHideImages => 'Сховати зображення';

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
  String get pageCalendarTitle => 'Календар';

  @override
  String get viewLayoutList => 'Список';

  @override
  String get viewLayoutGrid => 'Сітка';

  @override
  String get settingsNotificationsTitle => 'Нагадування';

  @override
  String get settingsDailyReminderOnboarding =>
      'Увімкніть щоденні нагадування, щоб залишатися послідовним!';

  @override
  String get settingsNotificationsPermissionsPrompt =>
      'Для надсилання нагадування у випадковий момент або у вибраний вами час буде запрошено дозвіл на «запланування будильників».';

  @override
  String get settingsDailyReminderTitle => 'Кожноденне нагадування';

  @override
  String get settingsOnThisDayDescription => 'Revisit past memories';

  @override
  String get settingsDailyReminderDescription => 'Ніжне нагадування щодня';

  @override
  String get settingsReminderTime => 'Час нагадування';

  @override
  String get settingsFixedReminderTimeTitle => 'Фіксований час нагадування';

  @override
  String get settingsFixedReminderTimeDescription =>
      'Оберіть точний час для нагадувань';

  @override
  String get settingsAlwaysSendReminderTitle => 'Завжди надсилати нагадування';

  @override
  String get settingsAlwaysSendReminderDescription =>
      'Надсилати нагадування, навіть якщо ведення журналу вже розпочато';

  @override
  String get settingsCustomizeNotificationTitle => 'Налаштувати сповіщення';

  @override
  String get settingsTemplatesTitle => 'Шаблони';

  @override
  String get settingsDefaultTemplate => 'Шаблон за замовчуванням';

  @override
  String get manageTemplates => 'Керувати шаблонами';

  @override
  String get addTemplate => 'Додати шаблон';

  @override
  String get newTemplate => 'Новий шаблон';

  @override
  String get noTemplateTitle => 'Порожній';

  @override
  String get noTemplatesDescription => 'Жодного шаблону немає…';

  @override
  String get templateVariableTime => 'Час';

  @override
  String get templateDefaultTimestampTitle => 'Timestamp';

  @override
  String templateDefaultTimestampBody(Object date, Object time) {
    return '$date - $time:';
  }

  @override
  String get templateDefaultSummaryTitle => 'Підсумок дня';

  @override
  String get templateDefaultSummaryBody => '### Summary\n- \n\n### Quote\n> ';

  @override
  String get templateDefaultReflectionTitle => 'Reflection';

  @override
  String get templateDefaultReflectionBody =>
      '### What did you enjoy about today?\n- \n\n### What are you thankful for?\n- \n\n### What are you looking forward to?\n- ';

  @override
  String get settingsTagsTitle => 'Tags';

  @override
  String get manageTags => 'Manage Tags';

  @override
  String get tagTypeLabelTitle => 'Label';

  @override
  String get tagTypeTrackerTitle => 'Tracker';

  @override
  String get nameHint => 'Name';

  @override
  String get tagColorLabel => 'Color';

  @override
  String get iconPickerTitle => 'Choose Icon';

  @override
  String get iconPickerIconsTab => 'Icons';

  @override
  String get iconPickerCustomTab => 'Custom';

  @override
  String get iconPickerSearchHint => 'Search icons…';

  @override
  String get colorPickerTitle => 'Choose Color';

  @override
  String get colorPickerPaletteTab => 'Colors';

  @override
  String get iconGroupMoodPeople => 'Mood & People';

  @override
  String get iconGroupHealth => 'Health';

  @override
  String get iconGroupWorkFinance => 'Work & Finance';

  @override
  String get iconGroupHabitsGoals => 'Habits & Goals';

  @override
  String get iconGroupNature => 'Nature';

  @override
  String get iconGroupFoodDrink => 'Food & Drink';

  @override
  String get iconGroupHome => 'Home';

  @override
  String get iconGroupTravel => 'Travel';

  @override
  String get iconGroupSymbols => 'Symbols';

  @override
  String get tagCategoryLabel => 'Category';

  @override
  String get tagLabel => 'Tag';

  @override
  String get tagCategoryUncategorized => 'Uncategorized';

  @override
  String get newCategoryTitle => 'New Category';

  @override
  String get shareButtonLabel => 'Share';

  @override
  String get importErrorDescription => 'Failed to import file!';

  @override
  String get exportErrorDescription => 'Failed to export file!';

  @override
  String get deleteTitle => 'Delete';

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
  String get filterTagsTitle => 'Filter';

  @override
  String get tagFilterModeAny => 'Any Tag';

  @override
  String get tagFilterModeAll => 'All Tags';

  @override
  String get clearAllFilters => 'Clear All';

  @override
  String get noTagsFilterLabel => 'No Tags';

  @override
  String get addTagsTitle => 'Add Tags';

  @override
  String get addTagsSearchHint => 'Search tags…';

  @override
  String get tagPickerSortManualLabel => 'Manual order';

  @override
  String get tagPickerSortUsageLabel => 'Sort by usage';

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
  String get tagFavoriteName => 'Favorite';

  @override
  String get tagEnergyName => 'Energy';

  @override
  String get tagCategoryActivitiesName => 'Activities';

  @override
  String get tagExerciseName => 'Exercise';

  @override
  String get tagSocializingName => 'Socializing';

  @override
  String get tagHobbyName => 'Hobby';

  @override
  String get tagEntertainmentName => 'Entertainment';

  @override
  String get tagDiningName => 'Dining';

  @override
  String get tagChoresName => 'Chores';

  @override
  String get tagCategoryEmotionsName => 'Emotions';

  @override
  String get tagExcitedName => 'Excited';

  @override
  String get tagGratefulName => 'Grateful';

  @override
  String get tagCalmName => 'Calm';

  @override
  String get tagTiredName => 'Tired';

  @override
  String get tagAnxiousName => 'Anxious';

  @override
  String get tagAnnoyedName => 'Annoyed';

  @override
  String get welcomeLogBodyText =>
      '## Welcome to Daily You\n\n> Every day is worth remembering, capture it!\n\n**Daily You** is free, [open source](https://github.com/Demizo/Daily_You), and community supported. Built around the belief that your diary should be yours, not a product:\n\n- No ads\n- No locked features\n- No tracking or data collection\n\nWhether you\'re journaling, reflecting, or just noting what made you smile, **Daily You** gives you a private space that\'s _truly your own_.';

  @override
  String get settingsStorageTitle => 'Сховище';

  @override
  String get settingsImageQuality => 'Якість світлин';

  @override
  String get settingsMediaQualityTitle => 'Media Quality';

  @override
  String get imageQualityHigh => 'Висока';

  @override
  String get imageQualityMedium => 'Середня';

  @override
  String get imageQualityLow => 'Низька';

  @override
  String get imageQualityNoCompression => 'Оригінальна';

  @override
  String get settingsStorageUsage => 'Storage Usage';

  @override
  String get settingsLogFolder => 'Тека для записів';

  @override
  String get settingsImageFolder => 'Тека для світлин';

  @override
  String get settingsExternalSyncTitle => 'Sync with External Location';

  @override
  String get chooseFolderHint => 'Choose a folder';

  @override
  String get warningTitle => 'Увага';

  @override
  String get logFolderWarningDescription =>
      'Якщо вибрана тека вже містить файл \'daily_you.db\', він перезапише існуючі записи в журналі!';

  @override
  String get errorTitle => 'Помилка';

  @override
  String get logFolderErrorDescription =>
      'Не вдалось змінити теку для записів!';

  @override
  String get imageFolderErrorDescription =>
      'Не вдалось змінити теку для світлин!';

  @override
  String get syncErrorDescription =>
      'Failed to sync with the external location!';

  @override
  String get backupErrorDescription => 'Не вдалось створити резервну копію!';

  @override
  String get restoreErrorDescription => 'Не вдалось відновити резервну копію!';

  @override
  String get settingsBackupRestoreTitle => 'Резервне копіювання та відновлення';

  @override
  String get settingsBackup => 'Резервна копія';

  @override
  String get settingsBackupFolder => 'Backup folder';

  @override
  String get settingsBackupFolderUnset => 'Chosen on your first backup';

  @override
  String get settingsRestore => 'Відновити резервну копію';

  @override
  String get settingsRestorePromptDescription =>
      'Відновлення резервної копії перезапише всі дані!';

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
    return 'Обробка… $percent%';
  }

  @override
  String creatingBackupStatus(Object percent) {
    return 'Створення резервної копії… $percent%';
  }

  @override
  String restoringBackupStatus(Object percent) {
    return 'Відновлення із резервної копії… $percent%';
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
  String get cleanUpStatus => 'Замітаємо сліди…';

  @override
  String migratingImagesStatus(Object current, Object total) {
    return 'Migrating photos… $current/$total';
  }

  @override
  String get settingsExport => 'Експорт';

  @override
  String get settingsExportToAnotherFormat => 'Експорт в інший формат';

  @override
  String get settingsExportFormatDescription =>
      'Це не слід використовувати як резервний варіант!';

  @override
  String get exportLogs => 'Експортувати записи';

  @override
  String get exportImages => 'Експортувати світлини';

  @override
  String get exportIncludeTitle => 'Include';

  @override
  String get settingsImport => 'Імпорт';

  @override
  String get settingsImportFromAnotherApp => 'Імпорт з іншої програми';

  @override
  String get settingsTranslateCallToAction =>
      'Кожен повинен мати доступ до щоденника!';

  @override
  String get settingsHelpTranslate => 'Допомога з перекладом';

  @override
  String get importLogs => 'Імпортувати записи';

  @override
  String get importImages => 'Імпортувати світлини';

  @override
  String get logFormatTitle => 'Оберіть тип файлу';

  @override
  String get logFormatDescription =>
      'Формат іншої програми може не підтримувати всі функції. Будь ласка, повідомляйте про будь-які проблеми, оскільки формати сторонніх розробників можуть змінитися будь-коли. Це не вплине на існуючі журнали!';

  @override
  String get formatDailyYouJson => 'Daily You (JSON)';

  @override
  String get formatDaybook => 'Щоденник';

  @override
  String get formatDaylio => 'Daylio';

  @override
  String get formatDiarium => 'Diarium';

  @override
  String get formatDiaro => 'Діаро';

  @override
  String get formatMyBrain => 'My Brain';

  @override
  String get formatOneShot => 'OneShot';

  @override
  String get formatPixels => 'Pixels';

  @override
  String get formatMarkdown => 'Markdown';

  @override
  String get settingsDeleteAllLogsTitle => 'Видалити всі записи';

  @override
  String get settingsDeleteAllLogsDescription =>
      'Ви дійсно хочете видалити ВСІ записи журналу?';

  @override
  String settingsDeleteAllLogsPrompt(Object prompt) {
    return 'Введіть \'$prompt\' для підтвердження. Назад шляху вже не буде!';
  }

  @override
  String get settingsLanguageTitle => 'Мова';

  @override
  String get settingsAppLanguageTitle => 'Мова програми';

  @override
  String get settingsOverrideAppLanguageTitle => 'Перевизначити мову програми';

  @override
  String get settingsSecurityTitle => 'Безпека';

  @override
  String get settingsSecurityRequirePassword => 'Вимагати пароль';

  @override
  String get settingsSecurityEnterPassword => 'Введіть пароль';

  @override
  String get settingsSecuritySetPassword => 'Встановити пароль';

  @override
  String get settingsSecurityChangePassword => 'Змінити пароль';

  @override
  String get settingsSecurityPassword => 'Пароль';

  @override
  String get settingsSecurityConfirmPassword => 'Підтвердьте пароль';

  @override
  String get settingsSecurityOldPassword => 'Старий пароль';

  @override
  String get settingsSecurityIncorrectPassword => 'Неправильний пароль';

  @override
  String get settingsSecurityPasswordsDoNotMatch => 'Паролі не збігаються';

  @override
  String get requiredPrompt => 'Обов\'язково';

  @override
  String get settingsSecurityBiometricUnlock => 'Біометричне розблокування';

  @override
  String get unlockAppPrompt => 'Розблокувати додаток';

  @override
  String get settingsAboutTitle => 'Про нас';

  @override
  String get settingsVersion => 'Версія';

  @override
  String get settingsLicense => 'Ліцензія';

  @override
  String get licenseGPLv3 => 'GPL-3.0';

  @override
  String get settingsSourceCode => 'Вихідний код';

  @override
  String get settingsOpenSourceLicenses => 'Open Source Licenses';

  @override
  String get settingsMadeWithLove => 'Зроблено з ❤️';

  @override
  String get settingsConsiderSupporting => 'розглянути можливість підтримки';

  @override
  String get imagesTitle => 'Images';

  @override
  String get audioTitle => 'Audio';

  @override
  String get videoTitle => 'Video';

  @override
  String get tagMoodTitle => 'Настрій';

  @override
  String get calendarTagDisplayLabel => 'Tag';

  @override
  String get selectTagTitle => 'Select Tag';

  @override
  String get labelPresentLabel => 'Present';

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
