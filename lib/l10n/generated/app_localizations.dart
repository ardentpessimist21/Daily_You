import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_be.dart';
import 'app_localizations_bg.dart';
import 'app_localizations_ca.dart';
import 'app_localizations_cs.dart';
import 'app_localizations_da.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fa.dart';
import 'app_localizations_fi.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_he.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_id.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_lt.dart';
import 'app_localizations_ms.dart';
import 'app_localizations_nb.dart';
import 'app_localizations_nl.dart';
import 'app_localizations_oc.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ro.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_sv.dart';
import 'app_localizations_ta.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_uk.dart';
import 'app_localizations_vi.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('be'),
    Locale('bg'),
    Locale('ca'),
    Locale('cs'),
    Locale('da'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fa'),
    Locale('fi'),
    Locale('fr'),
    Locale('he'),
    Locale('hi'),
    Locale('id'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('lt'),
    Locale('ms'),
    Locale('nb'),
    Locale('nl'),
    Locale('oc'),
    Locale('pl'),
    Locale('pt'),
    Locale('pt', 'BR'),
    Locale('ro'),
    Locale('ru'),
    Locale('sv'),
    Locale('ta'),
    Locale('tr'),
    Locale('uk'),
    Locale('vi'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily You'**
  String get appTitle;

  /// No description provided for @dailyReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Log Today!'**
  String get dailyReminderTitle;

  /// No description provided for @dailyReminderDescription.
  ///
  /// In en, this message translates to:
  /// **'Take your daily log…'**
  String get dailyReminderDescription;

  /// No description provided for @actionTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get actionTakePhoto;

  /// No description provided for @actionTakeVideo.
  ///
  /// In en, this message translates to:
  /// **'Take video'**
  String get actionTakeVideo;

  /// No description provided for @actionRecordAudio.
  ///
  /// In en, this message translates to:
  /// **'Record audio'**
  String get actionRecordAudio;

  /// No description provided for @actionAddImage.
  ///
  /// In en, this message translates to:
  /// **'Add image'**
  String get actionAddImage;

  /// No description provided for @actionAddVideo.
  ///
  /// In en, this message translates to:
  /// **'Add video'**
  String get actionAddVideo;

  /// No description provided for @actionAddAudio.
  ///
  /// In en, this message translates to:
  /// **'Add audio'**
  String get actionAddAudio;

  /// No description provided for @actionToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get actionToday;

  /// No description provided for @actionOtherDay.
  ///
  /// In en, this message translates to:
  /// **'Other day'**
  String get actionOtherDay;

  /// No description provided for @pageHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get pageHomeTitle;

  /// No description provided for @jumpToMonthTitle.
  ///
  /// In en, this message translates to:
  /// **'Jump to month'**
  String get jumpToMonthTitle;

  /// No description provided for @jumpToLogTitle.
  ///
  /// In en, this message translates to:
  /// **'Jump to log'**
  String get jumpToLogTitle;

  /// No description provided for @flashbacksTitle.
  ///
  /// In en, this message translates to:
  /// **'Flashbacks'**
  String get flashbacksTitle;

  /// No description provided for @settingsFlashbacksExcludeBadDays.
  ///
  /// In en, this message translates to:
  /// **'Exclude bad days'**
  String get settingsFlashbacksExcludeBadDays;

  /// No description provided for @flaskbacksEmpty.
  ///
  /// In en, this message translates to:
  /// **'No Flashbacks Yet…'**
  String get flaskbacksEmpty;

  /// No description provided for @flashbackGoodDay.
  ///
  /// In en, this message translates to:
  /// **'A Good Day'**
  String get flashbackGoodDay;

  /// No description provided for @flashbackRandomDay.
  ///
  /// In en, this message translates to:
  /// **'A Random Day'**
  String get flashbackRandomDay;

  /// No description provided for @flashbackWeek.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} Week Ago} other{{count} Weeks Ago}}'**
  String flashbackWeek(num count);

  /// No description provided for @flashbackMonth.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} Month Ago} other{{count} Months Ago}}'**
  String flashbackMonth(num count);

  /// No description provided for @flashbackYear.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} Year Ago} other{{count} Years Ago}}'**
  String flashbackYear(num count);

  /// No description provided for @flashbackOnThisDay.
  ///
  /// In en, this message translates to:
  /// **'On This Day'**
  String get flashbackOnThisDay;

  /// No description provided for @pageGalleryTitle.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get pageGalleryTitle;

  /// No description provided for @searchLogsHint.
  ///
  /// In en, this message translates to:
  /// **'Search Logs…'**
  String get searchLogsHint;

  /// No description provided for @logCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} log} other{{count} logs}}'**
  String logCount(num count);

  /// No description provided for @dayCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} day} other{{count} days}}'**
  String dayCount(num count);

  /// No description provided for @wordCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} word} other{{count} words}}'**
  String wordCount(num count);

  /// No description provided for @noLogs.
  ///
  /// In en, this message translates to:
  /// **'No Logs…'**
  String get noLogs;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No Results…'**
  String get noResults;

  /// No description provided for @sortDateTitle.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get sortDateTitle;

  /// No description provided for @sortOrderAscendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Ascending'**
  String get sortOrderAscendingTitle;

  /// No description provided for @sortOrderDescendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Descending'**
  String get sortOrderDescendingTitle;

  /// No description provided for @pageStatisticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get pageStatisticsTitle;

  /// No description provided for @statisticsNotEnoughData.
  ///
  /// In en, this message translates to:
  /// **'Not enough data…'**
  String get statisticsNotEnoughData;

  /// No description provided for @statisticsRangeOneMonth.
  ///
  /// In en, this message translates to:
  /// **'1 Month'**
  String get statisticsRangeOneMonth;

  /// No description provided for @statisticsRangeSixMonths.
  ///
  /// In en, this message translates to:
  /// **'6 Months'**
  String get statisticsRangeSixMonths;

  /// No description provided for @statisticsRangeOneYear.
  ///
  /// In en, this message translates to:
  /// **'1 Year'**
  String get statisticsRangeOneYear;

  /// No description provided for @statisticsRangeAllTime.
  ///
  /// In en, this message translates to:
  /// **'All Time'**
  String get statisticsRangeAllTime;

  /// No description provided for @chartSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'{tag} Summary'**
  String chartSummaryTitle(Object tag);

  /// No description provided for @chartByDayTitle.
  ///
  /// In en, this message translates to:
  /// **'{tag} By Day'**
  String chartByDayTitle(Object tag);

  /// No description provided for @chartOverTimeTitle.
  ///
  /// In en, this message translates to:
  /// **'{tag} Over Time'**
  String chartOverTimeTitle(Object tag);

  /// No description provided for @chartGroupingLabel.
  ///
  /// In en, this message translates to:
  /// **'Group by'**
  String get chartGroupingLabel;

  /// No description provided for @chartGroupingDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get chartGroupingDay;

  /// No description provided for @chartGroupingWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get chartGroupingWeek;

  /// No description provided for @chartGroupingMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get chartGroupingMonth;

  /// No description provided for @chartGroupingYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get chartGroupingYear;

  /// No description provided for @chartSmoothingLabel.
  ///
  /// In en, this message translates to:
  /// **'Smoothing'**
  String get chartSmoothingLabel;

  /// No description provided for @streakCurrent.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Current Streak {count}}}'**
  String streakCurrent(num count);

  /// No description provided for @streakLongest.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Longest Streak {count}}}'**
  String streakLongest(num count);

  /// No description provided for @streakGreatDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Great Days {count}}}'**
  String streakGreatDays(num count);

  /// No description provided for @streakSinceBadDay.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Days Since a Bad Day {count}}}'**
  String streakSinceBadDay(num count);

  /// No description provided for @errorExternalStorageAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Can\'t Access External Storage'**
  String get errorExternalStorageAccessTitle;

  /// No description provided for @errorExternalStorageAccessDescription.
  ///
  /// In en, this message translates to:
  /// **'If you are using network storage make sure the service is online and you have network access.\n\nOtherwise, the app may have lost permissions for the external folder. Go to settings, and reselect the external folder to grant access.\n\nWarning, changes will not be synced until you restore access to the external storage location!'**
  String get errorExternalStorageAccessDescription;

  /// No description provided for @errorExternalStorageAccessContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue With Local Database'**
  String get errorExternalStorageAccessContinue;

  /// No description provided for @databaseMigrationErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t Move Your Data'**
  String get databaseMigrationErrorTitle;

  /// No description provided for @databaseMigrationErrorDescription.
  ///
  /// In en, this message translates to:
  /// **'Your entries are safe but couldn\'t be moved to the app\'s storage.\n\nTry again, and report the issue if it keeps happening.'**
  String get databaseMigrationErrorDescription;

  /// No description provided for @databaseMigrationErrorRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get databaseMigrationErrorRetry;

  /// No description provided for @databaseNewerErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Update Required'**
  String get databaseNewerErrorTitle;

  /// No description provided for @databaseNewerErrorDescription.
  ///
  /// In en, this message translates to:
  /// **'Your data was saved by a newer version of Daily You. This version can\'t open it safely. Update the app to continue.'**
  String get databaseNewerErrorDescription;

  /// No description provided for @errorReport.
  ///
  /// In en, this message translates to:
  /// **'Report Issue'**
  String get errorReport;

  /// No description provided for @lastModified.
  ///
  /// In en, this message translates to:
  /// **'Modified'**
  String get lastModified;

  /// No description provided for @writeSomethingHint.
  ///
  /// In en, this message translates to:
  /// **'Write something…'**
  String get writeSomethingHint;

  /// No description provided for @titleHint.
  ///
  /// In en, this message translates to:
  /// **'Title…'**
  String get titleHint;

  /// No description provided for @deleteLogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Log'**
  String get deleteLogTitle;

  /// No description provided for @deleteLogDescription.
  ///
  /// In en, this message translates to:
  /// **'Do you want to delete this log?'**
  String get deleteLogDescription;

  /// No description provided for @deletePhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Photo'**
  String get deletePhotoTitle;

  /// No description provided for @deletePhotoDescription.
  ///
  /// In en, this message translates to:
  /// **'Do you want to delete this photo?'**
  String get deletePhotoDescription;

  /// No description provided for @deleteAttachmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Attachment'**
  String get deleteAttachmentTitle;

  /// No description provided for @deleteAttachmentDescription.
  ///
  /// In en, this message translates to:
  /// **'Do you want to delete this attachment?'**
  String get deleteAttachmentDescription;

  /// No description provided for @largeAttachmentWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Large attachment'**
  String get largeAttachmentWarningTitle;

  /// No description provided for @largeAttachmentWarningDescription.
  ///
  /// In en, this message translates to:
  /// **'This attachment is large and will increase your backup size.'**
  String get largeAttachmentWarningDescription;

  /// No description provided for @dontShowAgain.
  ///
  /// In en, this message translates to:
  /// **'Don\'t show again'**
  String get dontShowAgain;

  /// No description provided for @pageSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get pageSettingsTitle;

  /// No description provided for @settingsAppearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearanceTitle;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeAmoled.
  ///
  /// In en, this message translates to:
  /// **'AMOLED'**
  String get themeAmoled;

  /// No description provided for @settingsFirstDayOfWeek.
  ///
  /// In en, this message translates to:
  /// **'First Day Of Week'**
  String get settingsFirstDayOfWeek;

  /// No description provided for @settingsCalendarSystem.
  ///
  /// In en, this message translates to:
  /// **'Calendar System'**
  String get settingsCalendarSystem;

  /// No description provided for @calendarSystemGregorian.
  ///
  /// In en, this message translates to:
  /// **'Gregorian'**
  String get calendarSystemGregorian;

  /// No description provided for @calendarSystemJalali.
  ///
  /// In en, this message translates to:
  /// **'Jalali'**
  String get calendarSystemJalali;

  /// No description provided for @settingsUseSystemAccentColor.
  ///
  /// In en, this message translates to:
  /// **'Use System Accent Color'**
  String get settingsUseSystemAccentColor;

  /// No description provided for @settingsCustomAccentColor.
  ///
  /// In en, this message translates to:
  /// **'Custom Accent Color'**
  String get settingsCustomAccentColor;

  /// No description provided for @settingsShowMarkdownToolbar.
  ///
  /// In en, this message translates to:
  /// **'Show Markdown Toolbar'**
  String get settingsShowMarkdownToolbar;

  /// No description provided for @settingsShowFlashbacks.
  ///
  /// In en, this message translates to:
  /// **'Show Flashbacks'**
  String get settingsShowFlashbacks;

  /// No description provided for @settingsChangeMoodIcons.
  ///
  /// In en, this message translates to:
  /// **'Change Mood Icons'**
  String get settingsChangeMoodIcons;

  /// No description provided for @moodIconPrompt.
  ///
  /// In en, this message translates to:
  /// **'Enter an icon'**
  String get moodIconPrompt;

  /// No description provided for @settingsFlashbacksViewLayout.
  ///
  /// In en, this message translates to:
  /// **'Flashbacks View Layout'**
  String get settingsFlashbacksViewLayout;

  /// No description provided for @settingsGalleryViewLayout.
  ///
  /// In en, this message translates to:
  /// **'Gallery View Layout'**
  String get settingsGalleryViewLayout;

  /// No description provided for @settingsHideImagesInGallery.
  ///
  /// In en, this message translates to:
  /// **'Hide Images In Gallery'**
  String get settingsHideImagesInGallery;

  /// No description provided for @settingsHideImages.
  ///
  /// In en, this message translates to:
  /// **'Hide Images'**
  String get settingsHideImages;

  /// No description provided for @settingsTimelineShowFullEntries.
  ///
  /// In en, this message translates to:
  /// **'Show Full Entries In Timeline'**
  String get settingsTimelineShowFullEntries;

  /// No description provided for @settingsTimelineShowFullEntriesHint.
  ///
  /// In en, this message translates to:
  /// **'Show the whole text of each entry instead of a short preview'**
  String get settingsTimelineShowFullEntriesHint;

  /// No description provided for @timelineNewestFirst.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get timelineNewestFirst;

  /// No description provided for @timelineOldestFirst.
  ///
  /// In en, this message translates to:
  /// **'Oldest first'**
  String get timelineOldestFirst;

  /// No description provided for @timelineShowFullEntries.
  ///
  /// In en, this message translates to:
  /// **'Show full entries'**
  String get timelineShowFullEntries;

  /// No description provided for @timelineShowPreviews.
  ///
  /// In en, this message translates to:
  /// **'Show previews'**
  String get timelineShowPreviews;

  /// No description provided for @timelineAddEntry.
  ///
  /// In en, this message translates to:
  /// **'Add entry for this day'**
  String get timelineAddEntry;

  /// No description provided for @favouriteAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to favourites'**
  String get favouriteAdd;

  /// No description provided for @favouriteRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from favourites'**
  String get favouriteRemove;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEvening;

  /// No description provided for @greetingNight.
  ///
  /// In en, this message translates to:
  /// **'Good night'**
  String get greetingNight;

  /// No description provided for @settingsHomeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Greeting On Home'**
  String get settingsHomeGreeting;

  /// No description provided for @settingsHomeGreetingHint.
  ///
  /// In en, this message translates to:
  /// **'Show a greeting instead of \"Home\"'**
  String get settingsHomeGreetingHint;

  /// No description provided for @settingsGreetingStyle.
  ///
  /// In en, this message translates to:
  /// **'Greeting Style'**
  String get settingsGreetingStyle;

  /// No description provided for @greetingStyleClassic.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get greetingStyleClassic;

  /// No description provided for @greetingStylePlayful.
  ///
  /// In en, this message translates to:
  /// **'Playful'**
  String get greetingStylePlayful;

  /// No description provided for @settingsYourName.
  ///
  /// In en, this message translates to:
  /// **'Your Name'**
  String get settingsYourName;

  /// No description provided for @settingsYourNameHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty for no name'**
  String get settingsYourNameHint;

  /// No description provided for @settingsFlashbackStyle.
  ///
  /// In en, this message translates to:
  /// **'Flashback Style'**
  String get settingsFlashbackStyle;

  /// No description provided for @flashbackStyleCards.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get flashbackStyleCards;

  /// No description provided for @flashbackStyleChips.
  ///
  /// In en, this message translates to:
  /// **'Chips'**
  String get flashbackStyleChips;

  /// No description provided for @flashbackStyleIcon.
  ///
  /// In en, this message translates to:
  /// **'Icon (✨)'**
  String get flashbackStyleIcon;

  /// No description provided for @bulkSelected.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String bulkSelected(int count);

  /// No description provided for @bulkChangeMood.
  ///
  /// In en, this message translates to:
  /// **'Change mood'**
  String get bulkChangeMood;

  /// No description provided for @bulkChangeTags.
  ///
  /// In en, this message translates to:
  /// **'Change tags'**
  String get bulkChangeTags;

  /// No description provided for @bulkNoMood.
  ///
  /// In en, this message translates to:
  /// **'No mood'**
  String get bulkNoMood;

  /// No description provided for @bulkNoTags.
  ///
  /// In en, this message translates to:
  /// **'No tags yet'**
  String get bulkNoTags;

  /// No description provided for @bulkForEntries.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{For 1 entry} other{For {count} entries}}'**
  String bulkForEntries(int count);

  /// No description provided for @bulkTagsHint.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Tap a tag to add or remove it.} other{Outlined tags are on some of the {count} entries. Tap to put a tag on all of them, tap again to remove it from all.}}'**
  String bulkTagsHint(int count);

  /// No description provided for @bulkTagsOnSome.
  ///
  /// In en, this message translates to:
  /// **'On some of the {count} entries: {tags}. Tap one to add it to all.'**
  String bulkTagsOnSome(int count, String tags);

  /// No description provided for @bulkDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Delete 1 entry?} other{Delete {count} entries?}}'**
  String bulkDeleteTitle(int count);

  /// No description provided for @bulkDeleteDescription.
  ///
  /// In en, this message translates to:
  /// **'Their photos and other attachments are deleted too. This can\'t be undone.'**
  String get bulkDeleteDescription;

  /// No description provided for @bulkMoodChanged.
  ///
  /// In en, this message translates to:
  /// **'Mood changed'**
  String get bulkMoodChanged;

  /// No description provided for @bulkTagsUpdated.
  ///
  /// In en, this message translates to:
  /// **'Tags updated'**
  String get bulkTagsUpdated;

  /// No description provided for @editorUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get editorUndo;

  /// No description provided for @editorRedo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get editorRedo;

  /// No description provided for @editorTimestamp.
  ///
  /// In en, this message translates to:
  /// **'Timestamp'**
  String get editorTimestamp;

  /// No description provided for @editorDateAndTime.
  ///
  /// In en, this message translates to:
  /// **'Date and time'**
  String get editorDateAndTime;

  /// No description provided for @editorList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get editorList;

  /// No description provided for @editorNumberedList.
  ///
  /// In en, this message translates to:
  /// **'Numbered list'**
  String get editorNumberedList;

  /// No description provided for @editorChecklist.
  ///
  /// In en, this message translates to:
  /// **'Checklist'**
  String get editorChecklist;

  /// No description provided for @editorTickedCheckbox.
  ///
  /// In en, this message translates to:
  /// **'Ticked checkbox'**
  String get editorTickedCheckbox;

  /// No description provided for @editorHeading.
  ///
  /// In en, this message translates to:
  /// **'Heading'**
  String get editorHeading;

  /// No description provided for @editorHeading1.
  ///
  /// In en, this message translates to:
  /// **'Heading 1'**
  String get editorHeading1;

  /// No description provided for @editorBold.
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get editorBold;

  /// No description provided for @editorItalic.
  ///
  /// In en, this message translates to:
  /// **'Italic'**
  String get editorItalic;

  /// No description provided for @editorHighlight.
  ///
  /// In en, this message translates to:
  /// **'Highlight'**
  String get editorHighlight;

  /// No description provided for @editorStrikethrough.
  ///
  /// In en, this message translates to:
  /// **'Strikethrough'**
  String get editorStrikethrough;

  /// No description provided for @editorQuote.
  ///
  /// In en, this message translates to:
  /// **'Quote'**
  String get editorQuote;

  /// No description provided for @editorDivider.
  ///
  /// In en, this message translates to:
  /// **'Divider line'**
  String get editorDivider;

  /// No description provided for @editorLink.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get editorLink;

  /// No description provided for @editorPasteLink.
  ///
  /// In en, this message translates to:
  /// **'Paste copied link'**
  String get editorPasteLink;

  /// No description provided for @restoreSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore settings too?'**
  String get restoreSettingsTitle;

  /// No description provided for @restoreSettingsBody.
  ///
  /// In en, this message translates to:
  /// **'This backup also has your settings: theme, editor buttons, mood icons and more. Passwords, app lock and backup or sync folders aren\'t included.'**
  String get restoreSettingsBody;

  /// No description provided for @restoreSettingsYes.
  ///
  /// In en, this message translates to:
  /// **'Restore settings'**
  String get restoreSettingsYes;

  /// No description provided for @restoreSettingsLogsOnly.
  ///
  /// In en, this message translates to:
  /// **'Logs only'**
  String get restoreSettingsLogsOnly;

  /// No description provided for @editorTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get editorTime;

  /// No description provided for @editorBulletList.
  ///
  /// In en, this message translates to:
  /// **'Bullet list'**
  String get editorBulletList;

  /// No description provided for @editorHeading2.
  ///
  /// In en, this message translates to:
  /// **'Heading 2'**
  String get editorHeading2;

  /// No description provided for @editorHeadingMenu.
  ///
  /// In en, this message translates to:
  /// **'Pick a heading (H1–H6)'**
  String get editorHeadingMenu;

  /// No description provided for @editorAddLink.
  ///
  /// In en, this message translates to:
  /// **'Add link'**
  String get editorAddLink;

  /// No description provided for @editorNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing'**
  String get editorNothing;

  /// No description provided for @editorButtonsTapHold.
  ///
  /// In en, this message translates to:
  /// **'tap: {tap} · hold: {hold}'**
  String editorButtonsTapHold(String tap, String hold);

  /// No description provided for @editorButtonsActionsHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a button to choose what a tap and a long-press do.'**
  String get editorButtonsActionsHint;

  /// No description provided for @editorButtonTap.
  ///
  /// In en, this message translates to:
  /// **'Tap'**
  String get editorButtonTap;

  /// No description provided for @editorButtonHold.
  ///
  /// In en, this message translates to:
  /// **'Long-press'**
  String get editorButtonHold;

  /// No description provided for @editorButtonDefaults.
  ///
  /// In en, this message translates to:
  /// **'Use defaults'**
  String get editorButtonDefaults;

  /// No description provided for @editorCustomButtonPickIcon.
  ///
  /// In en, this message translates to:
  /// **'Pick an icon'**
  String get editorCustomButtonPickIcon;

  /// No description provided for @editorCustomButtonIcon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get editorCustomButtonIcon;

  /// No description provided for @settingsEditorButtons.
  ///
  /// In en, this message translates to:
  /// **'Editor Buttons'**
  String get settingsEditorButtons;

  /// No description provided for @settingsEditorButtonsHint.
  ///
  /// In en, this message translates to:
  /// **'Arrange the toolbar and the popup that appears when you select text'**
  String get settingsEditorButtonsHint;

  /// No description provided for @editorButtonsToolbar.
  ///
  /// In en, this message translates to:
  /// **'Toolbar'**
  String get editorButtonsToolbar;

  /// No description provided for @editorButtonsToolbarHint.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder. Tap the eye to hide a button. Buttons that don\'t fit go under •••.'**
  String get editorButtonsToolbarHint;

  /// No description provided for @editorButtonsPopup.
  ///
  /// In en, this message translates to:
  /// **'Selection popup'**
  String get editorButtonsPopup;

  /// No description provided for @editorButtonsPopupHint.
  ///
  /// In en, this message translates to:
  /// **'Shown before Copy and Paste when you select text. Drag to reorder.'**
  String get editorButtonsPopupHint;

  /// No description provided for @editorButtonsHold.
  ///
  /// In en, this message translates to:
  /// **'hold: {action}'**
  String editorButtonsHold(String action);

  /// No description provided for @editorButtonsReset.
  ///
  /// In en, this message translates to:
  /// **'Reset to default'**
  String get editorButtonsReset;

  /// No description provided for @editorButtonsCustomHint.
  ///
  /// In en, this message translates to:
  /// **'Your own buttons insert text or Markdown with one tap. Tap one to edit it.'**
  String get editorButtonsCustomHint;

  /// No description provided for @editorCustomButtonAdd.
  ///
  /// In en, this message translates to:
  /// **'Add custom button'**
  String get editorCustomButtonAdd;

  /// No description provided for @editorCustomButtonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit button'**
  String get editorCustomButtonEdit;

  /// No description provided for @editorCustomButtonName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get editorCustomButtonName;

  /// No description provided for @editorCustomButtonNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Gratitude'**
  String get editorCustomButtonNameHint;

  /// No description provided for @editorCustomButtonSymbol.
  ///
  /// In en, this message translates to:
  /// **'Button shows'**
  String get editorCustomButtonSymbol;

  /// No description provided for @editorCustomButtonSymbolHint.
  ///
  /// In en, this message translates to:
  /// **'An emoji or 1–2 letters, e.g. 🙏'**
  String get editorCustomButtonSymbolHint;

  /// No description provided for @editorCustomButtonText.
  ///
  /// In en, this message translates to:
  /// **'Inserts'**
  String get editorCustomButtonText;

  /// No description provided for @editorCustomButtonTextHint.
  ///
  /// In en, this message translates to:
  /// **'Text or Markdown, e.g. ## Grateful for'**
  String get editorCustomButtonTextHint;

  /// No description provided for @editorCustomButtonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete button'**
  String get editorCustomButtonDelete;

  /// No description provided for @editorCustomButtonUnnamed.
  ///
  /// In en, this message translates to:
  /// **'Custom button'**
  String get editorCustomButtonUnnamed;

  /// No description provided for @settingsWritingPrompts.
  ///
  /// In en, this message translates to:
  /// **'Writing Prompts'**
  String get settingsWritingPrompts;

  /// No description provided for @settingsWritingPromptsHint.
  ///
  /// In en, this message translates to:
  /// **'Show a gentle question in empty new entries'**
  String get settingsWritingPromptsHint;

  /// No description provided for @bulkDeleted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 entry deleted} other{{count} entries deleted}}'**
  String bulkDeleted(int count);

  /// No description provided for @pageCalendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get pageCalendarTitle;

  /// No description provided for @viewLayoutList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get viewLayoutList;

  /// No description provided for @viewLayoutGrid.
  ///
  /// In en, this message translates to:
  /// **'Grid'**
  String get viewLayoutGrid;

  /// No description provided for @settingsNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotificationsTitle;

  /// No description provided for @settingsDailyReminderOnboarding.
  ///
  /// In en, this message translates to:
  /// **'Enable daily reminders to keep yourself consistent!'**
  String get settingsDailyReminderOnboarding;

  /// No description provided for @settingsNotificationsPermissionsPrompt.
  ///
  /// In en, this message translates to:
  /// **'The \'schedule alarms\' permission will be requested to send the reminder at a random moment or at your preferred time.'**
  String get settingsNotificationsPermissionsPrompt;

  /// No description provided for @settingsDailyReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Reminder'**
  String get settingsDailyReminderTitle;

  /// No description provided for @settingsOnThisDayDescription.
  ///
  /// In en, this message translates to:
  /// **'Revisit past memories'**
  String get settingsOnThisDayDescription;

  /// No description provided for @settingsDailyReminderDescription.
  ///
  /// In en, this message translates to:
  /// **'A gentle reminder each day'**
  String get settingsDailyReminderDescription;

  /// No description provided for @settingsReminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder Time'**
  String get settingsReminderTime;

  /// No description provided for @settingsFixedReminderTimeTitle.
  ///
  /// In en, this message translates to:
  /// **'Fixed Reminder Time'**
  String get settingsFixedReminderTimeTitle;

  /// No description provided for @settingsFixedReminderTimeDescription.
  ///
  /// In en, this message translates to:
  /// **'Pick a fixed time for the reminder'**
  String get settingsFixedReminderTimeDescription;

  /// No description provided for @settingsAlwaysSendReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Always Send Reminder'**
  String get settingsAlwaysSendReminderTitle;

  /// No description provided for @settingsAlwaysSendReminderDescription.
  ///
  /// In en, this message translates to:
  /// **'Send reminder even if a log was already started'**
  String get settingsAlwaysSendReminderDescription;

  /// No description provided for @settingsCustomizeNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Customize Notifications'**
  String get settingsCustomizeNotificationTitle;

  /// No description provided for @settingsTemplatesTitle.
  ///
  /// In en, this message translates to:
  /// **'Templates'**
  String get settingsTemplatesTitle;

  /// No description provided for @settingsDefaultTemplate.
  ///
  /// In en, this message translates to:
  /// **'Default Template'**
  String get settingsDefaultTemplate;

  /// No description provided for @manageTemplates.
  ///
  /// In en, this message translates to:
  /// **'Manage Templates'**
  String get manageTemplates;

  /// No description provided for @addTemplate.
  ///
  /// In en, this message translates to:
  /// **'Add a Template'**
  String get addTemplate;

  /// No description provided for @newTemplate.
  ///
  /// In en, this message translates to:
  /// **'New Template'**
  String get newTemplate;

  /// No description provided for @noTemplateTitle.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get noTemplateTitle;

  /// No description provided for @noTemplatesDescription.
  ///
  /// In en, this message translates to:
  /// **'No templates created yet…'**
  String get noTemplatesDescription;

  /// No description provided for @templateVariableTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get templateVariableTime;

  /// No description provided for @templateDefaultTimestampTitle.
  ///
  /// In en, this message translates to:
  /// **'Timestamp'**
  String get templateDefaultTimestampTitle;

  /// No description provided for @templateDefaultTimestampBody.
  ///
  /// In en, this message translates to:
  /// **'{date} - {time}:'**
  String templateDefaultTimestampBody(Object date, Object time);

  /// No description provided for @templateDefaultSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Day Summary'**
  String get templateDefaultSummaryTitle;

  /// No description provided for @templateDefaultSummaryBody.
  ///
  /// In en, this message translates to:
  /// **'### Summary\n- \n\n### Quote\n> '**
  String get templateDefaultSummaryBody;

  /// No description provided for @templateDefaultReflectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Reflection'**
  String get templateDefaultReflectionTitle;

  /// No description provided for @templateDefaultReflectionBody.
  ///
  /// In en, this message translates to:
  /// **'### What did you enjoy about today?\n- \n\n### What are you thankful for?\n- \n\n### What are you looking forward to?\n- '**
  String get templateDefaultReflectionBody;

  /// No description provided for @settingsTagsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get settingsTagsTitle;

  /// No description provided for @manageTags.
  ///
  /// In en, this message translates to:
  /// **'Manage Tags'**
  String get manageTags;

  /// No description provided for @tagTypeLabelTitle.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get tagTypeLabelTitle;

  /// No description provided for @tagTypeTrackerTitle.
  ///
  /// In en, this message translates to:
  /// **'Tracker'**
  String get tagTypeTrackerTitle;

  /// No description provided for @nameHint.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameHint;

  /// No description provided for @tagColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get tagColorLabel;

  /// No description provided for @iconPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose Icon'**
  String get iconPickerTitle;

  /// No description provided for @iconPickerIconsTab.
  ///
  /// In en, this message translates to:
  /// **'Icons'**
  String get iconPickerIconsTab;

  /// No description provided for @iconPickerCustomTab.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get iconPickerCustomTab;

  /// No description provided for @iconPickerSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search icons…'**
  String get iconPickerSearchHint;

  /// No description provided for @colorPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose Color'**
  String get colorPickerTitle;

  /// No description provided for @colorPickerPaletteTab.
  ///
  /// In en, this message translates to:
  /// **'Colors'**
  String get colorPickerPaletteTab;

  /// No description provided for @iconGroupMoodPeople.
  ///
  /// In en, this message translates to:
  /// **'Mood & People'**
  String get iconGroupMoodPeople;

  /// No description provided for @iconGroupHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get iconGroupHealth;

  /// No description provided for @iconGroupWorkFinance.
  ///
  /// In en, this message translates to:
  /// **'Work & Finance'**
  String get iconGroupWorkFinance;

  /// No description provided for @iconGroupHabitsGoals.
  ///
  /// In en, this message translates to:
  /// **'Habits & Goals'**
  String get iconGroupHabitsGoals;

  /// No description provided for @iconGroupNature.
  ///
  /// In en, this message translates to:
  /// **'Nature'**
  String get iconGroupNature;

  /// No description provided for @iconGroupFoodDrink.
  ///
  /// In en, this message translates to:
  /// **'Food & Drink'**
  String get iconGroupFoodDrink;

  /// No description provided for @iconGroupHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get iconGroupHome;

  /// No description provided for @iconGroupTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get iconGroupTravel;

  /// No description provided for @iconGroupSymbols.
  ///
  /// In en, this message translates to:
  /// **'Symbols'**
  String get iconGroupSymbols;

  /// No description provided for @tagCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get tagCategoryLabel;

  /// No description provided for @tagLabel.
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get tagLabel;

  /// No description provided for @tagCategoryUncategorized.
  ///
  /// In en, this message translates to:
  /// **'Uncategorized'**
  String get tagCategoryUncategorized;

  /// No description provided for @newCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'New Category'**
  String get newCategoryTitle;

  /// No description provided for @shareButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareButtonLabel;

  /// No description provided for @importErrorDescription.
  ///
  /// In en, this message translates to:
  /// **'Failed to import file!'**
  String get importErrorDescription;

  /// No description provided for @exportErrorDescription.
  ///
  /// In en, this message translates to:
  /// **'Failed to export file!'**
  String get exportErrorDescription;

  /// No description provided for @deleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteTitle;

  /// No description provided for @deleteTagMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?{count, plural, =0{} =1{ It is used in 1 log.} other{ It is used in {count} logs.}}'**
  String deleteTagMessage(num count, Object name);

  /// No description provided for @deleteCategoryMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?{count, plural, =0{} =1{ Its 1 tag will also be deleted.} other{ Its {count} tags will also be deleted.}}'**
  String deleteCategoryMessage(num count, Object name);

  /// No description provided for @deleteTemplateMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?'**
  String deleteTemplateMessage(Object name);

  /// No description provided for @filterTagsTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filterTagsTitle;

  /// No description provided for @tagFilterModeAny.
  ///
  /// In en, this message translates to:
  /// **'Any Tag'**
  String get tagFilterModeAny;

  /// No description provided for @tagFilterModeAll.
  ///
  /// In en, this message translates to:
  /// **'All Tags'**
  String get tagFilterModeAll;

  /// No description provided for @clearAllFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get clearAllFilters;

  /// No description provided for @noTagsFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'No Tags'**
  String get noTagsFilterLabel;

  /// No description provided for @addTagsTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Tags'**
  String get addTagsTitle;

  /// No description provided for @addTagsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search tags…'**
  String get addTagsSearchHint;

  /// No description provided for @tagPickerSortManualLabel.
  ///
  /// In en, this message translates to:
  /// **'Manual order'**
  String get tagPickerSortManualLabel;

  /// No description provided for @tagPickerSortUsageLabel.
  ///
  /// In en, this message translates to:
  /// **'Sort by usage'**
  String get tagPickerSortUsageLabel;

  /// No description provided for @tagPickerFrequent.
  ///
  /// In en, this message translates to:
  /// **'Frequent'**
  String get tagPickerFrequent;

  /// No description provided for @tagPickerFrequentWindow.
  ///
  /// In en, this message translates to:
  /// **'Last 60 days'**
  String get tagPickerFrequentWindow;

  /// No description provided for @tagsSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String tagsSelectedCount(int count);

  /// No description provided for @tagsMoveToCategory.
  ///
  /// In en, this message translates to:
  /// **'Move to category'**
  String get tagsMoveToCategory;

  /// No description provided for @tagsMovedToCategory.
  ///
  /// In en, this message translates to:
  /// **'Moved {count, plural, =1{1 tag} other{{count} tags}} to {category}'**
  String tagsMovedToCategory(int count, String category);

  /// No description provided for @favouriteTagLockedNote.
  ///
  /// In en, this message translates to:
  /// **'Set with the star button. Only the colour can be changed.'**
  String get favouriteTagLockedNote;

  /// No description provided for @tagFavoriteName.
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get tagFavoriteName;

  /// No description provided for @tagEnergyName.
  ///
  /// In en, this message translates to:
  /// **'Energy'**
  String get tagEnergyName;

  /// No description provided for @tagCategoryActivitiesName.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get tagCategoryActivitiesName;

  /// No description provided for @tagExerciseName.
  ///
  /// In en, this message translates to:
  /// **'Exercise'**
  String get tagExerciseName;

  /// No description provided for @tagSocializingName.
  ///
  /// In en, this message translates to:
  /// **'Socializing'**
  String get tagSocializingName;

  /// No description provided for @tagHobbyName.
  ///
  /// In en, this message translates to:
  /// **'Hobby'**
  String get tagHobbyName;

  /// No description provided for @tagEntertainmentName.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get tagEntertainmentName;

  /// No description provided for @tagDiningName.
  ///
  /// In en, this message translates to:
  /// **'Dining'**
  String get tagDiningName;

  /// No description provided for @tagChoresName.
  ///
  /// In en, this message translates to:
  /// **'Chores'**
  String get tagChoresName;

  /// No description provided for @tagCategoryEmotionsName.
  ///
  /// In en, this message translates to:
  /// **'Emotions'**
  String get tagCategoryEmotionsName;

  /// No description provided for @tagExcitedName.
  ///
  /// In en, this message translates to:
  /// **'Excited'**
  String get tagExcitedName;

  /// No description provided for @tagGratefulName.
  ///
  /// In en, this message translates to:
  /// **'Grateful'**
  String get tagGratefulName;

  /// No description provided for @tagCalmName.
  ///
  /// In en, this message translates to:
  /// **'Calm'**
  String get tagCalmName;

  /// No description provided for @tagTiredName.
  ///
  /// In en, this message translates to:
  /// **'Tired'**
  String get tagTiredName;

  /// No description provided for @tagAnxiousName.
  ///
  /// In en, this message translates to:
  /// **'Anxious'**
  String get tagAnxiousName;

  /// No description provided for @tagAnnoyedName.
  ///
  /// In en, this message translates to:
  /// **'Annoyed'**
  String get tagAnnoyedName;

  /// No description provided for @welcomeLogBodyText.
  ///
  /// In en, this message translates to:
  /// **'## Welcome to Daily You\n\n> Every day is worth remembering, capture it!\n\n**Daily You** is free, [open source](https://github.com/Demizo/Daily_You), and community supported. Built around the belief that your diary should be yours, not a product:\n\n- No ads\n- No locked features\n- No tracking or data collection\n\nWhether you\'re journaling, reflecting, or just noting what made you smile, **Daily You** gives you a private space that\'s _truly your own_.'**
  String get welcomeLogBodyText;

  /// No description provided for @settingsStorageTitle.
  ///
  /// In en, this message translates to:
  /// **'Storage & Sync'**
  String get settingsStorageTitle;

  /// No description provided for @settingsImageQuality.
  ///
  /// In en, this message translates to:
  /// **'Image Quality'**
  String get settingsImageQuality;

  /// No description provided for @settingsMediaQualityTitle.
  ///
  /// In en, this message translates to:
  /// **'Media Quality'**
  String get settingsMediaQualityTitle;

  /// No description provided for @imageQualityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get imageQualityHigh;

  /// No description provided for @imageQualityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get imageQualityMedium;

  /// No description provided for @imageQualityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get imageQualityLow;

  /// No description provided for @imageQualityNoCompression.
  ///
  /// In en, this message translates to:
  /// **'No Compression'**
  String get imageQualityNoCompression;

  /// No description provided for @settingsStorageUsage.
  ///
  /// In en, this message translates to:
  /// **'Storage Usage'**
  String get settingsStorageUsage;

  /// No description provided for @settingsLogFolder.
  ///
  /// In en, this message translates to:
  /// **'Log Folder'**
  String get settingsLogFolder;

  /// No description provided for @settingsImageFolder.
  ///
  /// In en, this message translates to:
  /// **'Image Folder'**
  String get settingsImageFolder;

  /// No description provided for @settingsExternalSyncTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync with External Location'**
  String get settingsExternalSyncTitle;

  /// No description provided for @chooseFolderHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a folder'**
  String get chooseFolderHint;

  /// No description provided for @warningTitle.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get warningTitle;

  /// No description provided for @logFolderWarningDescription.
  ///
  /// In en, this message translates to:
  /// **'The selected folder already contains a \'daily_you.db\' file, it will be used to overwrite your existing logs!'**
  String get logFolderWarningDescription;

  /// No description provided for @errorTitle.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get errorTitle;

  /// No description provided for @logFolderErrorDescription.
  ///
  /// In en, this message translates to:
  /// **'Failed to change log folder!'**
  String get logFolderErrorDescription;

  /// No description provided for @imageFolderErrorDescription.
  ///
  /// In en, this message translates to:
  /// **'Failed to change image folder!'**
  String get imageFolderErrorDescription;

  /// No description provided for @syncErrorDescription.
  ///
  /// In en, this message translates to:
  /// **'Failed to sync with the external location!'**
  String get syncErrorDescription;

  /// No description provided for @backupErrorDescription.
  ///
  /// In en, this message translates to:
  /// **'Failed to create backup!'**
  String get backupErrorDescription;

  /// No description provided for @restoreErrorDescription.
  ///
  /// In en, this message translates to:
  /// **'Failed to restore backup!'**
  String get restoreErrorDescription;

  /// No description provided for @settingsBackupRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup & Restore'**
  String get settingsBackupRestoreTitle;

  /// No description provided for @settingsBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get settingsBackup;

  /// No description provided for @settingsBackupFolder.
  ///
  /// In en, this message translates to:
  /// **'Backup folder'**
  String get settingsBackupFolder;

  /// No description provided for @settingsBackupFolderUnset.
  ///
  /// In en, this message translates to:
  /// **'Chosen on your first backup'**
  String get settingsBackupFolderUnset;

  /// No description provided for @settingsRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get settingsRestore;

  /// No description provided for @settingsRestorePromptDescription.
  ///
  /// In en, this message translates to:
  /// **'Restoring a backup will overwrite your existing data!'**
  String get settingsRestorePromptDescription;

  /// No description provided for @settingsBackupPasswordProtect.
  ///
  /// In en, this message translates to:
  /// **'Password Protect Backups'**
  String get settingsBackupPasswordProtect;

  /// No description provided for @backupEncryptedTitle.
  ///
  /// In en, this message translates to:
  /// **'Encrypted Backup'**
  String get backupEncryptedTitle;

  /// No description provided for @backupEncryptedContent.
  ///
  /// In en, this message translates to:
  /// **'This backup is password protected.'**
  String get backupEncryptedContent;

  /// No description provided for @settingsAutoBackup.
  ///
  /// In en, this message translates to:
  /// **'Automatic Backups'**
  String get settingsAutoBackup;

  /// No description provided for @settingsAutoBackupLocation.
  ///
  /// In en, this message translates to:
  /// **'Backup Location'**
  String get settingsAutoBackupLocation;

  /// No description provided for @settingsAutoBackupInterval.
  ///
  /// In en, this message translates to:
  /// **'Backup Interval'**
  String get settingsAutoBackupInterval;

  /// No description provided for @settingsAutoBackupIntervalDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get settingsAutoBackupIntervalDaily;

  /// No description provided for @settingsAutoBackupIntervalWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get settingsAutoBackupIntervalWeekly;

  /// No description provided for @settingsAutoBackupIntervalMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get settingsAutoBackupIntervalMonthly;

  /// No description provided for @settingsAutoBackupMaxCount.
  ///
  /// In en, this message translates to:
  /// **'Backups To Keep'**
  String get settingsAutoBackupMaxCount;

  /// No description provided for @settingsAutoBackupRequireCharging.
  ///
  /// In en, this message translates to:
  /// **'Only While Charging'**
  String get settingsAutoBackupRequireCharging;

  /// No description provided for @settingsBackupLast.
  ///
  /// In en, this message translates to:
  /// **'Last backup {time}'**
  String settingsBackupLast(Object time);

  /// No description provided for @settingsBackupNever.
  ///
  /// In en, this message translates to:
  /// **'Never backed up'**
  String get settingsBackupNever;

  /// No description provided for @settingsAutoBackupNext.
  ///
  /// In en, this message translates to:
  /// **'Next backup {time}'**
  String settingsAutoBackupNext(Object time);

  /// No description provided for @settingsAutoBackupKeepAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get settingsAutoBackupKeepAll;

  /// No description provided for @autoBackupFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup Failed'**
  String get autoBackupFailedTitle;

  /// No description provided for @tranferStatus.
  ///
  /// In en, this message translates to:
  /// **'Transferring… {percent}%'**
  String tranferStatus(Object percent);

  /// No description provided for @creatingBackupStatus.
  ///
  /// In en, this message translates to:
  /// **'Creating Backup… {percent}%'**
  String creatingBackupStatus(Object percent);

  /// No description provided for @restoringBackupStatus.
  ///
  /// In en, this message translates to:
  /// **'Restoring Backup… {percent}%'**
  String restoringBackupStatus(Object percent);

  /// No description provided for @encryptingBackupStatus.
  ///
  /// In en, this message translates to:
  /// **'Encrypting Backup… {percent}%'**
  String encryptingBackupStatus(Object percent);

  /// No description provided for @decryptingBackupStatus.
  ///
  /// In en, this message translates to:
  /// **'Decrypting Backup… {percent}%'**
  String decryptingBackupStatus(Object percent);

  /// No description provided for @cleanUpStatus.
  ///
  /// In en, this message translates to:
  /// **'Cleaning Up…'**
  String get cleanUpStatus;

  /// No description provided for @migratingImagesStatus.
  ///
  /// In en, this message translates to:
  /// **'Migrating photos… {current}/{total}'**
  String migratingImagesStatus(Object current, Object total);

  /// No description provided for @settingsExport.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get settingsExport;

  /// No description provided for @settingsExportToAnotherFormat.
  ///
  /// In en, this message translates to:
  /// **'Export To Another Format'**
  String get settingsExportToAnotherFormat;

  /// No description provided for @settingsExportFormatDescription.
  ///
  /// In en, this message translates to:
  /// **'This should not be used as a backup!'**
  String get settingsExportFormatDescription;

  /// No description provided for @exportLogs.
  ///
  /// In en, this message translates to:
  /// **'Export Logs'**
  String get exportLogs;

  /// No description provided for @exportImages.
  ///
  /// In en, this message translates to:
  /// **'Export Images'**
  String get exportImages;

  /// No description provided for @exportIncludeTitle.
  ///
  /// In en, this message translates to:
  /// **'Include'**
  String get exportIncludeTitle;

  /// No description provided for @settingsImport.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get settingsImport;

  /// No description provided for @settingsImportFromAnotherApp.
  ///
  /// In en, this message translates to:
  /// **'Import From Another App'**
  String get settingsImportFromAnotherApp;

  /// No description provided for @settingsTranslateCallToAction.
  ///
  /// In en, this message translates to:
  /// **'Everyone should have access to a journal!'**
  String get settingsTranslateCallToAction;

  /// No description provided for @settingsHelpTranslate.
  ///
  /// In en, this message translates to:
  /// **'Help Translate'**
  String get settingsHelpTranslate;

  /// No description provided for @importLogs.
  ///
  /// In en, this message translates to:
  /// **'Import Logs'**
  String get importLogs;

  /// No description provided for @importImages.
  ///
  /// In en, this message translates to:
  /// **'Import Images'**
  String get importImages;

  /// No description provided for @logFormatTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose Format'**
  String get logFormatTitle;

  /// No description provided for @logFormatDescription.
  ///
  /// In en, this message translates to:
  /// **'Another app\'s format may not support all features. Please report any issues since third party formats may change at any time. This will not impact existing logs!'**
  String get logFormatDescription;

  /// No description provided for @formatDailyYouJson.
  ///
  /// In en, this message translates to:
  /// **'Daily You (JSON)'**
  String get formatDailyYouJson;

  /// No description provided for @formatDaybook.
  ///
  /// In en, this message translates to:
  /// **'Daybook'**
  String get formatDaybook;

  /// No description provided for @formatDaylio.
  ///
  /// In en, this message translates to:
  /// **'Daylio'**
  String get formatDaylio;

  /// No description provided for @formatDiarium.
  ///
  /// In en, this message translates to:
  /// **'Diarium'**
  String get formatDiarium;

  /// No description provided for @formatDiaro.
  ///
  /// In en, this message translates to:
  /// **'Diaro'**
  String get formatDiaro;

  /// No description provided for @formatMyBrain.
  ///
  /// In en, this message translates to:
  /// **'My Brain'**
  String get formatMyBrain;

  /// No description provided for @formatOneShot.
  ///
  /// In en, this message translates to:
  /// **'OneShot'**
  String get formatOneShot;

  /// No description provided for @formatPixels.
  ///
  /// In en, this message translates to:
  /// **'Pixels'**
  String get formatPixels;

  /// No description provided for @formatMarkdown.
  ///
  /// In en, this message translates to:
  /// **'Markdown'**
  String get formatMarkdown;

  /// No description provided for @settingsDeleteAllLogsTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete All Logs'**
  String get settingsDeleteAllLogsTitle;

  /// No description provided for @settingsDeleteAllLogsDescription.
  ///
  /// In en, this message translates to:
  /// **'Do you want to delete all of your logs?'**
  String get settingsDeleteAllLogsDescription;

  /// No description provided for @settingsDeleteAllLogsPrompt.
  ///
  /// In en, this message translates to:
  /// **'Enter \'{prompt}\' to confirm. This cannot be undone!'**
  String settingsDeleteAllLogsPrompt(Object prompt);

  /// No description provided for @settingsLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageTitle;

  /// No description provided for @settingsAppLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'App Language'**
  String get settingsAppLanguageTitle;

  /// No description provided for @settingsOverrideAppLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Override App Language'**
  String get settingsOverrideAppLanguageTitle;

  /// No description provided for @settingsSecurityTitle.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get settingsSecurityTitle;

  /// No description provided for @settingsSecurityRequirePassword.
  ///
  /// In en, this message translates to:
  /// **'Require Password'**
  String get settingsSecurityRequirePassword;

  /// No description provided for @settingsSecurityEnterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter Password'**
  String get settingsSecurityEnterPassword;

  /// No description provided for @settingsSecuritySetPassword.
  ///
  /// In en, this message translates to:
  /// **'Set Password'**
  String get settingsSecuritySetPassword;

  /// No description provided for @settingsSecurityChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get settingsSecurityChangePassword;

  /// No description provided for @settingsSecurityPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get settingsSecurityPassword;

  /// No description provided for @settingsSecurityConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get settingsSecurityConfirmPassword;

  /// No description provided for @settingsSecurityOldPassword.
  ///
  /// In en, this message translates to:
  /// **'Old Password'**
  String get settingsSecurityOldPassword;

  /// No description provided for @settingsSecurityIncorrectPassword.
  ///
  /// In en, this message translates to:
  /// **'Incorrect Password'**
  String get settingsSecurityIncorrectPassword;

  /// No description provided for @settingsSecurityPasswordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get settingsSecurityPasswordsDoNotMatch;

  /// No description provided for @requiredPrompt.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get requiredPrompt;

  /// No description provided for @settingsSecurityBiometricUnlock.
  ///
  /// In en, this message translates to:
  /// **'Biometric Unlock'**
  String get settingsSecurityBiometricUnlock;

  /// No description provided for @unlockAppPrompt.
  ///
  /// In en, this message translates to:
  /// **'Unlock the app'**
  String get unlockAppPrompt;

  /// No description provided for @settingsAboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAboutTitle;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersion;

  /// No description provided for @settingsLicense.
  ///
  /// In en, this message translates to:
  /// **'License'**
  String get settingsLicense;

  /// No description provided for @licenseGPLv3.
  ///
  /// In en, this message translates to:
  /// **'GPL-3.0'**
  String get licenseGPLv3;

  /// No description provided for @settingsSourceCode.
  ///
  /// In en, this message translates to:
  /// **'Source Code'**
  String get settingsSourceCode;

  /// No description provided for @settingsOpenSourceLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open Source Licenses'**
  String get settingsOpenSourceLicenses;

  /// No description provided for @settingsMadeWithLove.
  ///
  /// In en, this message translates to:
  /// **'Made with ❤️'**
  String get settingsMadeWithLove;

  /// No description provided for @settingsConsiderSupporting.
  ///
  /// In en, this message translates to:
  /// **'consider supporting'**
  String get settingsConsiderSupporting;

  /// No description provided for @imagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get imagesTitle;

  /// No description provided for @audioTitle.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get audioTitle;

  /// No description provided for @videoTitle.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get videoTitle;

  /// No description provided for @tagMoodTitle.
  ///
  /// In en, this message translates to:
  /// **'Mood'**
  String get tagMoodTitle;

  /// No description provided for @calendarTagDisplayLabel.
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get calendarTagDisplayLabel;

  /// No description provided for @selectTagTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Tag'**
  String get selectTagTitle;

  /// No description provided for @labelPresentLabel.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get labelPresentLabel;

  /// No description provided for @labelAbsentLabel.
  ///
  /// In en, this message translates to:
  /// **'Absent'**
  String get labelAbsentLabel;

  /// No description provided for @labelCoverageLabel.
  ///
  /// In en, this message translates to:
  /// **'Coverage'**
  String get labelCoverageLabel;

  /// No description provided for @chartDistributionTitle.
  ///
  /// In en, this message translates to:
  /// **'{tag} Distribution'**
  String chartDistributionTitle(Object tag);

  /// No description provided for @shareAddToLogPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a log'**
  String get shareAddToLogPickerTitle;

  /// No description provided for @attachmentAddErrorDescription.
  ///
  /// In en, this message translates to:
  /// **'Failed to add attachment!'**
  String get attachmentAddErrorDescription;

  /// No description provided for @attachmentLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open this attachment'**
  String get attachmentLoadFailed;

  /// No description provided for @attachmentNoAppToOpen.
  ///
  /// In en, this message translates to:
  /// **'No app can open this attachment'**
  String get attachmentNoAppToOpen;

  /// No description provided for @recorderDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard recording?'**
  String get recorderDiscardTitle;

  /// No description provided for @recorderDiscardDescription.
  ///
  /// In en, this message translates to:
  /// **'This recording will be deleted.'**
  String get recorderDiscardDescription;

  /// No description provided for @recorderDiscardAction.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get recorderDiscardAction;

  /// No description provided for @recorderPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Microphone permission is required to record audio'**
  String get recorderPermissionDenied;

  /// No description provided for @recorderErrorDescription.
  ///
  /// In en, this message translates to:
  /// **'Failed to record audio!'**
  String get recorderErrorDescription;

  /// No description provided for @searchMatchCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 match} other{{count} matches}}'**
  String searchMatchCount(int count);

  /// No description provided for @searchMatchPosition.
  ///
  /// In en, this message translates to:
  /// **'{current} of {total}'**
  String searchMatchPosition(int current, int total);

  /// No description provided for @searchPreviousMatch.
  ///
  /// In en, this message translates to:
  /// **'Previous match'**
  String get searchPreviousMatch;

  /// No description provided for @searchNextMatch.
  ///
  /// In en, this message translates to:
  /// **'Next match'**
  String get searchNextMatch;

  /// No description provided for @searchClearHighlights.
  ///
  /// In en, this message translates to:
  /// **'Clear highlights'**
  String get searchClearHighlights;

  /// No description provided for @galleryJumpToMonth.
  ///
  /// In en, this message translates to:
  /// **'Jump to month'**
  String get galleryJumpToMonth;

  /// No description provided for @galleryMonthEntries.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No entries} one{1 entry} other{{count} entries}}'**
  String galleryMonthEntries(int count);

  /// No description provided for @jumpToYearTitle.
  ///
  /// In en, this message translates to:
  /// **'Jump to year'**
  String get jumpToYearTitle;

  /// No description provided for @jumpToDateTitle.
  ///
  /// In en, this message translates to:
  /// **'Jump to date'**
  String get jumpToDateTitle;

  /// No description provided for @jumpTypeDate.
  ///
  /// In en, this message translates to:
  /// **'Type a date'**
  String get jumpTypeDate;

  /// No description provided for @jumpBackToMonths.
  ///
  /// In en, this message translates to:
  /// **'Back to months'**
  String get jumpBackToMonths;

  /// No description provided for @jumpEnterDate.
  ///
  /// In en, this message translates to:
  /// **'Enter date'**
  String get jumpEnterDate;

  /// No description provided for @jumpDateInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a date like {format}'**
  String jumpDateInvalid(String format);

  /// No description provided for @jumpDateOutOfRange.
  ///
  /// In en, this message translates to:
  /// **'That date is outside your journal'**
  String get jumpDateOutOfRange;

  /// No description provided for @jumpNoEntriesInMonth.
  ///
  /// In en, this message translates to:
  /// **'No entries in {month}. Pick another date.'**
  String jumpNoEntriesInMonth(String month);

  /// No description provided for @jumpNoEntriesOnDay.
  ///
  /// In en, this message translates to:
  /// **'No entries on {date}'**
  String jumpNoEntriesOnDay(String date);

  /// No description provided for @galleryUpcoming.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Upcoming · 1 entry} other{Upcoming · {count} entries}}'**
  String galleryUpcoming(int count);

  /// No description provided for @upcomingTitle.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcomingTitle;

  /// No description provided for @settingsFutureEntries.
  ///
  /// In en, this message translates to:
  /// **'Allow future entries'**
  String get settingsFutureEntries;

  /// No description provided for @settingsFutureEntriesHint.
  ///
  /// In en, this message translates to:
  /// **'Write entries for days ahead, up to 12 months. They stay out of stats and flashbacks until their day.'**
  String get settingsFutureEntriesHint;

  /// No description provided for @linkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link to entry copied'**
  String get linkCopied;

  /// No description provided for @linkEntryMissing.
  ///
  /// In en, this message translates to:
  /// **'That entry no longer exists'**
  String get linkEntryMissing;

  /// No description provided for @linkCannotOpen.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open this link'**
  String get linkCannotOpen;

  /// No description provided for @linkAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add link'**
  String get linkAddTitle;

  /// No description provided for @linkKindEntry.
  ///
  /// In en, this message translates to:
  /// **'Entry'**
  String get linkKindEntry;

  /// No description provided for @linkKindWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get linkKindWebsite;

  /// No description provided for @linkTextToShow.
  ///
  /// In en, this message translates to:
  /// **'Text to show'**
  String get linkTextToShow;

  /// No description provided for @linkChooseEntry.
  ///
  /// In en, this message translates to:
  /// **'Choose an entry'**
  String get linkChooseEntry;

  /// No description provided for @linkClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get linkClear;

  /// No description provided for @linkWebAddress.
  ///
  /// In en, this message translates to:
  /// **'Web address'**
  String get linkWebAddress;

  /// No description provided for @linkAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get linkAdd;

  /// No description provided for @linkAnyDate.
  ///
  /// In en, this message translates to:
  /// **'Any date'**
  String get linkAnyDate;

  /// No description provided for @linkCopyToEntry.
  ///
  /// In en, this message translates to:
  /// **'Copy link to entry'**
  String get linkCopyToEntry;

  /// No description provided for @shareEntry.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareEntry;

  /// No description provided for @editorPlace.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get editorPlace;

  /// No description provided for @placeAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a place'**
  String get placeAddTitle;

  /// No description provided for @placeTypeHint.
  ///
  /// In en, this message translates to:
  /// **'Type a place'**
  String get placeTypeHint;

  /// No description provided for @placePasteCopied.
  ///
  /// In en, this message translates to:
  /// **'Paste copied place'**
  String get placePasteCopied;

  /// No description provided for @placeFindInMaps.
  ///
  /// In en, this message translates to:
  /// **'Find in Google Maps'**
  String get placeFindInMaps;

  /// No description provided for @placeFindInMapsHint.
  ///
  /// In en, this message translates to:
  /// **'Pick a place, tap Share, then Daily You'**
  String get placeFindInMapsHint;

  /// No description provided for @placeSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved places'**
  String get placeSaved;

  /// No description provided for @placeSavedEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add the places you go often, like Home or Work, to put them in an entry with one tap.'**
  String get placeSavedEmpty;

  /// No description provided for @placeManageSaved.
  ///
  /// In en, this message translates to:
  /// **'Manage saved places'**
  String get placeManageSaved;

  /// No description provided for @placeNewSaved.
  ///
  /// In en, this message translates to:
  /// **'New place'**
  String get placeNewSaved;

  /// No description provided for @placeName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get placeName;

  /// No description provided for @placeMapLink.
  ///
  /// In en, this message translates to:
  /// **'Map link (optional)'**
  String get placeMapLink;

  /// No description provided for @placeMapLinkHint.
  ///
  /// In en, this message translates to:
  /// **'In Google Maps, tap Share on the place, then Copy, and paste it here.'**
  String get placeMapLinkHint;

  /// No description provided for @placeHasMapSpot.
  ///
  /// In en, this message translates to:
  /// **'Opens in Maps'**
  String get placeHasMapSpot;

  /// No description provided for @placeDescription.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get placeDescription;

  /// No description provided for @placeDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Shows under the name'**
  String get placeDescriptionHint;

  /// No description provided for @placeSearchNameHint.
  ///
  /// In en, this message translates to:
  /// **'Searches this name in Google Maps'**
  String get placeSearchNameHint;

  /// No description provided for @placeNoMapSpot.
  ///
  /// In en, this message translates to:
  /// **'Searches its name in Maps'**
  String get placeNoMapSpot;

  /// No description provided for @settingsLocations.
  ///
  /// In en, this message translates to:
  /// **'Locations'**
  String get settingsLocations;

  /// No description provided for @settingsShowLocationButtons.
  ///
  /// In en, this message translates to:
  /// **'Show location buttons'**
  String get settingsShowLocationButtons;

  /// No description provided for @settingsShowLocationButtonsHint.
  ///
  /// In en, this message translates to:
  /// **'In the entry view and the Timeline. Tap one to open it in Maps.'**
  String get settingsShowLocationButtonsHint;

  /// No description provided for @placeSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search places'**
  String get placeSearchHint;

  /// No description provided for @placeAddTyped.
  ///
  /// In en, this message translates to:
  /// **'Add \"{name}\"'**
  String placeAddTyped(String name);

  /// No description provided for @placeAddTypedHint.
  ///
  /// In en, this message translates to:
  /// **'New place, name only'**
  String get placeAddTypedHint;

  /// No description provided for @placeSearchInMaps.
  ///
  /// In en, this message translates to:
  /// **'Search \"{name}\" in Google Maps'**
  String placeSearchInMaps(String name);

  /// No description provided for @placeSearchInMapsHint.
  ///
  /// In en, this message translates to:
  /// **'Then tap Share › Daily You'**
  String get placeSearchInMapsHint;

  /// No description provided for @placeMatches.
  ///
  /// In en, this message translates to:
  /// **'Matches'**
  String get placeMatches;

  /// No description provided for @placeMatchSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get placeMatchSaved;

  /// No description provided for @placeMatchRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent · Used {date}'**
  String placeMatchRecent(String date);

  /// No description provided for @placeNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get placeNoMatches;

  /// No description provided for @placeRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent places'**
  String get placeRecent;

  /// No description provided for @placeRecentPinHint.
  ///
  /// In en, this message translates to:
  /// **'Pin to save'**
  String get placeRecentPinHint;

  /// No description provided for @placeRecentUsed.
  ///
  /// In en, this message translates to:
  /// **'Used {date} · {count, plural, =1{1 entry} other{{count} entries}}'**
  String placeRecentUsed(String date, int count);

  /// No description provided for @placePinToSaved.
  ///
  /// In en, this message translates to:
  /// **'Add to saved places'**
  String get placePinToSaved;

  /// No description provided for @placePinned.
  ///
  /// In en, this message translates to:
  /// **'{name} added to saved places'**
  String placePinned(String name);

  /// No description provided for @placeAddDescription.
  ///
  /// In en, this message translates to:
  /// **'Tap to add a description'**
  String get placeAddDescription;

  /// No description provided for @placeEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit place'**
  String get placeEdit;

  /// No description provided for @placeDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get placeDelete;

  /// No description provided for @placeDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?'**
  String placeDeleteTitle(String name);

  /// No description provided for @placeDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'It\'s removed from Saved places. Entries that already use {name} keep it.'**
  String placeDeleteBody(String name);

  /// No description provided for @placeInEntry.
  ///
  /// In en, this message translates to:
  /// **'Place in this entry'**
  String get placeInEntry;

  /// No description provided for @placeInEntryHint.
  ///
  /// In en, this message translates to:
  /// **'Changes stay in this entry.'**
  String get placeInEntryHint;

  /// No description provided for @placeRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get placeRemove;

  /// No description provided for @placeInTemplate.
  ///
  /// In en, this message translates to:
  /// **'Place for this template'**
  String get placeInTemplate;

  /// No description provided for @placeInTemplateHint.
  ///
  /// In en, this message translates to:
  /// **'New entries from this template get this place, unless they already have one.'**
  String get placeInTemplateHint;

  /// No description provided for @locationRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove location'**
  String get locationRemove;

  /// No description provided for @locationOpenInMaps.
  ///
  /// In en, this message translates to:
  /// **'{place}, open in Maps'**
  String locationOpenInMaps(String place);

  /// No description provided for @locationNameTitle.
  ///
  /// In en, this message translates to:
  /// **'Name this place'**
  String get locationNameTitle;

  /// No description provided for @locationNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Jollibee Taipei'**
  String get locationNameHint;

  /// No description provided for @swipeAgainToExit.
  ///
  /// In en, this message translates to:
  /// **'Swipe again to exit'**
  String get swipeAgainToExit;

  /// No description provided for @galleryShowList.
  ///
  /// In en, this message translates to:
  /// **'Show as list'**
  String get galleryShowList;

  /// No description provided for @galleryShowGrid.
  ///
  /// In en, this message translates to:
  /// **'Show as grid'**
  String get galleryShowGrid;

  /// No description provided for @unlockWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get unlockWelcome;

  /// No description provided for @forgotPasswordButton.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPasswordButton;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordUseFingerprint.
  ///
  /// In en, this message translates to:
  /// **'Use fingerprint'**
  String get forgotPasswordUseFingerprint;

  /// No description provided for @forgotPasswordUseCode.
  ///
  /// In en, this message translates to:
  /// **'Use recovery code'**
  String get forgotPasswordUseCode;

  /// No description provided for @forgotPasswordNoWay.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint unlock is off and there\'s no recovery code, so the password can\'t be reset here.'**
  String get forgotPasswordNoWay;

  /// No description provided for @forgotPasswordNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Set a new password'**
  String get forgotPasswordNewPassword;

  /// No description provided for @recoveryCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Recovery code'**
  String get recoveryCodeLabel;

  /// No description provided for @recoveryCodeWrong.
  ///
  /// In en, this message translates to:
  /// **'That code doesn\'t match'**
  String get recoveryCodeWrong;

  /// No description provided for @recoveryCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your recovery code'**
  String get recoveryCodeTitle;

  /// No description provided for @recoveryCodeExplain.
  ///
  /// In en, this message translates to:
  /// **'If you forget your password, this code lets you set a new one. It works once, and won\'t be shown again. Keep it somewhere safe away from this phone, like a password manager or on paper.'**
  String get recoveryCodeExplain;

  /// No description provided for @recoveryCodeCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get recoveryCodeCopy;

  /// No description provided for @recoveryCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get recoveryCodeCopied;

  /// No description provided for @recoveryCodeSaved.
  ///
  /// In en, this message translates to:
  /// **'I\'ve saved it'**
  String get recoveryCodeSaved;

  /// No description provided for @recoveryCodeSetting.
  ///
  /// In en, this message translates to:
  /// **'Recovery code'**
  String get recoveryCodeSetting;

  /// No description provided for @recoveryCodeSettingHasCode.
  ///
  /// In en, this message translates to:
  /// **'You have a code. Making a new one cancels the old one.'**
  String get recoveryCodeSettingHasCode;

  /// No description provided for @recoveryCodeSettingNoCode.
  ///
  /// In en, this message translates to:
  /// **'Make a one-time code to reset a forgotten password'**
  String get recoveryCodeSettingNoCode;

  /// No description provided for @settingsJustifyText.
  ///
  /// In en, this message translates to:
  /// **'Justify text'**
  String get settingsJustifyText;

  /// No description provided for @settingsJustifyTextHint.
  ///
  /// In en, this message translates to:
  /// **'When reading, lines fill the width like a book, with long words split by a hyphen. Off keeps text left-aligned.'**
  String get settingsJustifyTextHint;

  /// No description provided for @tagFilterTrackers.
  ///
  /// In en, this message translates to:
  /// **'Trackers'**
  String get tagFilterTrackers;

  /// No description provided for @settingsSelectionActions.
  ///
  /// In en, this message translates to:
  /// **'Selection actions'**
  String get settingsSelectionActions;

  /// No description provided for @settingsSelectionActionsHint.
  ///
  /// In en, this message translates to:
  /// **'Buttons on the bar when you long-press to select entries in the Gallery or Timeline'**
  String get settingsSelectionActionsHint;

  /// No description provided for @quickFiltersTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick filters'**
  String get quickFiltersTitle;

  /// No description provided for @quickFilterFavourite.
  ///
  /// In en, this message translates to:
  /// **'Favourite'**
  String get quickFilterFavourite;

  /// No description provided for @quickFilterLastEdited.
  ///
  /// In en, this message translates to:
  /// **'Last Edited'**
  String get quickFilterLastEdited;

  /// No description provided for @quickFilterPlaces.
  ///
  /// In en, this message translates to:
  /// **'Places'**
  String get quickFilterPlaces;

  /// No description provided for @placeFilterSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search places'**
  String get placeFilterSearchHint;

  /// No description provided for @placeFilterEmpty.
  ///
  /// In en, this message translates to:
  /// **'No entries have a place yet.'**
  String get placeFilterEmpty;

  /// No description provided for @placeFilterClear.
  ///
  /// In en, this message translates to:
  /// **'Clear place'**
  String get placeFilterClear;

  /// No description provided for @placeFilterAny.
  ///
  /// In en, this message translates to:
  /// **'Any place'**
  String get placeFilterAny;

  /// No description provided for @galleryNoEntriesAtPlace.
  ///
  /// In en, this message translates to:
  /// **'No entries at {place}'**
  String galleryNoEntriesAtPlace(String place);

  /// No description provided for @galleryNoEntriesWithPlace.
  ///
  /// In en, this message translates to:
  /// **'No entries with a place'**
  String get galleryNoEntriesWithPlace;

  /// No description provided for @quickFilterPin.
  ///
  /// In en, this message translates to:
  /// **'Pin to Quick filters'**
  String get quickFilterPin;

  /// No description provided for @quickFilterUnpin.
  ///
  /// In en, this message translates to:
  /// **'Unpin from Quick filters'**
  String get quickFilterUnpin;

  /// No description provided for @quickFilterPinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned to Quick filters · {used} of {max} used'**
  String quickFilterPinned(int used, int max);

  /// No description provided for @quickFilterPinsFull.
  ///
  /// In en, this message translates to:
  /// **'Quick filters hold {max} pins. Unpin one to add another.'**
  String quickFilterPinsFull(int max);

  /// No description provided for @quickFilterPinnedSome.
  ///
  /// In en, this message translates to:
  /// **'Pinned {added}, {skipped} didn\'t fit · {max} of {max} used'**
  String quickFilterPinnedSome(int added, int skipped, int max);

  /// No description provided for @quickFilterUnpinned.
  ///
  /// In en, this message translates to:
  /// **'Unpinned from Quick filters'**
  String get quickFilterUnpinned;

  /// No description provided for @pinnedTagsTitle.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get pinnedTagsTitle;

  /// No description provided for @tagsAddNew.
  ///
  /// In en, this message translates to:
  /// **'Add a category or tag'**
  String get tagsAddNew;

  /// No description provided for @tagsPinnedGallery.
  ///
  /// In en, this message translates to:
  /// **'Pinned · Gallery'**
  String get tagsPinnedGallery;

  /// No description provided for @tagsPinnedAddTags.
  ///
  /// In en, this message translates to:
  /// **'Pinned · Add Tags'**
  String get tagsPinnedAddTags;

  /// No description provided for @tagPinsFree.
  ///
  /// In en, this message translates to:
  /// **'{count} free'**
  String tagPinsFree(int count);

  /// No description provided for @tagPinsEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Long-press tags and tap Pin to add them here.'**
  String get tagPinsEmptyHint;

  /// No description provided for @tagsPinTo.
  ///
  /// In en, this message translates to:
  /// **'Pin to'**
  String get tagsPinTo;

  /// No description provided for @tagsPinListGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery filter'**
  String get tagsPinListGallery;

  /// No description provided for @tagsPinListAddTags.
  ///
  /// In en, this message translates to:
  /// **'Add Tags'**
  String get tagsPinListAddTags;

  /// No description provided for @tagsPinFreeOf.
  ///
  /// In en, this message translates to:
  /// **'{free} of {max} free'**
  String tagsPinFreeOf(int free, int max);

  /// No description provided for @tagsUnpinFrom.
  ///
  /// In en, this message translates to:
  /// **'Unpin from {list}'**
  String tagsUnpinFrom(String list);

  /// No description provided for @tagsPinnedTo.
  ///
  /// In en, this message translates to:
  /// **'Pinned to {list} · {used} of {max} used'**
  String tagsPinnedTo(String list, int used, int max);

  /// No description provided for @tagsPinsFull.
  ///
  /// In en, this message translates to:
  /// **'{list} holds {max} pins. Unpin one to add another.'**
  String tagsPinsFull(String list, int max);

  /// No description provided for @tagsPinnedSome.
  ///
  /// In en, this message translates to:
  /// **'Pinned {added} to {list}, {skipped} didn\'t fit'**
  String tagsPinnedSome(int added, String list, int skipped);

  /// No description provided for @tagsUnpinnedFrom.
  ///
  /// In en, this message translates to:
  /// **'Unpinned from {list}'**
  String tagsUnpinnedFrom(String list);

  /// No description provided for @tagsChangeColour.
  ///
  /// In en, this message translates to:
  /// **'Change colour'**
  String get tagsChangeColour;

  /// No description provided for @tagsColourChanged.
  ///
  /// In en, this message translates to:
  /// **'Changed the colour of {count, plural, =1{1 tag} other{{count} tags}}'**
  String tagsColourChanged(int count);

  /// No description provided for @tagsDeleteSelectedMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete {count, plural, =1{1 tag} other{{count} tags}}?{logs, plural, =0{} =1{ They\'re used in 1 log.} other{ They\'re used in {logs} logs.}} This can\'t be undone.'**
  String tagsDeleteSelectedMessage(int count, int logs);

  /// No description provided for @tagsDeleteBackupFirst.
  ///
  /// In en, this message translates to:
  /// **'Back up first'**
  String get tagsDeleteBackupFirst;

  /// No description provided for @tagsDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted {count, plural, =1{1 tag} other{{count} tags}}'**
  String tagsDeleted(int count);

  /// No description provided for @tagsSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get tagsSelectAll;

  /// No description provided for @tagsClearSelection.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get tagsClearSelection;

  /// No description provided for @tagsExpandAll.
  ///
  /// In en, this message translates to:
  /// **'Expand all'**
  String get tagsExpandAll;

  /// No description provided for @tagsCollapseAll.
  ///
  /// In en, this message translates to:
  /// **'Collapse all'**
  String get tagsCollapseAll;

  /// No description provided for @addTagsSortTitle.
  ///
  /// In en, this message translates to:
  /// **'Sort tags'**
  String get addTagsSortTitle;

  /// No description provided for @addTagsSortRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get addTagsSortRecent;

  /// No description provided for @addTagsSortUsage.
  ///
  /// In en, this message translates to:
  /// **'Sort by Usage'**
  String get addTagsSortUsage;

  /// No description provided for @addTagsSortManual.
  ///
  /// In en, this message translates to:
  /// **'My Order'**
  String get addTagsSortManual;

  /// No description provided for @addTagsTrackersOnly.
  ///
  /// In en, this message translates to:
  /// **'Trackers only'**
  String get addTagsTrackersOnly;

  /// No description provided for @addTagsAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get addTagsAdded;

  /// No description provided for @addTagsAddedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} added'**
  String addTagsAddedCount(int count);

  /// No description provided for @settingsHomeAndCalendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Home and calendar'**
  String get settingsHomeAndCalendarTitle;

  /// No description provided for @settingsWritingTitle.
  ///
  /// In en, this message translates to:
  /// **'Writing'**
  String get settingsWritingTitle;

  /// No description provided for @settingsReadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Reading and browsing'**
  String get settingsReadingTitle;

  /// No description provided for @settingsGroupLookAndFeel.
  ///
  /// In en, this message translates to:
  /// **'Look and feel'**
  String get settingsGroupLookAndFeel;

  /// No description provided for @settingsGroupJournal.
  ///
  /// In en, this message translates to:
  /// **'Journal'**
  String get settingsGroupJournal;

  /// No description provided for @settingsGroupReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders and memories'**
  String get settingsGroupReminders;

  /// No description provided for @settingsGroupYourData.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get settingsGroupYourData;

  /// No description provided for @settingsStorageTotal.
  ///
  /// In en, this message translates to:
  /// **'total'**
  String get settingsStorageTotal;

  /// No description provided for @statsPickYear.
  ///
  /// In en, this message translates to:
  /// **'Pick a year'**
  String get statsPickYear;

  /// No description provided for @statsAllYears.
  ///
  /// In en, this message translates to:
  /// **'All years'**
  String get statsAllYears;

  /// No description provided for @tagCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} tag} other{{count} tags}}'**
  String tagCount(int count);

  /// No description provided for @placeCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} place} other{{count} places}}'**
  String placeCount(int count);

  /// No description provided for @photoCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} media}}'**
  String photoCount(int count);

  /// No description provided for @statsTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a count to explore'**
  String get statsTapHint;

  /// No description provided for @statsEntriesLabel.
  ///
  /// In en, this message translates to:
  /// **'entries'**
  String get statsEntriesLabel;

  /// No description provided for @statsMostUsedWords.
  ///
  /// In en, this message translates to:
  /// **'Most used words'**
  String get statsMostUsedWords;

  /// No description provided for @statsWordsList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get statsWordsList;

  /// No description provided for @statsWordsCloud.
  ///
  /// In en, this message translates to:
  /// **'Cloud'**
  String get statsWordsCloud;

  /// No description provided for @statsTopTags.
  ///
  /// In en, this message translates to:
  /// **'Top tags'**
  String get statsTopTags;

  /// No description provided for @statsAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get statsAllCategories;

  /// No description provided for @statsUncategorised.
  ///
  /// In en, this message translates to:
  /// **'Uncategorised'**
  String get statsUncategorised;

  /// No description provided for @statsLeastUsed.
  ///
  /// In en, this message translates to:
  /// **'Least used first'**
  String get statsLeastUsed;

  /// No description provided for @statsMostUsed.
  ///
  /// In en, this message translates to:
  /// **'Most used first'**
  String get statsMostUsed;

  /// No description provided for @statsTopPlaces.
  ///
  /// In en, this message translates to:
  /// **'Top places'**
  String get statsTopPlaces;

  /// No description provided for @statsPhotosTitle.
  ///
  /// In en, this message translates to:
  /// **'Media'**
  String get statsPhotosTitle;

  /// No description provided for @statsPhotosLabel.
  ///
  /// In en, this message translates to:
  /// **'photos'**
  String get statsPhotosLabel;

  /// No description provided for @statsVideosLabel.
  ///
  /// In en, this message translates to:
  /// **'videos'**
  String get statsVideosLabel;

  /// No description provided for @statsAudioLabel.
  ///
  /// In en, this message translates to:
  /// **'audio'**
  String get statsAudioLabel;

  /// No description provided for @statsBusiestDay.
  ///
  /// In en, this message translates to:
  /// **'Busiest day'**
  String get statsBusiestDay;

  /// No description provided for @statsYourDays.
  ///
  /// In en, this message translates to:
  /// **'Your days'**
  String get statsYourDays;

  /// No description provided for @statsWritten.
  ///
  /// In en, this message translates to:
  /// **'Written'**
  String get statsWritten;

  /// No description provided for @statsBestMonth.
  ///
  /// In en, this message translates to:
  /// **'Best month'**
  String get statsBestMonth;

  /// No description provided for @statsDaysWritten.
  ///
  /// In en, this message translates to:
  /// **'Days written'**
  String get statsDaysWritten;

  /// No description provided for @statsMissingDays.
  ///
  /// In en, this message translates to:
  /// **'Missing days'**
  String get statsMissingDays;

  /// No description provided for @statsNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get statsNewest;

  /// No description provided for @statsLongest.
  ///
  /// In en, this message translates to:
  /// **'Longest'**
  String get statsLongest;

  /// No description provided for @statsNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get statsNow;

  /// No description provided for @statsSinceLastEntry.
  ///
  /// In en, this message translates to:
  /// **'Since your last entry'**
  String get statsSinceLastEntry;

  /// No description provided for @statsNoEntries.
  ///
  /// In en, this message translates to:
  /// **'no entries'**
  String get statsNoEntries;

  /// No description provided for @statsNone.
  ///
  /// In en, this message translates to:
  /// **'none'**
  String get statsNone;

  /// No description provided for @statsNoMood.
  ///
  /// In en, this message translates to:
  /// **'no mood'**
  String get statsNoMood;

  /// No description provided for @statsNoEntry.
  ///
  /// In en, this message translates to:
  /// **'no entry'**
  String get statsNoEntry;

  /// No description provided for @statsOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get statsOpen;

  /// No description provided for @statsDaysOf.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} days'**
  String statsDaysOf(int count, int total);

  /// No description provided for @statsOfDaysIn.
  ///
  /// In en, this message translates to:
  /// **'of {total} in {year}'**
  String statsOfDaysIn(int total, String year);

  /// No description provided for @statsDaysUnit.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{day} other{days}}'**
  String statsDaysUnit(int count);

  /// No description provided for @statsSince.
  ///
  /// In en, this message translates to:
  /// **'since {date}'**
  String statsSince(String date);

  /// No description provided for @quickFilterPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get quickFilterPhotos;

  /// No description provided for @quickFilterAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get quickFilterAudio;

  /// No description provided for @quickFilterVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get quickFilterVideo;

  /// No description provided for @quickFilterAnyMedia.
  ///
  /// In en, this message translates to:
  /// **'Any media'**
  String get quickFilterAnyMedia;

  /// No description provided for @quickFilterNoMedia.
  ///
  /// In en, this message translates to:
  /// **'No media'**
  String get quickFilterNoMedia;

  /// No description provided for @jumpRange.
  ///
  /// In en, this message translates to:
  /// **'Range'**
  String get jumpRange;

  /// No description provided for @jumpRangeHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a first month, then a last one'**
  String get jumpRangeHint;

  /// No description provided for @jumpShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get jumpShowAll;

  /// No description provided for @jumpDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get jumpDone;

  /// No description provided for @galleryMonthFilterClear.
  ///
  /// In en, this message translates to:
  /// **'Show all months'**
  String get galleryMonthFilterClear;

  /// No description provided for @galleryNoEntriesInMonths.
  ///
  /// In en, this message translates to:
  /// **'No entries in {months}'**
  String galleryNoEntriesInMonths(String months);

  /// No description provided for @galleryFilterDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get galleryFilterDate;

  /// No description provided for @galleryFilterMood.
  ///
  /// In en, this message translates to:
  /// **'Mood'**
  String get galleryFilterMood;

  /// No description provided for @galleryFilterMedia.
  ///
  /// In en, this message translates to:
  /// **'Media'**
  String get galleryFilterMedia;

  /// No description provided for @galleryFilterTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get galleryFilterTags;

  /// No description provided for @galleryFilterKeywords.
  ///
  /// In en, this message translates to:
  /// **'Keywords'**
  String get galleryFilterKeywords;

  /// No description provided for @galleryFilterCount.
  ///
  /// In en, this message translates to:
  /// **'{name} · {count}'**
  String galleryFilterCount(String name, int count);

  /// No description provided for @galleryShowLogs.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Show 1 Log} other{Show {count} Logs}}'**
  String galleryShowLogs(int count);

  /// No description provided for @galleryNoLogsMatch.
  ///
  /// In en, this message translates to:
  /// **'No Logs Match'**
  String get galleryNoLogsMatch;

  /// No description provided for @galleryNoLogsMatchHint.
  ///
  /// In en, this message translates to:
  /// **'Try fewer filters'**
  String get galleryNoLogsMatchHint;

  /// No description provided for @galleryFilterNoMood.
  ///
  /// In en, this message translates to:
  /// **'No mood'**
  String get galleryFilterNoMood;

  /// No description provided for @galleryFiltersFold.
  ///
  /// In en, this message translates to:
  /// **'Show icons only'**
  String get galleryFiltersFold;

  /// No description provided for @galleryFiltersUnfold.
  ///
  /// In en, this message translates to:
  /// **'Show filter names'**
  String get galleryFiltersUnfold;

  /// No description provided for @galleryNoTrackers.
  ///
  /// In en, this message translates to:
  /// **'No trackers yet'**
  String get galleryNoTrackers;

  /// No description provided for @keywordsHint.
  ///
  /// In en, this message translates to:
  /// **'Type a word, then Enter'**
  String get keywordsHint;

  /// No description provided for @keywordsAll.
  ///
  /// In en, this message translates to:
  /// **'All keywords'**
  String get keywordsAll;

  /// No description provided for @keywordsAny.
  ///
  /// In en, this message translates to:
  /// **'Any keyword'**
  String get keywordsAny;

  /// No description provided for @keywordsMatchCase.
  ///
  /// In en, this message translates to:
  /// **'Match case'**
  String get keywordsMatchCase;

  /// No description provided for @keywordsNoText.
  ///
  /// In en, this message translates to:
  /// **'No Text'**
  String get keywordsNoText;

  /// No description provided for @filterByMonth.
  ///
  /// In en, this message translates to:
  /// **'Filter by month'**
  String get filterByMonth;

  /// No description provided for @filterByYear.
  ///
  /// In en, this message translates to:
  /// **'Filter by year'**
  String get filterByYear;

  /// No description provided for @filterByRange.
  ///
  /// In en, this message translates to:
  /// **'Filter by range'**
  String get filterByRange;

  /// No description provided for @filterByDate.
  ///
  /// In en, this message translates to:
  /// **'Filter by date'**
  String get filterByDate;

  /// No description provided for @pickDaysTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick days'**
  String get pickDaysTitle;

  /// No description provided for @pickDaysHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a first day, then a last one'**
  String get pickDaysHint;

  /// No description provided for @filterYearLongPressTip.
  ///
  /// In en, this message translates to:
  /// **'Tip: long-press a year to filter all of it'**
  String get filterYearLongPressTip;

  /// No description provided for @filterMonthLongPressTip.
  ///
  /// In en, this message translates to:
  /// **'Tip: long-press a month to pick days'**
  String get filterMonthLongPressTip;

  /// No description provided for @filterShowing.
  ///
  /// In en, this message translates to:
  /// **'Showing {range}'**
  String filterShowing(String range);

  /// No description provided for @filterFromDay.
  ///
  /// In en, this message translates to:
  /// **'From {date} · tap the last day'**
  String filterFromDay(String date);

  /// No description provided for @filterFromMonth.
  ///
  /// In en, this message translates to:
  /// **'From {month} · tap the last month'**
  String filterFromMonth(String month);

  /// No description provided for @filterFromYear.
  ///
  /// In en, this message translates to:
  /// **'From {year} · long-press the last year'**
  String filterFromYear(String year);

  /// No description provided for @favouriteNotYet.
  ///
  /// In en, this message translates to:
  /// **'Star an entry first'**
  String get favouriteNotYet;

  /// No description provided for @formatCsv.
  ///
  /// In en, this message translates to:
  /// **'CSV'**
  String get formatCsv;

  /// No description provided for @formatJson.
  ///
  /// In en, this message translates to:
  /// **'JSON'**
  String get formatJson;

  /// No description provided for @formatDayOne.
  ///
  /// In en, this message translates to:
  /// **'Day One'**
  String get formatDayOne;

  /// No description provided for @importSkippedFutureTitle.
  ///
  /// In en, this message translates to:
  /// **'Some entries left out'**
  String get importSkippedFutureTitle;

  /// No description provided for @importSkippedFuture.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 entry is dated after today, so it wasn\'t imported. A date in the future usually means a wrong date or time zone in the file.} other{{count} entries are dated after today, so they weren\'t imported. A date in the future usually means a wrong date or time zone in the file.}}'**
  String importSkippedFuture(int count);

  /// No description provided for @statsInfluencesTitle.
  ///
  /// In en, this message translates to:
  /// **'Influences Mood'**
  String get statsInfluencesTitle;

  /// No description provided for @statsInfluencesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Tags show here once they\'ve been on enough days with a mood to tell.'**
  String get statsInfluencesEmpty;

  /// No description provided for @statsInfluenceLifts.
  ///
  /// In en, this message translates to:
  /// **'lifts mood'**
  String get statsInfluenceLifts;

  /// No description provided for @statsInfluenceLowers.
  ///
  /// In en, this message translates to:
  /// **'lowers mood'**
  String get statsInfluenceLowers;

  /// No description provided for @statsInfluenceWithout.
  ///
  /// In en, this message translates to:
  /// **'without'**
  String get statsInfluenceWithout;

  /// No description provided for @statsInfluenceWith.
  ///
  /// In en, this message translates to:
  /// **'with'**
  String get statsInfluenceWith;

  /// No description provided for @statsMoodOnTagDays.
  ///
  /// In en, this message translates to:
  /// **'Mood with {tag}'**
  String statsMoodOnTagDays(String tag);

  /// No description provided for @statsMostUsedTags.
  ///
  /// In en, this message translates to:
  /// **'Most used'**
  String get statsMostUsedTags;

  /// No description provided for @statsMyTags.
  ///
  /// In en, this message translates to:
  /// **'My tags'**
  String get statsMyTags;

  /// No description provided for @statsCustomizeMyTags.
  ///
  /// In en, this message translates to:
  /// **'Customize My tags'**
  String get statsCustomizeMyTags;

  /// No description provided for @statsAddTileTag.
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get statsAddTileTag;

  /// No description provided for @statsShareOfDays.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of days'**
  String statsShareOfDays(int percent);

  /// No description provided for @statsMyTagsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No tags yet. Tap + Tag to add some.'**
  String get statsMyTagsEmpty;

  /// No description provided for @statsWritingTitle.
  ///
  /// In en, this message translates to:
  /// **'Writing'**
  String get statsWritingTitle;

  /// No description provided for @statsDayStreak.
  ///
  /// In en, this message translates to:
  /// **'Day Streak'**
  String get statsDayStreak;

  /// No description provided for @statsLongestStreakPill.
  ///
  /// In en, this message translates to:
  /// **'Longest Streak {count}'**
  String statsLongestStreakPill(int count);

  /// No description provided for @statsGreatDaysPill.
  ///
  /// In en, this message translates to:
  /// **'Great Days {count}'**
  String statsGreatDaysPill(int count);

  /// No description provided for @statsDaysOfDays.
  ///
  /// In en, this message translates to:
  /// **'{written} of {total} Days'**
  String statsDaysOfDays(int written, int total);

  /// No description provided for @statsWordsTile.
  ///
  /// In en, this message translates to:
  /// **'Words'**
  String get statsWordsTile;

  /// No description provided for @statsLogsTile.
  ///
  /// In en, this message translates to:
  /// **'Logs'**
  String get statsLogsTile;

  /// No description provided for @statsWordsPerLogTile.
  ///
  /// In en, this message translates to:
  /// **'Words per Log'**
  String get statsWordsPerLogTile;

  /// No description provided for @statsDaysLoggedTile.
  ///
  /// In en, this message translates to:
  /// **'Days Logged'**
  String get statsDaysLoggedTile;

  /// No description provided for @statsLongestLogTile.
  ///
  /// In en, this message translates to:
  /// **'Longest Log'**
  String get statsLongestLogTile;

  /// No description provided for @statsLongestLogWords.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 word} other{{count} words}}'**
  String statsLongestLogWords(int count);

  /// No description provided for @statsMostActiveDayTile.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Most Active Day} other{Most Active Days}}'**
  String statsMostActiveDayTile(int count);

  /// No description provided for @statsMoodCleanupTitle.
  ///
  /// In en, this message translates to:
  /// **'Check imported moods'**
  String get statsMoodCleanupTitle;

  /// No description provided for @statsMoodCleanupIntro.
  ///
  /// In en, this message translates to:
  /// **'Some apps save \"no rating\" as the lowest mood. These imported logs have {mood} and haven\'t been edited since they came in. Check them, then set them to no mood if they weren\'t really rated.'**
  String statsMoodCleanupIntro(String mood);

  /// No description provided for @statsMoodCleanupCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 log} other{{count} logs}} · {from} – {to}'**
  String statsMoodCleanupCount(int count, String from, String to);

  /// No description provided for @statsMoodCleanupAction.
  ///
  /// In en, this message translates to:
  /// **'Set to no mood'**
  String get statsMoodCleanupAction;

  /// No description provided for @statsMoodCleanupNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing to fix: no imported logs look like \"no rating\" saved as the lowest mood.'**
  String get statsMoodCleanupNone;

  /// No description provided for @statsMoodCleanupDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 log set to no mood} other{{count} logs set to no mood}}'**
  String statsMoodCleanupDone(int count);

  /// No description provided for @statsUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get statsUndo;

  /// No description provided for @syncCopiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync copies'**
  String get syncCopiesTitle;

  /// No description provided for @syncCopiesToReview.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 to review} other{{count} to review}} · {from}'**
  String syncCopiesToReview(int count, String from);

  /// No description provided for @syncCopiesNone.
  ///
  /// In en, this message translates to:
  /// **'No copies to review'**
  String get syncCopiesNone;

  /// No description provided for @syncCopiesIntro.
  ///
  /// In en, this message translates to:
  /// **'When both devices change the journal before syncing, the other version is kept here as a copy. Nothing is deleted unless you say so.'**
  String get syncCopiesIntro;

  /// No description provided for @syncCopyFromPc.
  ///
  /// In en, this message translates to:
  /// **'from your PC'**
  String get syncCopyFromPc;

  /// No description provided for @syncCopyFromPhone.
  ///
  /// In en, this message translates to:
  /// **'from your phone'**
  String get syncCopyFromPhone;

  /// No description provided for @syncCopyFromOther.
  ///
  /// In en, this message translates to:
  /// **'from another device'**
  String get syncCopyFromOther;

  /// No description provided for @syncCopyTitlePc.
  ///
  /// In en, this message translates to:
  /// **'Copy from your PC'**
  String get syncCopyTitlePc;

  /// No description provided for @syncCopyTitlePhone.
  ///
  /// In en, this message translates to:
  /// **'Copy from your phone'**
  String get syncCopyTitlePhone;

  /// No description provided for @syncCopyTitleOther.
  ///
  /// In en, this message translates to:
  /// **'Copy from another device'**
  String get syncCopyTitleOther;

  /// No description provided for @syncCopyMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing here'**
  String get syncCopyMissing;

  /// No description provided for @syncCopyMissingHint.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 log is only in the copy} other{{count} logs are only in the copy}}'**
  String syncCopyMissingHint(int count);

  /// No description provided for @syncCopyBringBack.
  ///
  /// In en, this message translates to:
  /// **'Bring back'**
  String get syncCopyBringBack;

  /// No description provided for @syncCopyBringBackAll.
  ///
  /// In en, this message translates to:
  /// **'Bring back all'**
  String get syncCopyBringBackAll;

  /// No description provided for @syncCopyDifferent.
  ///
  /// In en, this message translates to:
  /// **'Different on your {device}'**
  String syncCopyDifferent(String device);

  /// No description provided for @syncCopyDeviceOther.
  ///
  /// In en, this message translates to:
  /// **'other device'**
  String get syncCopyDeviceOther;

  /// No description provided for @syncCopyDevicePc.
  ///
  /// In en, this message translates to:
  /// **'PC'**
  String get syncCopyDevicePc;

  /// No description provided for @syncCopyDevicePhone.
  ///
  /// In en, this message translates to:
  /// **'phone'**
  String get syncCopyDevicePhone;

  /// No description provided for @syncCopyYours.
  ///
  /// In en, this message translates to:
  /// **'Yours'**
  String get syncCopyYours;

  /// No description provided for @syncCopyTheirs.
  ///
  /// In en, this message translates to:
  /// **'{device}\'s'**
  String syncCopyTheirs(String device);

  /// No description provided for @syncCopyKeepMine.
  ///
  /// In en, this message translates to:
  /// **'Keep mine'**
  String get syncCopyKeepMine;

  /// No description provided for @syncCopyUseTheirs.
  ///
  /// In en, this message translates to:
  /// **'Use {device}\'s'**
  String syncCopyUseTheirs(String device);

  /// No description provided for @syncCopyKeepBoth.
  ///
  /// In en, this message translates to:
  /// **'Keep both'**
  String get syncCopyKeepBoth;

  /// No description provided for @syncCopyApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get syncCopyApply;

  /// No description provided for @syncCopyNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing missing or different: this copy matches your journal.'**
  String get syncCopyNothing;

  /// No description provided for @syncCopyBroughtBack.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Brought back 1 change} other{Brought back {count} changes}}'**
  String syncCopyBroughtBack(int count);

  /// No description provided for @syncCopyDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this copy?'**
  String get syncCopyDeleteTitle;

  /// No description provided for @syncCopyDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Everything you chose is in your journal now. The copy isn\'t needed unless you want to look again.'**
  String get syncCopyDeleteBody;

  /// No description provided for @syncCopyKeepIt.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get syncCopyKeepIt;

  /// No description provided for @syncCopyDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get syncCopyDelete;

  /// No description provided for @syncCopyUnreadable.
  ///
  /// In en, this message translates to:
  /// **'This copy couldn\'t be opened.'**
  String get syncCopyUnreadable;

  /// No description provided for @windowsUnlockHint.
  ///
  /// In en, this message translates to:
  /// **'Enter to unlock'**
  String get windowsUnlockHint;

  /// No description provided for @statsInfluencesOf.
  ///
  /// In en, this message translates to:
  /// **'Influences {subject}'**
  String statsInfluencesOf(String subject);

  /// No description provided for @statsOfDaysLabel.
  ///
  /// In en, this message translates to:
  /// **'of Days'**
  String get statsOfDaysLabel;

  /// No description provided for @statsAverageTitle.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get statsAverageTitle;

  /// No description provided for @statsHighestTitle.
  ///
  /// In en, this message translates to:
  /// **'Highest'**
  String get statsHighestTitle;

  /// No description provided for @statsLowestTitle.
  ///
  /// In en, this message translates to:
  /// **'Lowest'**
  String get statsLowestTitle;

  /// No description provided for @statsDaysLoggedTitle.
  ///
  /// In en, this message translates to:
  /// **'Days Logged'**
  String get statsDaysLoggedTitle;

  /// No description provided for @statsLongestStreakTitle.
  ///
  /// In en, this message translates to:
  /// **'Longest Streak'**
  String get statsLongestStreakTitle;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
        'ar',
        'be',
        'bg',
        'ca',
        'cs',
        'da',
        'de',
        'en',
        'es',
        'fa',
        'fi',
        'fr',
        'he',
        'hi',
        'id',
        'it',
        'ja',
        'ko',
        'lt',
        'ms',
        'nb',
        'nl',
        'oc',
        'pl',
        'pt',
        'ro',
        'ru',
        'sv',
        'ta',
        'tr',
        'uk',
        'vi',
        'zh'
      ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hant':
            return AppLocalizationsZhHant();
        }
        break;
      }
  }

  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'pt':
      {
        switch (locale.countryCode) {
          case 'BR':
            return AppLocalizationsPtBr();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'be':
      return AppLocalizationsBe();
    case 'bg':
      return AppLocalizationsBg();
    case 'ca':
      return AppLocalizationsCa();
    case 'cs':
      return AppLocalizationsCs();
    case 'da':
      return AppLocalizationsDa();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fa':
      return AppLocalizationsFa();
    case 'fi':
      return AppLocalizationsFi();
    case 'fr':
      return AppLocalizationsFr();
    case 'he':
      return AppLocalizationsHe();
    case 'hi':
      return AppLocalizationsHi();
    case 'id':
      return AppLocalizationsId();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'lt':
      return AppLocalizationsLt();
    case 'ms':
      return AppLocalizationsMs();
    case 'nb':
      return AppLocalizationsNb();
    case 'nl':
      return AppLocalizationsNl();
    case 'oc':
      return AppLocalizationsOc();
    case 'pl':
      return AppLocalizationsPl();
    case 'pt':
      return AppLocalizationsPt();
    case 'ro':
      return AppLocalizationsRo();
    case 'ru':
      return AppLocalizationsRu();
    case 'sv':
      return AppLocalizationsSv();
    case 'ta':
      return AppLocalizationsTa();
    case 'tr':
      return AppLocalizationsTr();
    case 'uk':
      return AppLocalizationsUk();
    case 'vi':
      return AppLocalizationsVi();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
