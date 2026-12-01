import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('en')
  ];

  /// The application name, shown on the splash screen and app switcher.
  ///
  /// In en, this message translates to:
  /// **'نور الرحمن - noor'**
  String get appName;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get navHome;

  /// No description provided for @navToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get navToday;

  /// No description provided for @navQuran.
  ///
  /// In en, this message translates to:
  /// **'Qur\'an'**
  String get navQuran;

  /// No description provided for @navWorship.
  ///
  /// In en, this message translates to:
  /// **'Worship'**
  String get navWorship;

  /// No description provided for @navLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get navLibrary;

  /// No description provided for @navPrayer.
  ///
  /// In en, this message translates to:
  /// **'Prayer'**
  String get navPrayer;

  /// No description provided for @navAdhkar.
  ///
  /// In en, this message translates to:
  /// **'Adhkar'**
  String get navAdhkar;

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// No description provided for @navQibla.
  ///
  /// In en, this message translates to:
  /// **'Qibla'**
  String get navQibla;

  /// No description provided for @navHadith.
  ///
  /// In en, this message translates to:
  /// **'Hadith'**
  String get navHadith;

  /// No description provided for @navTasbeeh.
  ///
  /// In en, this message translates to:
  /// **'Tasbeeh'**
  String get navTasbeeh;

  /// No description provided for @navCalendar.
  ///
  /// In en, this message translates to:
  /// **'Islamic Calendar'**
  String get navCalendar;

  /// No description provided for @navGoodDeeds.
  ///
  /// In en, this message translates to:
  /// **'Good Deeds'**
  String get navGoodDeeds;

  /// No description provided for @navSharing.
  ///
  /// In en, this message translates to:
  /// **'Sharing'**
  String get navSharing;

  /// No description provided for @navPrayerAndQibla.
  ///
  /// In en, this message translates to:
  /// **'Prayer & Qibla'**
  String get navPrayerAndQibla;

  /// No description provided for @navRemembrance.
  ///
  /// In en, this message translates to:
  /// **'Remembrance'**
  String get navRemembrance;

  /// No description provided for @moreTitle.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moreTitle;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Peace be upon you'**
  String get homeGreeting;

  /// No description provided for @continueReading.
  ///
  /// In en, this message translates to:
  /// **'Continue Reading'**
  String get continueReading;

  /// No description provided for @lastRead.
  ///
  /// In en, this message translates to:
  /// **'Last Read'**
  String get lastRead;

  /// No description provided for @dailySunnah.
  ///
  /// In en, this message translates to:
  /// **'Daily Sunnah'**
  String get dailySunnah;

  /// No description provided for @reflectDone.
  ///
  /// In en, this message translates to:
  /// **'Reflect / Done Today'**
  String get reflectDone;

  /// No description provided for @quranSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search Surahs or Ayahs...'**
  String get quranSearchHint;

  /// No description provided for @bookmarksTitle.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get bookmarksTitle;

  /// No description provided for @noBookmarksMessage.
  ///
  /// In en, this message translates to:
  /// **'No verses bookmarked yet.'**
  String get noBookmarksMessage;

  /// No description provided for @surahLabel.
  ///
  /// In en, this message translates to:
  /// **'Surah'**
  String get surahLabel;

  /// No description provided for @juzLabel.
  ///
  /// In en, this message translates to:
  /// **'Juz'**
  String get juzLabel;

  /// No description provided for @pageLabel.
  ///
  /// In en, this message translates to:
  /// **'Page'**
  String get pageLabel;

  /// No description provided for @ayahLabel.
  ///
  /// In en, this message translates to:
  /// **'Ayah'**
  String get ayahLabel;

  /// No description provided for @contentAndLicensing.
  ///
  /// In en, this message translates to:
  /// **'Content & Licensing'**
  String get contentAndLicensing;

  /// No description provided for @tanzilAttributionNotice.
  ///
  /// In en, this message translates to:
  /// **'Quran text provided by the Tanzil Project (tanzil.net) under Creative Commons Attribution 3.0 (CC BY 3.0).'**
  String get tanzilAttributionNotice;

  /// No description provided for @amiriFontAttributionNotice.
  ///
  /// In en, this message translates to:
  /// **'Arabic Quran typography powered by Amiri Quran under SIL Open Font License 1.1.'**
  String get amiriFontAttributionNotice;

  /// No description provided for @gpsDeniedMessage.
  ///
  /// In en, this message translates to:
  /// **'Location access is disabled. NOOR calculates prayer times on your device without tracking.'**
  String get gpsDeniedMessage;

  /// No description provided for @selectLocationManually.
  ///
  /// In en, this message translates to:
  /// **'Select Location Manually'**
  String get selectLocationManually;

  /// No description provided for @compassUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Magnetic compass sensor unavailable on this device.'**
  String get compassUnavailable;

  /// No description provided for @onboardingChooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get onboardingChooseLanguage;

  /// No description provided for @onboardingContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingContinue;

  /// Shown on a placeholder screen for a feature not yet implemented. Never replaced with fabricated content.
  ///
  /// In en, this message translates to:
  /// **'This section is still being built'**
  String get featureNotYetAvailable;

  /// No description provided for @featureNotYetAvailableBody.
  ///
  /// In en, this message translates to:
  /// **'We\'re working on this carefully so the content is accurate before it ships. Please check back in a future update.'**
  String get featureNotYetAvailableBody;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About NOOR'**
  String get settingsAbout;

  /// No description provided for @prayerNextPrayerLabel.
  ///
  /// In en, this message translates to:
  /// **'Next prayer'**
  String get prayerNextPrayerLabel;

  /// No description provided for @prayerCalculationMethod.
  ///
  /// In en, this message translates to:
  /// **'Calculation method'**
  String get prayerCalculationMethod;

  /// No description provided for @prayerMadhhab.
  ///
  /// In en, this message translates to:
  /// **'Madhhab'**
  String get prayerMadhhab;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get commonError;

  /// No description provided for @commonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get commonLoading;

  /// No description provided for @errorPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Page Not Found'**
  String get errorPageTitle;

  /// No description provided for @errorPageMessage.
  ///
  /// In en, this message translates to:
  /// **'The requested screen could not be found.'**
  String get errorPageMessage;

  /// No description provided for @errorReturnHome.
  ///
  /// In en, this message translates to:
  /// **'Return to Home'**
  String get errorReturnHome;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
