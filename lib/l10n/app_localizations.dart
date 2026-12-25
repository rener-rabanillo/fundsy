import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fil.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fil'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Fundsy'**
  String get appName;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get commonTryAgain;

  /// No description provided for @commonSeeMore.
  ///
  /// In en, this message translates to:
  /// **'See more'**
  String get commonSeeMore;

  /// No description provided for @commonClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get commonClear;

  /// No description provided for @commonSomethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get commonSomethingWentWrong;

  /// No description provided for @drawerAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get drawerAccount;

  /// No description provided for @drawerPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get drawerPreferences;

  /// No description provided for @drawerSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get drawerSecurity;

  /// No description provided for @drawerPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get drawerPrivacyPolicy;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// No description provided for @logOutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get logOutConfirmTitle;

  /// No description provided for @logOutConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Your latest changes are saved to your account first. Then your data is removed from this phone, and it all comes back when you log in again.'**
  String get logOutConfirmBody;

  /// No description provided for @logOutFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t log out. Please try again.'**
  String get logOutFailed;

  /// No description provided for @profileDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get profileDetails;

  /// No description provided for @profileName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get profileName;

  /// No description provided for @profileEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get profileEmail;

  /// No description provided for @profileEmailReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Your email can’t be changed.'**
  String get profileEmailReadOnly;

  /// No description provided for @profileNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your name.'**
  String get profileNameRequired;

  /// No description provided for @profileNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Use 50 characters or fewer.'**
  String get profileNameTooLong;

  /// No description provided for @profileNameSaved.
  ///
  /// In en, this message translates to:
  /// **'Name saved.'**
  String get profileNameSaved;

  /// No description provided for @profileNameSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save your name. Please try again.'**
  String get profileNameSaveFailed;

  /// No description provided for @profileLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load your account.'**
  String get profileLoadFailed;

  /// No description provided for @profileMissing.
  ///
  /// In en, this message translates to:
  /// **'No account details yet.'**
  String get profileMissing;

  /// No description provided for @profileMissingMessage.
  ///
  /// In en, this message translates to:
  /// **'Log out and log in again to set up your account.'**
  String get profileMissingMessage;

  /// No description provided for @profileManage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get profileManage;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'Everything you saved in Fundsy is erased, on every phone.'**
  String get deleteAccountBody;

  /// No description provided for @deleteAccountWarning.
  ///
  /// In en, this message translates to:
  /// **'This can’t be undone.'**
  String get deleteAccountWarning;

  /// No description provided for @deleteAccountConfirmWord.
  ///
  /// In en, this message translates to:
  /// **'DELETE'**
  String get deleteAccountConfirmWord;

  /// No description provided for @deleteAccountOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'You’re offline'**
  String get deleteAccountOfflineTitle;

  /// No description provided for @deleteAccountOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'Connect to the internet to delete your account.'**
  String get deleteAccountOfflineBody;

  /// No description provided for @deleteAccountLogInTitle.
  ///
  /// In en, this message translates to:
  /// **'Log in again first'**
  String get deleteAccountLogInTitle;

  /// No description provided for @deleteAccountLogInBody.
  ///
  /// In en, this message translates to:
  /// **'To delete your account, log in again.'**
  String get deleteAccountLogInBody;

  /// No description provided for @deleteAccountFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t delete your account. Please try again.'**
  String get deleteAccountFailed;

  /// No description provided for @deleteAccountFailedReason.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t delete your account. {reason}'**
  String deleteAccountFailedReason(String reason);

  /// No description provided for @deleteAccountInProgress.
  ///
  /// In en, this message translates to:
  /// **'Deleting your account…'**
  String get deleteAccountInProgress;

  /// No description provided for @resetData.
  ///
  /// In en, this message translates to:
  /// **'Reset data'**
  String get resetData;

  /// No description provided for @resetDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset all your data?'**
  String get resetDataTitle;

  /// No description provided for @resetDataBody.
  ///
  /// In en, this message translates to:
  /// **'Fundsy goes back to how it was when you started. You stay logged in.'**
  String get resetDataBody;

  /// No description provided for @resetDataWarning.
  ///
  /// In en, this message translates to:
  /// **'This can’t be undone.'**
  String get resetDataWarning;

  /// No description provided for @resetDataConfirmWord.
  ///
  /// In en, this message translates to:
  /// **'RESET'**
  String get resetDataConfirmWord;

  /// No description provided for @resetDataTypeToConfirm.
  ///
  /// In en, this message translates to:
  /// **'Type {word} to confirm'**
  String resetDataTypeToConfirm(String word);

  /// No description provided for @resetDataConfirm.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetDataConfirm;

  /// No description provided for @resetDataInProgress.
  ///
  /// In en, this message translates to:
  /// **'Resetting your data…'**
  String get resetDataInProgress;

  /// No description provided for @resetDataDone.
  ///
  /// In en, this message translates to:
  /// **'Your data was reset.'**
  String get resetDataDone;

  /// No description provided for @resetDataFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t reset your data. Please try again.'**
  String get resetDataFailed;

  /// No description provided for @logOutUploading.
  ///
  /// In en, this message translates to:
  /// **'Saving your latest changes…'**
  String get logOutUploading;

  /// No description provided for @logOutInProgress.
  ///
  /// In en, this message translates to:
  /// **'Logging out…'**
  String get logOutInProgress;

  /// No description provided for @waitAMomentHint.
  ///
  /// In en, this message translates to:
  /// **'This may take a moment.'**
  String get waitAMomentHint;

  /// No description provided for @logOutUnsyncedTitle.
  ///
  /// In en, this message translates to:
  /// **'Some changes aren’t saved yet'**
  String get logOutUnsyncedTitle;

  /// No description provided for @logOutUnsyncedBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change isn’t} other{{count} changes aren’t}} saved to your account yet. If you log out now, {count, plural, =1{it will} other{they will}} be lost. Connect to the internet and try again to keep {count, plural, =1{it} other{them}}.'**
  String logOutUnsyncedBody(int count);

  /// No description provided for @logOutAnyway.
  ///
  /// In en, this message translates to:
  /// **'Log out anyway'**
  String get logOutAnyway;

  /// No description provided for @preferencesAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get preferencesAppearance;

  /// No description provided for @preferencesTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get preferencesTheme;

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

  /// No description provided for @themeSystemDescription.
  ///
  /// In en, this message translates to:
  /// **'Follow your device’s setting.'**
  String get themeSystemDescription;

  /// No description provided for @preferencesLanguageAndRegion.
  ///
  /// In en, this message translates to:
  /// **'Language & region'**
  String get preferencesLanguageAndRegion;

  /// No description provided for @preferencesLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get preferencesLanguage;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageFilipino.
  ///
  /// In en, this message translates to:
  /// **'Filipino'**
  String get languageFilipino;

  /// No description provided for @preferencesCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get preferencesCurrency;

  /// No description provided for @currencyPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a currency'**
  String get currencyPickerTitle;

  /// No description provided for @currencySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name, code or country'**
  String get currencySearchHint;

  /// No description provided for @currencyNoResults.
  ///
  /// In en, this message translates to:
  /// **'No currency matches “{query}”.'**
  String currencyNoResults(String query);

  /// No description provided for @currencyChangeNote.
  ///
  /// In en, this message translates to:
  /// **'Amounts aren’t converted when you change the currency: only the symbol changes.'**
  String get currencyChangeNote;

  /// No description provided for @preferencesNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get preferencesNotifications;

  /// No description provided for @notificationsEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enable notifications'**
  String get notificationsEnabled;

  /// No description provided for @notificationsEnabledDescription.
  ///
  /// In en, this message translates to:
  /// **'Reminders for due dates, goals and scheduled transactions.'**
  String get notificationsEnabledDescription;

  /// No description provided for @dailyReminder.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder to log expenses'**
  String get dailyReminder;

  /// No description provided for @dailyReminderDescription.
  ///
  /// In en, this message translates to:
  /// **'A notification every day to record your expenses.'**
  String get dailyReminderDescription;

  /// No description provided for @dailyReminderTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get dailyReminderTime;

  /// No description provided for @dailyReminderSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save the daily reminder. Please try again.'**
  String get dailyReminderSaveFailed;

  /// No description provided for @preferencesSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save your preferences. Please try again.'**
  String get preferencesSaveFailed;

  /// No description provided for @preferencesSync.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get preferencesSync;

  /// No description provided for @syncOffline.
  ///
  /// In en, this message translates to:
  /// **'You’re offline. Your changes are saved on this phone and will be backed up when you’re connected again.'**
  String get syncOffline;

  /// No description provided for @syncChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking your connection…'**
  String get syncChecking;

  /// No description provided for @syncUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Everything is backed up.'**
  String get syncUpToDate;

  /// No description provided for @syncOfflinePending.
  ///
  /// In en, this message translates to:
  /// **'You’re offline. Your changes will be backed up when you’re connected again.'**
  String get syncOfflinePending;

  /// No description provided for @syncUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Your changes are saved on this phone. Fundsy will back them up as soon as it can.'**
  String get syncUnavailable;

  /// No description provided for @syncPushed.
  ///
  /// In en, this message translates to:
  /// **'All your changes are backed up.'**
  String get syncPushed;

  /// No description provided for @syncIdle.
  ///
  /// In en, this message translates to:
  /// **'Your changes are saved on this phone and backed up automatically.'**
  String get syncIdle;

  /// No description provided for @securityPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get securityPassword;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @changePasswordDescription.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters with uppercase and lowercase letters, a number and a special character.'**
  String get changePasswordDescription;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @confirmNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get confirmNewPassword;

  /// No description provided for @currentPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password.'**
  String get currentPasswordRequired;

  /// No description provided for @passwordsDontMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords don’t match.'**
  String get passwordsDontMatch;

  /// No description provided for @passwordSameAsCurrent.
  ///
  /// In en, this message translates to:
  /// **'Use a password different from your current one.'**
  String get passwordSameAsCurrent;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed.'**
  String get passwordChanged;

  /// No description provided for @twoFactorTitle.
  ///
  /// In en, this message translates to:
  /// **'Two-factor authentication'**
  String get twoFactorTitle;

  /// No description provided for @twoFactorDescription.
  ///
  /// In en, this message translates to:
  /// **'When you log in, we’ll email you a code to enter.'**
  String get twoFactorDescription;

  /// No description provided for @accessLogs.
  ///
  /// In en, this message translates to:
  /// **'Access logs'**
  String get accessLogs;

  /// No description provided for @accessLogsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No activity yet.'**
  String get accessLogsEmpty;

  /// No description provided for @accessActionLogIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get accessActionLogIn;

  /// No description provided for @accessActionOtpRequest.
  ///
  /// In en, this message translates to:
  /// **'Verification code sent'**
  String get accessActionOtpRequest;

  /// No description provided for @accessActionLogOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get accessActionLogOut;

  /// No description provided for @accessActionSync.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get accessActionSync;

  /// No description provided for @accessStatusSuccess.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get accessStatusSuccess;

  /// No description provided for @accessStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get accessStatusFailed;

  /// No description provided for @accessLogTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get accessLogTime;

  /// No description provided for @accessLogAction.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get accessLogAction;

  /// No description provided for @accessLogDevice.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get accessLogDevice;

  /// No description provided for @accessLogStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get accessLogStatus;

  /// No description provided for @activeSessions.
  ///
  /// In en, this message translates to:
  /// **'Signed-in devices'**
  String get activeSessions;

  /// No description provided for @sessionThisDevice.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get sessionThisDevice;

  /// No description provided for @sessionLastActive.
  ///
  /// In en, this message translates to:
  /// **'Last active {time}'**
  String sessionLastActive(String time);

  /// No description provided for @sessionLogOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out {device}?'**
  String sessionLogOutTitle(String device);

  /// No description provided for @sessionLogOutBody.
  ///
  /// In en, this message translates to:
  /// **'That device will have to log in again.'**
  String get sessionLogOutBody;

  /// No description provided for @sessionLoggedOut.
  ///
  /// In en, this message translates to:
  /// **'Device logged out.'**
  String get sessionLoggedOut;

  /// No description provided for @sessionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No other devices are signed in.'**
  String get sessionsEmpty;

  /// No description provided for @reminderDailyTitle.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get reminderDailyTitle;

  /// No description provided for @reminderDailyBody.
  ///
  /// In en, this message translates to:
  /// **'Record your expenses today'**
  String get reminderDailyBody;

  /// No description provided for @reminderPayBody.
  ///
  /// In en, this message translates to:
  /// **'Pay your {account} on or before {date}'**
  String reminderPayBody(String account, String date);

  /// No description provided for @reminderPayLiabilityBody.
  ///
  /// In en, this message translates to:
  /// **'Pay your liability on or before {date}'**
  String reminderPayLiabilityBody(String date);

  /// No description provided for @reminderGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'{goal} needs funding'**
  String reminderGoalTitle(String goal);

  /// No description provided for @reminderGoalBody.
  ///
  /// In en, this message translates to:
  /// **'Fund your {goal} on or before {date} to stay on track'**
  String reminderGoalBody(String goal, String date);

  /// No description provided for @reminderTransferTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get reminderTransferTitle;

  /// No description provided for @reminderScheduledTransactionTitle.
  ///
  /// In en, this message translates to:
  /// **'Scheduled transaction'**
  String get reminderScheduledTransactionTitle;

  /// No description provided for @privacyLastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated: {date}'**
  String privacyLastUpdated(String date);

  /// No description provided for @privacyToBeConfirmed.
  ///
  /// In en, this message translates to:
  /// **'To be confirmed'**
  String get privacyToBeConfirmed;

  /// No description provided for @privacyIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'About this policy'**
  String get privacyIntroTitle;

  /// No description provided for @privacyIntroBody.
  ///
  /// In en, this message translates to:
  /// **'This Privacy Policy explains what information Fundsy collects, where it is kept, how it is used (including by Fundsy\'s AI features) and the choices you have. Fundsy is developed by SquadCore [To be confirmed: registered business name and address].\nWe handle your personal information in line with the Data Privacy Act of 2012 (Republic Act No. 10173) of the Philippines and its implementing rules.'**
  String get privacyIntroBody;

  /// No description provided for @privacyCollectTitle.
  ///
  /// In en, this message translates to:
  /// **'Information we collect'**
  String get privacyCollectTitle;

  /// No description provided for @privacyCollectBody.
  ///
  /// In en, this message translates to:
  /// **'Information you give us:\n• Your account: your name, your email address and your password. Your password is never kept on your phone, and Fundsy keeps it only in a scrambled form that can\'t be turned back into your password.\n• Your finances: your accounts (names, types, balances, credit limits, interest and loan details), transactions (amounts, dates and times, descriptions, notes, categories), transfers, categories, budgets, goals, scheduled transactions and reminders.\n• Your preferences: theme, language, currency and notification settings.\n• What you give the AI features: your chat messages, the text read from receipts you scan, and the assumptions and estimates you enter for a risk analysis.\n\nInformation created when you use Fundsy:\n• Access logs: log-ins (including failed attempts), verification code requests, log-outs and backups (at most one entry an hour for each phone), each with the time, whether it worked, and your phone\'s Fundsy and Android versions. We don\'t keep your IP address or your location in them.\n• Logged-in phones: one entry for each phone, with its Fundsy and Android versions and when it was last used.\n• Your AI use: how much of your daily chat allowance you\'ve used, and your latest risk analysis results.\n• Notifications sent to you, kept only on your phone.\n\nTo stop abuse, Fundsy counts repeated attempts (such as log-ins) for a short time. The internet address used to count them is kept only in scrambled form, and the count is deleted when the time is up.\nWe don\'t collect your contacts, your precise location, or your photos and other files.'**
  String get privacyCollectBody;

  /// No description provided for @privacyUseTitle.
  ///
  /// In en, this message translates to:
  /// **'How we use your information'**
  String get privacyUseTitle;

  /// No description provided for @privacyUseBody.
  ///
  /// In en, this message translates to:
  /// **'We use your information to:\n• show your balances, budgets, goals, reports, calendar and reminders;\n• back up your data and keep it the same on every phone you log in on;\n• run the AI features you choose to use: the chat assistant, receipt scanning and the risk analysis;\n• keep your account safe: verification codes, two-step log-in, access logs, logged-in phones and limits on repeated attempts;\n• email you about your account, such as verification codes. We don\'t send marketing emails.\n\nWe don\'t sell your information, share it for advertising, or use it to build advertising profiles.'**
  String get privacyUseBody;

  /// No description provided for @privacyStorageTitle.
  ///
  /// In en, this message translates to:
  /// **'Where your data is stored'**
  String get privacyStorageTitle;

  /// No description provided for @privacyStorageBody.
  ///
  /// In en, this message translates to:
  /// **'Fundsy works offline first. Everything you record is saved on your phone first, and the app works without an internet connection.\nWhen you\'re online, your changes are backed up in the background to Fundsy\'s online service, so they\'re safe and your other phones receive them. Fundsy\'s online service and its database are hosted by Render (render.com) in [To be confirmed: Render region, e.g. Singapore or Oregon, USA]. Only Fundsy\'s online service can reach the database. If it is hosted outside the Philippines, your data is transferred there and protected as this policy describes.\nYour preferences are saved on your phone and backed up the same way. The keys that keep you logged in are kept in your phone\'s secure storage.'**
  String get privacyStorageBody;

  /// No description provided for @privacyAiTitle.
  ///
  /// In en, this message translates to:
  /// **'AI features'**
  String get privacyAiTitle;

  /// No description provided for @privacyAiBody.
  ///
  /// In en, this message translates to:
  /// **'Fundsy\'s AI features go through Fundsy\'s own online service, which sends requests to DeepSeek, an AI company based in China, where your requests are processed. The app never sends your data to DeepSeek directly. Each feature sends only what it needs:\n• Chat assistant: your conversation (up to the last 20 messages) and a summary of your backed-up data: your name and currency, your accounts with their balances, your Money Bag, this month\'s budgets, your goals, your income and spending for the last 3 months, your 30 most recent transactions (date, description, amount, account and category) and your upcoming scheduled transactions. Your email address and your notes are not sent. Changes that aren\'t backed up yet aren\'t included.\n• Receipt scanning: the text read from the receipt on your phone, with the names and types of your open accounts and visible categories, so the AI can suggest which ones to use. The photo is never sent.\n• Risk analysis: the simulation runs on Fundsy\'s own online service, not at DeepSeek. DeepSeek receives only the results (scores, chances and amounts) and the names of the accounts, goals and categories involved, to write the explanations and recommendations. Your name and email address are not sent.\nRequests to DeepSeek carry a random Fundsy user ID, never your email address.\nFundsy doesn\'t store your chat messages or the AI\'s replies: it keeps only how much of your daily chat allowance you\'ve used, for 24 hours. Risk analysis results are kept for 30 days so you can see your latest one. Receipt suggestions are not stored.\n[To be confirmed: how long DeepSeek keeps API requests and whether it may use them to improve its models, from DeepSeek\'s current terms]\nAI answers can be wrong. They are suggestions, not financial advice, and Fundsy never changes your transactions or plans from an AI answer: you always confirm first.'**
  String get privacyAiBody;

  /// No description provided for @privacyOnDeviceTitle.
  ///
  /// In en, this message translates to:
  /// **'Processing on your device'**
  String get privacyOnDeviceTitle;

  /// No description provided for @privacyOnDeviceBody.
  ///
  /// In en, this message translates to:
  /// **'• Receipt scanning: the text is read from the photo on your phone with Google ML Kit. The photo stays on your phone.\n• Statement import: CSV and PDF files are read on your phone. Only the transactions you confirm are saved (and backed up like any other transaction); the file itself isn\'t sent anywhere.\n• Voice typing (search and chat): your speech is turned into text by your phone\'s speech recognition service (for example, Google\'s on Android), which may process the audio under its own privacy policy. Fundsy receives only the text.\n• Reminders and earned interest are worked out and scheduled on your phone.\n• Fingerprint or face unlock is handled by your phone. Fundsy never receives your fingerprint or face.'**
  String get privacyOnDeviceBody;

  /// No description provided for @privacySharingTitle.
  ///
  /// In en, this message translates to:
  /// **'Sharing your information'**
  String get privacySharingTitle;

  /// No description provided for @privacySharingBody.
  ///
  /// In en, this message translates to:
  /// **'We share your information only:\n• with the service providers that run Fundsy for us: Render (hosting and database), [To be confirmed: email service name] (sending verification codes) and DeepSeek (the AI features described above). Each receives only what it needs to do this;\n• when the law requires it, such as a valid court order;\n• with your consent.\nWe don\'t sell your information.'**
  String get privacySharingBody;

  /// No description provided for @privacyRetentionTitle.
  ///
  /// In en, this message translates to:
  /// **'How long we keep your data'**
  String get privacyRetentionTitle;

  /// No description provided for @privacyRetentionBody.
  ///
  /// In en, this message translates to:
  /// **'• On your phone: your data stays until you delete it, log out or delete your account. Logging out backs up any unsaved changes, then erases Fundsy\'s data from that phone.\n• Your account and financial data in Fundsy\'s online backup: kept while your account exists. Deleting your account erases them right away, with your preferences, access logs, logged-in phones and risk analysis results. [To be confirmed: how long the hosting provider\'s database backups keep copies after that]\n• Access logs: 90 days.\n• Risk analysis results: 30 days.\n• Chat allowance: 24 hours. Chat messages aren\'t stored.\n• Verification codes: they stop working within minutes and are deleted after 1 day.\n• Logged-in phones: removed when you log out, or 30 days after the phone was last used.\n• Sign-ups whose email address is never verified: deleted after 7 days.\n• Counts of repeated attempts: deleted when their time is up.'**
  String get privacyRetentionBody;

  /// No description provided for @privacySecurityTitle.
  ///
  /// In en, this message translates to:
  /// **'How we protect your data'**
  String get privacySecurityTitle;

  /// No description provided for @privacySecurityBody.
  ///
  /// In en, this message translates to:
  /// **'• Data travels between the app and Fundsy\'s online service over an encrypted connection (HTTPS).\n• Passwords, verification codes and the keys that keep you logged in are kept only in scrambled form.\n• Each phone has its own log-in, which ends after 30 days without use. You can log out any phone from Security.\n• Your data is kept apart from other users\' data: Fundsy only ever reads and changes your own.\n• Only Fundsy\'s online service can reach the database. [To be confirmed: whether the hosting provider encrypts stored data]\n• Repeated attempts (log-ins, codes, AI requests) are limited.\n• Data on your phone is protected by your phone\'s own security, so use a screen lock. You can also turn on two-step log-in with an emailed code, lock Fundsy with your fingerprint, face or phone PIN, review your access logs, and log out phones you don\'t recognize.'**
  String get privacySecurityBody;

  /// No description provided for @privacyRightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your rights'**
  String get privacyRightsTitle;

  /// No description provided for @privacyRightsBody.
  ///
  /// In en, this message translates to:
  /// **'Under the Data Privacy Act, you have the right to:\n• be informed about how your data is used (this policy);\n• access your data: everything you\'ve recorded is in the app, and you can ask us for a copy in a common format [To be confirmed: how to request it];\n• correct your data: edit your transactions, accounts and other entries, and your name in Account;\n• object and withdraw your consent: you can stop using the AI features at any time, or delete your account;\n• have your data erased: Delete account in Account erases it from your phone and from Fundsy\'s online backup;\n• file a complaint with the National Privacy Commission (privacy.gov.ph).'**
  String get privacyRightsBody;

  /// No description provided for @privacyPermissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Device permissions'**
  String get privacyPermissionsTitle;

  /// No description provided for @privacyPermissionsBody.
  ///
  /// In en, this message translates to:
  /// **'Fundsy asks for a permission only when you use the feature that needs it, and works without it:\n• Camera and photos: to scan receipts.\n• Microphone and speech recognition: for voice typing in search and the chat.\n• Files: only the statement file you choose to import.\n• Notifications: for reminders. You can turn them off in Preferences.\n• Fingerprint or face unlock: for the app lock, if you turn it on in Security.\n• Internet: to back up your data and use the AI features.'**
  String get privacyPermissionsBody;

  /// No description provided for @privacyChildrenTitle.
  ///
  /// In en, this message translates to:
  /// **'Children'**
  String get privacyChildrenTitle;

  /// No description provided for @privacyChildrenBody.
  ///
  /// In en, this message translates to:
  /// **'Fundsy is not meant for children under [To be confirmed: minimum age], and we don\'t knowingly collect their information.'**
  String get privacyChildrenBody;

  /// No description provided for @privacyChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Changes to this policy'**
  String get privacyChangesTitle;

  /// No description provided for @privacyChangesBody.
  ///
  /// In en, this message translates to:
  /// **'When we change this policy, we\'ll update the date above and tell you in the app before the changes take effect.'**
  String get privacyChangesBody;

  /// No description provided for @privacyContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact us'**
  String get privacyContactTitle;

  /// No description provided for @privacyContactBody.
  ///
  /// In en, this message translates to:
  /// **'For questions about your privacy or to exercise your rights, contact our Data Protection Officer at [To be confirmed: email address].'**
  String get privacyContactBody;

  /// No description provided for @errorCheckEntries.
  ///
  /// In en, this message translates to:
  /// **'Some details aren’t valid. Please check them and try again.'**
  String get errorCheckEntries;

  /// No description provided for @errorAccountTypeLocked.
  ///
  /// In en, this message translates to:
  /// **'An account’s type can’t be changed.'**
  String get errorAccountTypeLocked;

  /// No description provided for @errorAccountHasTransactions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{This account is used in 1 transaction.} other{This account is used in {count} transactions.}}'**
  String errorAccountHasTransactions(int count);

  /// No description provided for @errorAccountHasSchedules.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{This account is used in 1 scheduled transaction.} other{This account is used in {count} scheduled transactions.}}'**
  String errorAccountHasSchedules(int count);

  /// No description provided for @errorCategoryTypeLocked.
  ///
  /// In en, this message translates to:
  /// **'A category’s type can’t be changed.'**
  String get errorCategoryTypeLocked;

  /// No description provided for @errorCategoryInTransactions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{This category is used in 1 transaction.} other{This category is used in {count} transactions.}}'**
  String errorCategoryInTransactions(int count);

  /// No description provided for @errorCategoryInSchedules.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{This category is used in 1 scheduled transaction.} other{This category is used in {count} scheduled transactions.}}'**
  String errorCategoryInSchedules(int count);

  /// No description provided for @errorCategoryInEarnedInterest.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{This category is used by 1 account’s earned interest.} other{This category is used by {count} accounts’ earned interest.}}'**
  String errorCategoryInEarnedInterest(int count);

  /// No description provided for @errorMoneyBagShort.
  ///
  /// In en, this message translates to:
  /// **'There isn’t enough money in the money bag.'**
  String get errorMoneyBagShort;

  /// No description provided for @errorBudgetShort.
  ///
  /// In en, this message translates to:
  /// **'This budget doesn’t have enough funds to move.'**
  String get errorBudgetShort;

  /// No description provided for @errorGoalShort.
  ///
  /// In en, this message translates to:
  /// **'This goal doesn’t have enough funds to move.'**
  String get errorGoalShort;

  /// No description provided for @errorOnlyExpenseBudgets.
  ///
  /// In en, this message translates to:
  /// **'Only expense categories can be budgeted.'**
  String get errorOnlyExpenseBudgets;

  /// No description provided for @errorAccountClosedForSchedules.
  ///
  /// In en, this message translates to:
  /// **'{account} is closed. Reopen it to schedule transactions.'**
  String errorAccountClosedForSchedules(String account);

  /// No description provided for @errorScheduleNeedsIncomeCategory.
  ///
  /// In en, this message translates to:
  /// **'This needs an income category.'**
  String get errorScheduleNeedsIncomeCategory;

  /// No description provided for @errorScheduleNeedsExpenseCategory.
  ///
  /// In en, this message translates to:
  /// **'This needs an expense category.'**
  String get errorScheduleNeedsExpenseCategory;

  /// No description provided for @errorTransferLegEdit.
  ///
  /// In en, this message translates to:
  /// **'This is part of a transfer. Edit the transfer instead.'**
  String get errorTransferLegEdit;

  /// No description provided for @errorTransferLegDelete.
  ///
  /// In en, this message translates to:
  /// **'This is part of a transfer. Delete the transfer instead.'**
  String get errorTransferLegDelete;

  /// No description provided for @errorTransactionKindLocked.
  ///
  /// In en, this message translates to:
  /// **'This transaction’s type can’t be changed.'**
  String get errorTransactionKindLocked;

  /// No description provided for @errorTransferWithinBudgetHasNoCategory.
  ///
  /// In en, this message translates to:
  /// **'This transfer stays within the same side of the budget, so it has no category.'**
  String get errorTransferWithinBudgetHasNoCategory;

  /// No description provided for @errorTransferAcrossBudgetNeedsCategory.
  ///
  /// In en, this message translates to:
  /// **'This transfer moves money across the budget, so it needs a category.'**
  String get errorTransferAcrossBudgetNeedsCategory;

  /// No description provided for @errorLeavingBudgetNeedsExpense.
  ///
  /// In en, this message translates to:
  /// **'Money leaving the budget needs an expense category.'**
  String get errorLeavingBudgetNeedsExpense;

  /// No description provided for @errorEnteringBudgetNeedsIncome.
  ///
  /// In en, this message translates to:
  /// **'Money entering the budget needs an income category.'**
  String get errorEnteringBudgetNeedsIncome;

  /// No description provided for @errorAccountClosedForTransactions.
  ///
  /// In en, this message translates to:
  /// **'{account} is closed. Reopen it to record transactions.'**
  String errorAccountClosedForTransactions(String account);

  /// No description provided for @errorAccountNotFound.
  ///
  /// In en, this message translates to:
  /// **'This account doesn’t exist anymore.'**
  String get errorAccountNotFound;

  /// No description provided for @errorCategoryNotFound.
  ///
  /// In en, this message translates to:
  /// **'This category doesn’t exist anymore.'**
  String get errorCategoryNotFound;

  /// No description provided for @errorTransactionNotFound.
  ///
  /// In en, this message translates to:
  /// **'This transaction or one of its accounts doesn’t exist anymore.'**
  String get errorTransactionNotFound;

  /// No description provided for @errorRecordNotFound.
  ///
  /// In en, this message translates to:
  /// **'This item doesn’t exist anymore.'**
  String get errorRecordNotFound;

  /// No description provided for @errorBudgetOrGoalNotFound.
  ///
  /// In en, this message translates to:
  /// **'This budget or goal doesn’t exist anymore.'**
  String get errorBudgetOrGoalNotFound;

  /// No description provided for @accountTypeCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get accountTypeCash;

  /// No description provided for @accountTypeCredit.
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get accountTypeCredit;

  /// No description provided for @accountTypeAsset.
  ///
  /// In en, this message translates to:
  /// **'Asset'**
  String get accountTypeAsset;

  /// No description provided for @accountTypeLiability.
  ///
  /// In en, this message translates to:
  /// **'Liability'**
  String get accountTypeLiability;

  /// No description provided for @accountTypeLoan.
  ///
  /// In en, this message translates to:
  /// **'Loan'**
  String get accountTypeLoan;

  /// No description provided for @categoryTypeIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get categoryTypeIncome;

  /// No description provided for @categoryTypeExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get categoryTypeExpense;

  /// No description provided for @goalTypeVariable.
  ///
  /// In en, this message translates to:
  /// **'Variable'**
  String get goalTypeVariable;

  /// No description provided for @goalTypeFixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed'**
  String get goalTypeFixed;

  /// No description provided for @frequencyDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get frequencyDaily;

  /// No description provided for @frequencyWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get frequencyWeekly;

  /// No description provided for @frequencyBiWeekly.
  ///
  /// In en, this message translates to:
  /// **'Every two weeks'**
  String get frequencyBiWeekly;

  /// No description provided for @frequencySemiMonthly.
  ///
  /// In en, this message translates to:
  /// **'Twice a month'**
  String get frequencySemiMonthly;

  /// No description provided for @frequencyMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get frequencyMonthly;

  /// No description provided for @frequencyQuarterly.
  ///
  /// In en, this message translates to:
  /// **'Quarterly'**
  String get frequencyQuarterly;

  /// No description provided for @frequencySemiAnnually.
  ///
  /// In en, this message translates to:
  /// **'Semi-annually'**
  String get frequencySemiAnnually;

  /// No description provided for @frequencyAnnually.
  ///
  /// In en, this message translates to:
  /// **'Annually'**
  String get frequencyAnnually;

  /// No description provided for @reportPeriodWeekShort.
  ///
  /// In en, this message translates to:
  /// **'W'**
  String get reportPeriodWeekShort;

  /// No description provided for @reportPeriodMonthShort.
  ///
  /// In en, this message translates to:
  /// **'M'**
  String get reportPeriodMonthShort;

  /// No description provided for @reportPeriodYearShort.
  ///
  /// In en, this message translates to:
  /// **'Y'**
  String get reportPeriodYearShort;

  /// No description provided for @reportPeriodWeek.
  ///
  /// In en, this message translates to:
  /// **'1 week'**
  String get reportPeriodWeek;

  /// No description provided for @reportPeriodMonth.
  ///
  /// In en, this message translates to:
  /// **'1 month'**
  String get reportPeriodMonth;

  /// No description provided for @reportPeriodYear.
  ///
  /// In en, this message translates to:
  /// **'1 year'**
  String get reportPeriodYear;

  /// No description provided for @searchKindAccounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get searchKindAccounts;

  /// No description provided for @searchKindCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get searchKindCategories;

  /// No description provided for @searchKindGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get searchKindGoals;

  /// No description provided for @searchKindTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get searchKindTransactions;

  /// No description provided for @transactionTypeInflow.
  ///
  /// In en, this message translates to:
  /// **'Inflow'**
  String get transactionTypeInflow;

  /// No description provided for @transactionTypeOutflow.
  ///
  /// In en, this message translates to:
  /// **'Outflow'**
  String get transactionTypeOutflow;

  /// No description provided for @transactionTypeTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get transactionTypeTransfer;

  /// No description provided for @transactionTypeIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get transactionTypeIncome;

  /// No description provided for @transactionTypeExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get transactionTypeExpense;

  /// No description provided for @transactionSortNewestFirst.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get transactionSortNewestFirst;

  /// No description provided for @transactionSortOldestFirst.
  ///
  /// In en, this message translates to:
  /// **'Oldest first'**
  String get transactionSortOldestFirst;

  /// No description provided for @transactionSortHighestAmount.
  ///
  /// In en, this message translates to:
  /// **'Highest amount'**
  String get transactionSortHighestAmount;

  /// No description provided for @transactionSortLowestAmount.
  ///
  /// In en, this message translates to:
  /// **'Lowest amount'**
  String get transactionSortLowestAmount;

  /// No description provided for @transactionPeriodUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get transactionPeriodUpcoming;

  /// No description provided for @transactionPeriodToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get transactionPeriodToday;

  /// No description provided for @transactionPeriodYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get transactionPeriodYesterday;

  /// No description provided for @transactionPeriodThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get transactionPeriodThisWeek;

  /// No description provided for @transactionPeriodLastWeek.
  ///
  /// In en, this message translates to:
  /// **'Last week'**
  String get transactionPeriodLastWeek;

  /// No description provided for @transactionPeriodThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get transactionPeriodThisMonth;

  /// No description provided for @transactionPeriodLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get transactionPeriodLastMonth;

  /// No description provided for @transactionPeriodLongAgo.
  ///
  /// In en, this message translates to:
  /// **'A long time ago'**
  String get transactionPeriodLongAgo;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'This screen is coming soon.'**
  String get comingSoon;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navAccounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get navAccounts;

  /// No description provided for @navPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get navPlan;

  /// No description provided for @navTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get navTransactions;

  /// No description provided for @addTransaction.
  ///
  /// In en, this message translates to:
  /// **'Add transaction'**
  String get addTransaction;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @notificationsNew.
  ///
  /// In en, this message translates to:
  /// **'Notifications, {count} new'**
  String notificationsNew(String count);

  /// No description provided for @riskAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Risk Analysis'**
  String get riskAnalysis;

  /// No description provided for @chat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chat;

  /// No description provided for @pickADate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get pickADate;

  /// No description provided for @clearDate.
  ///
  /// In en, this message translates to:
  /// **'Clear date'**
  String get clearDate;

  /// No description provided for @startingBalance.
  ///
  /// In en, this message translates to:
  /// **'Starting balance'**
  String get startingBalance;

  /// No description provided for @unknownAccount.
  ///
  /// In en, this message translates to:
  /// **'Unknown account'**
  String get unknownAccount;

  /// No description provided for @dateRangeFrom.
  ///
  /// In en, this message translates to:
  /// **'From {date}'**
  String dateRangeFrom(String date);

  /// No description provided for @dateRangeUntil.
  ///
  /// In en, this message translates to:
  /// **'Until {date}'**
  String dateRangeUntil(String date);

  /// No description provided for @validationPreferredNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Preferred name is required.'**
  String get validationPreferredNameRequired;

  /// No description provided for @validationNameTooShort.
  ///
  /// In en, this message translates to:
  /// **'Name must be at least 2 characters.'**
  String get validationNameTooShort;

  /// No description provided for @validationEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email address is required.'**
  String get validationEmailRequired;

  /// No description provided for @validationEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get validationEmailInvalid;

  /// No description provided for @validationPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required.'**
  String get validationPasswordRequired;

  /// No description provided for @validationPasswordNeeds.
  ///
  /// In en, this message translates to:
  /// **'Password needs: {missing}.'**
  String validationPasswordNeeds(String missing);

  /// No description provided for @validationConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password.'**
  String get validationConfirmPassword;

  /// No description provided for @validationPasswordsDontMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get validationPasswordsDontMatch;

  /// No description provided for @passwordRuleLength.
  ///
  /// In en, this message translates to:
  /// **'At least {count} characters'**
  String passwordRuleLength(String count);

  /// No description provided for @passwordRuleLowercase.
  ///
  /// In en, this message translates to:
  /// **'One lowercase letter'**
  String get passwordRuleLowercase;

  /// No description provided for @passwordRuleUppercase.
  ///
  /// In en, this message translates to:
  /// **'One uppercase letter'**
  String get passwordRuleUppercase;

  /// No description provided for @passwordRuleNumber.
  ///
  /// In en, this message translates to:
  /// **'One number'**
  String get passwordRuleNumber;

  /// No description provided for @passwordRuleSpecial.
  ///
  /// In en, this message translates to:
  /// **'One special character'**
  String get passwordRuleSpecial;

  /// No description provided for @logInFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t log in. Please try again.'**
  String get logInFailed;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get welcomeBack;

  /// No description provided for @logInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Log in to continue managing your finances.'**
  String get logInSubtitle;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'you@example.com'**
  String get emailHint;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @enterPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get enterPasswordHint;

  /// No description provided for @logIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get logIn;

  /// No description provided for @noAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Don’t have an account?'**
  String get noAccountPrompt;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signUp;

  /// No description provided for @signUpStepNameTitle.
  ///
  /// In en, this message translates to:
  /// **'What should we call you?'**
  String get signUpStepNameTitle;

  /// No description provided for @signUpStepNameSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the name you’d like us to use.'**
  String get signUpStepNameSubtitle;

  /// No description provided for @signUpStepEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'What’s your email?'**
  String get signUpStepEmailTitle;

  /// No description provided for @signUpStepEmailSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You’ll use it to log in to Fundsy.'**
  String get signUpStepEmailSubtitle;

  /// No description provided for @signUpStepPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a password'**
  String get signUpStepPasswordTitle;

  /// No description provided for @signUpStepPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Make it strong to keep your finances safe.'**
  String get signUpStepPasswordSubtitle;

  /// No description provided for @signUpStepConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm your password'**
  String get signUpStepConfirmTitle;

  /// No description provided for @signUpStepConfirmSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Type your password again to make sure it matches.'**
  String get signUpStepConfirmSubtitle;

  /// Under the confirm password field. {policy} is the Privacy Policy link (drawerPrivacyPolicy).
  ///
  /// In en, this message translates to:
  /// **'By signing up to Fundsy, you agree to the app\'s {policy}.'**
  String signUpPrivacyAgreement(String policy);

  /// No description provided for @signUpFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t sign up. Please try again.'**
  String get signUpFailed;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @preferredName.
  ///
  /// In en, this message translates to:
  /// **'Preferred name'**
  String get preferredName;

  /// No description provided for @preferredNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Alex'**
  String get preferredNameHint;

  /// No description provided for @createPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Create a password'**
  String get createPasswordHint;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @reenterPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Re-enter your password'**
  String get reenterPasswordHint;

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String stepOf(String current, String total);

  /// No description provided for @onboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Your money, in control.'**
  String get onboardingTitle;

  /// No description provided for @onboardingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Budget, plan and stay ahead of risks.'**
  String get onboardingSubtitle;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @haveAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get haveAccountPrompt;

  /// No description provided for @ordinal.
  ///
  /// In en, this message translates to:
  /// **'{n}th'**
  String ordinal(String n);

  /// No description provided for @commonAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// No description provided for @commonNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get commonNext;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get commonName;

  /// No description provided for @commonIcon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get commonIcon;

  /// No description provided for @commonCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get commonCustom;

  /// No description provided for @chooseAnIcon.
  ///
  /// In en, this message translates to:
  /// **'Choose an icon'**
  String get chooseAnIcon;

  /// No description provided for @validationEnterAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount.'**
  String get validationEnterAmount;

  /// No description provided for @validationValidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount.'**
  String get validationValidAmount;

  /// No description provided for @validationPositiveAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a positive amount.'**
  String get validationPositiveAmount;

  /// No description provided for @validationGreaterThanZero.
  ///
  /// In en, this message translates to:
  /// **'Must be greater than zero.'**
  String get validationGreaterThanZero;

  /// No description provided for @validationEnterRate.
  ///
  /// In en, this message translates to:
  /// **'Enter a rate, e.g. 2.5.'**
  String get validationEnterRate;

  /// No description provided for @validationPercentRange.
  ///
  /// In en, this message translates to:
  /// **'Must be between 0 and 100.'**
  String get validationPercentRange;

  /// No description provided for @validationChooseDay.
  ///
  /// In en, this message translates to:
  /// **'Choose a day.'**
  String get validationChooseDay;

  /// No description provided for @rateHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 2.5'**
  String get rateHint;

  /// No description provided for @semiMonthlyFirstAndFifteenth.
  ///
  /// In en, this message translates to:
  /// **'1st and 15th day of the month'**
  String get semiMonthlyFirstAndFifteenth;

  /// No description provided for @semiMonthlyFifteenthAndLast.
  ///
  /// In en, this message translates to:
  /// **'15th and last day of the month'**
  String get semiMonthlyFifteenthAndLast;

  /// No description provided for @paymentDays.
  ///
  /// In en, this message translates to:
  /// **'Payment days'**
  String get paymentDays;

  /// No description provided for @firstDay.
  ///
  /// In en, this message translates to:
  /// **'First day'**
  String get firstDay;

  /// No description provided for @secondDay.
  ///
  /// In en, this message translates to:
  /// **'Second day'**
  String get secondDay;

  /// No description provided for @lastDay.
  ///
  /// In en, this message translates to:
  /// **'Last day'**
  String get lastDay;

  /// No description provided for @stepOneOfTwo.
  ///
  /// In en, this message translates to:
  /// **'Step 1 of 2'**
  String get stepOneOfTwo;

  /// No description provided for @stepTwoOfTwo.
  ///
  /// In en, this message translates to:
  /// **'Step 2 of 2'**
  String get stepTwoOfTwo;

  /// No description provided for @reminderBeforeDue.
  ///
  /// In en, this message translates to:
  /// **'Get a notification before it’s due.'**
  String get reminderBeforeDue;

  /// No description provided for @accountOptionCashTitle.
  ///
  /// In en, this message translates to:
  /// **'Cash or Bank Account'**
  String get accountOptionCashTitle;

  /// No description provided for @accountOptionCashDescription.
  ///
  /// In en, this message translates to:
  /// **'Your physical cash, digital wallet, or bank account.'**
  String get accountOptionCashDescription;

  /// No description provided for @accountOptionCreditDescription.
  ///
  /// In en, this message translates to:
  /// **'Your credit card.'**
  String get accountOptionCreditDescription;

  /// No description provided for @accountOptionLiabilityDescription.
  ///
  /// In en, this message translates to:
  /// **'Things that you owe.'**
  String get accountOptionLiabilityDescription;

  /// No description provided for @accountOptionLoanDescription.
  ///
  /// In en, this message translates to:
  /// **'Your bank loans.'**
  String get accountOptionLoanDescription;

  /// No description provided for @includeOnBudget.
  ///
  /// In en, this message translates to:
  /// **'Include on budget'**
  String get includeOnBudget;

  /// No description provided for @includeOnBudgetOnDescription.
  ///
  /// In en, this message translates to:
  /// **'Income here goes to your money bag, and its spending counts in your budgets.'**
  String get includeOnBudgetOnDescription;

  /// No description provided for @includeOnBudgetOffDescription.
  ///
  /// In en, this message translates to:
  /// **'Counted in your net worth only, not in your budget.'**
  String get includeOnBudgetOffDescription;

  /// No description provided for @includeOnBudgetLocked.
  ///
  /// In en, this message translates to:
  /// **'Chosen when the account was added. It can’t be changed.'**
  String get includeOnBudgetLocked;

  /// No description provided for @dayCountActual360.
  ///
  /// In en, this message translates to:
  /// **'Interest is calculated on a 360-day year.'**
  String get dayCountActual360;

  /// No description provided for @dayCountActual365.
  ///
  /// In en, this message translates to:
  /// **'Interest is calculated on a 365-day year.'**
  String get dayCountActual365;

  /// No description provided for @dayCountActualActual.
  ///
  /// In en, this message translates to:
  /// **'Interest is calculated on the actual number of days in the year.'**
  String get dayCountActualActual;

  /// No description provided for @editAccount.
  ///
  /// In en, this message translates to:
  /// **'Edit account'**
  String get editAccount;

  /// No description provided for @newAccount.
  ///
  /// In en, this message translates to:
  /// **'New account'**
  String get newAccount;

  /// No description provided for @accountTypeQuestion.
  ///
  /// In en, this message translates to:
  /// **'What kind of account is it?'**
  String get accountTypeQuestion;

  /// No description provided for @accountDetails.
  ///
  /// In en, this message translates to:
  /// **'Account details'**
  String get accountDetails;

  /// No description provided for @accountTypeDetails.
  ///
  /// In en, this message translates to:
  /// **'{type} details'**
  String accountTypeDetails(String type);

  /// No description provided for @accountNameHintCash.
  ///
  /// In en, this message translates to:
  /// **'e.g. Wallet'**
  String get accountNameHintCash;

  /// No description provided for @accountNameHintCredit.
  ///
  /// In en, this message translates to:
  /// **'e.g. BDO Credit Card'**
  String get accountNameHintCredit;

  /// No description provided for @accountNameHintAsset.
  ///
  /// In en, this message translates to:
  /// **'e.g. Retirement Fund'**
  String get accountNameHintAsset;

  /// No description provided for @accountNameHintLiability.
  ///
  /// In en, this message translates to:
  /// **'e.g. Owed to Mom'**
  String get accountNameHintLiability;

  /// No description provided for @accountNameHintLoan.
  ///
  /// In en, this message translates to:
  /// **'e.g. Car Loan'**
  String get accountNameHintLoan;

  /// No description provided for @accountNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter an account name.'**
  String get accountNameRequired;

  /// No description provided for @startingBalanceBorrowed.
  ///
  /// In en, this message translates to:
  /// **'Starting balance (amount borrowed)'**
  String get startingBalanceBorrowed;

  /// No description provided for @startingBalanceOwedHint.
  ///
  /// In en, this message translates to:
  /// **'Amount you owe, e.g. 5,000.00'**
  String get startingBalanceOwedHint;

  /// No description provided for @amountHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 5,000.00'**
  String get amountHint;

  /// No description provided for @earnsInterest.
  ///
  /// In en, this message translates to:
  /// **'Earns interest'**
  String get earnsInterest;

  /// No description provided for @earnsInterestOnDescription.
  ///
  /// In en, this message translates to:
  /// **'Interest is recorded automatically every payout. Turn off to pause it; your interest details are kept.'**
  String get earnsInterestOnDescription;

  /// No description provided for @earnsInterestOffDescription.
  ///
  /// In en, this message translates to:
  /// **'Turn on for savings or checking accounts that pay interest. It’s recorded automatically every payout.'**
  String get earnsInterestOffDescription;

  /// No description provided for @interestRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Interest rate (% per year)'**
  String get interestRateLabel;

  /// No description provided for @withholdingTaxLabel.
  ///
  /// In en, this message translates to:
  /// **'Withholding tax (%)'**
  String get withholdingTaxLabel;

  /// No description provided for @withholdingTaxHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 20'**
  String get withholdingTaxHint;

  /// No description provided for @requiredDailyBalance.
  ///
  /// In en, this message translates to:
  /// **'Required daily balance to earn interest'**
  String get requiredDailyBalance;

  /// No description provided for @requiredDailyBalanceHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 10,000.00 (0 if none)'**
  String get requiredDailyBalanceHint;

  /// No description provided for @dayCountConvention.
  ///
  /// In en, this message translates to:
  /// **'Day count convention'**
  String get dayCountConvention;

  /// No description provided for @payoutCycle.
  ///
  /// In en, this message translates to:
  /// **'Payout cycle'**
  String get payoutCycle;

  /// No description provided for @payoutCycleHint.
  ///
  /// In en, this message translates to:
  /// **'How often interest is paid'**
  String get payoutCycleHint;

  /// No description provided for @payoutCycleRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a payout cycle.'**
  String get payoutCycleRequired;

  /// No description provided for @interestStartsOn.
  ///
  /// In en, this message translates to:
  /// **'Interest starts on'**
  String get interestStartsOn;

  /// No description provided for @interestStartsOnHint.
  ///
  /// In en, this message translates to:
  /// **'Payout periods count from this date'**
  String get interestStartsOnHint;

  /// No description provided for @interestStartRequired.
  ///
  /// In en, this message translates to:
  /// **'Pick the date interest starts.'**
  String get interestStartRequired;

  /// No description provided for @categoriesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load your categories.'**
  String get categoriesLoadFailed;

  /// No description provided for @interestCategory.
  ///
  /// In en, this message translates to:
  /// **'Interest category'**
  String get interestCategory;

  /// No description provided for @interestCategoryNeedsIncome.
  ///
  /// In en, this message translates to:
  /// **'Earned interest is recorded as income. Add an income category first.'**
  String get interestCategoryNeedsIncome;

  /// No description provided for @addIncomeCategory.
  ///
  /// In en, this message translates to:
  /// **'Add income category'**
  String get addIncomeCategory;

  /// No description provided for @interestCategoryMissing.
  ///
  /// In en, this message translates to:
  /// **'Add an income category for earned interest.'**
  String get interestCategoryMissing;

  /// No description provided for @interestCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'Income category for interest'**
  String get interestCategoryHint;

  /// No description provided for @chooseIncomeCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose an income category.'**
  String get chooseIncomeCategory;

  /// No description provided for @creditLimit.
  ///
  /// In en, this message translates to:
  /// **'Credit limit'**
  String get creditLimit;

  /// No description provided for @statementDay.
  ///
  /// In en, this message translates to:
  /// **'Statement day'**
  String get statementDay;

  /// No description provided for @dayOfMonth.
  ///
  /// In en, this message translates to:
  /// **'{day} of the month'**
  String dayOfMonth(String day);

  /// No description provided for @statementDayHint.
  ///
  /// In en, this message translates to:
  /// **'Day your statement is generated'**
  String get statementDayHint;

  /// No description provided for @statementDayRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose the statement day.'**
  String get statementDayRequired;

  /// No description provided for @paymentGracePeriod.
  ///
  /// In en, this message translates to:
  /// **'Payment grace period'**
  String get paymentGracePeriod;

  /// No description provided for @graceDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day after the statement} other{{count} days after the statement}}'**
  String graceDays(int count);

  /// No description provided for @gracePeriodHint.
  ///
  /// In en, this message translates to:
  /// **'Days until payment is due'**
  String get gracePeriodHint;

  /// No description provided for @gracePeriodRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose the grace period.'**
  String get gracePeriodRequired;

  /// No description provided for @reminderCreditDue.
  ///
  /// In en, this message translates to:
  /// **'Get a notification before your credit card bill is due.'**
  String get reminderCreditDue;

  /// No description provided for @dueDateOptional.
  ///
  /// In en, this message translates to:
  /// **'Due date (optional)'**
  String get dueDateOptional;

  /// No description provided for @dueDateHint.
  ///
  /// In en, this message translates to:
  /// **'When it must be paid'**
  String get dueDateHint;

  /// No description provided for @loanStartDate.
  ///
  /// In en, this message translates to:
  /// **'Loan start date'**
  String get loanStartDate;

  /// No description provided for @loanStartDateHint.
  ///
  /// In en, this message translates to:
  /// **'When the loan was released'**
  String get loanStartDateHint;

  /// No description provided for @loanStartRequired.
  ///
  /// In en, this message translates to:
  /// **'Pick the loan’s start date.'**
  String get loanStartRequired;

  /// No description provided for @contractualRate.
  ///
  /// In en, this message translates to:
  /// **'Annual contractual rate (%)'**
  String get contractualRate;

  /// No description provided for @contractualRateHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 12'**
  String get contractualRateHint;

  /// No description provided for @loanTermMonths.
  ///
  /// In en, this message translates to:
  /// **'Loan term (months)'**
  String get loanTermMonths;

  /// No description provided for @loanTermRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the loan term in months.'**
  String get loanTermRequired;

  /// No description provided for @loanTermMin.
  ///
  /// In en, this message translates to:
  /// **'Must be at least one month.'**
  String get loanTermMin;

  /// No description provided for @paymentCycle.
  ///
  /// In en, this message translates to:
  /// **'Payment cycle'**
  String get paymentCycle;

  /// No description provided for @paymentCycleHint.
  ///
  /// In en, this message translates to:
  /// **'How often you pay'**
  String get paymentCycleHint;

  /// No description provided for @paymentCycleRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a payment cycle.'**
  String get paymentCycleRequired;

  /// No description provided for @reminderEachPayment.
  ///
  /// In en, this message translates to:
  /// **'Get a notification before each payment is due.'**
  String get reminderEachPayment;

  /// No description provided for @transferDescription.
  ///
  /// In en, this message translates to:
  /// **'Transfer from {source} to {destination}'**
  String transferDescription(String source, String destination);

  /// No description provided for @accountFallback.
  ///
  /// In en, this message translates to:
  /// **'account'**
  String get accountFallback;

  /// No description provided for @accountsAndCategoriesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load your accounts and categories.'**
  String get accountsAndCategoriesLoadFailed;

  /// No description provided for @editScheduledTransaction.
  ///
  /// In en, this message translates to:
  /// **'Edit scheduled transaction'**
  String get editScheduledTransaction;

  /// No description provided for @editTransaction.
  ///
  /// In en, this message translates to:
  /// **'Edit transaction'**
  String get editTransaction;

  /// No description provided for @newScheduledTransaction.
  ///
  /// In en, this message translates to:
  /// **'New scheduled transaction'**
  String get newScheduledTransaction;

  /// No description provided for @newTransaction.
  ///
  /// In en, this message translates to:
  /// **'New transaction'**
  String get newTransaction;

  /// No description provided for @schedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get schedule;

  /// No description provided for @dateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dateLabel;

  /// No description provided for @timeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get timeLabel;

  /// No description provided for @amountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amountLabel;

  /// No description provided for @noteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptional;

  /// No description provided for @noteHint.
  ///
  /// In en, this message translates to:
  /// **'Add more details'**
  String get noteHint;

  /// No description provided for @reminderBeforePosts.
  ///
  /// In en, this message translates to:
  /// **'Get a notification before it posts.'**
  String get reminderBeforePosts;

  /// No description provided for @postingDays.
  ///
  /// In en, this message translates to:
  /// **'Posting days'**
  String get postingDays;

  /// No description provided for @endsOnOptional.
  ///
  /// In en, this message translates to:
  /// **'Ends on (optional)'**
  String get endsOnOptional;

  /// No description provided for @endsOnHint.
  ///
  /// In en, this message translates to:
  /// **'Repeats until you stop it'**
  String get endsOnHint;

  /// No description provided for @endsOnAfterStart.
  ///
  /// In en, this message translates to:
  /// **'Pick a date on or after the first one.'**
  String get endsOnAfterStart;

  /// No description provided for @accountLabel.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountLabel;

  /// No description provided for @addInflowAccountFirst.
  ///
  /// In en, this message translates to:
  /// **'Add a cash or asset account first.'**
  String get addInflowAccountFirst;

  /// No description provided for @addOutflowAccountFirst.
  ///
  /// In en, this message translates to:
  /// **'Add a cash, credit or asset account first.'**
  String get addOutflowAccountFirst;

  /// No description provided for @descriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get descriptionLabel;

  /// No description provided for @fromLabel.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get fromLabel;

  /// No description provided for @toLabel.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get toLabel;

  /// No description provided for @addAccountFirst.
  ///
  /// In en, this message translates to:
  /// **'Add an account first.'**
  String get addAccountFirst;

  /// No description provided for @addAnotherAccount.
  ///
  /// In en, this message translates to:
  /// **'Add another account to transfer to.'**
  String get addAnotherAccount;

  /// No description provided for @leavingBudgetNeedsCategory.
  ///
  /// In en, this message translates to:
  /// **'Money leaving your budget needs to be categorized.'**
  String get leavingBudgetNeedsCategory;

  /// No description provided for @enteringBudgetNeedsCategory.
  ///
  /// In en, this message translates to:
  /// **'Money entering your budget needs to be categorized.'**
  String get enteringBudgetNeedsCategory;

  /// No description provided for @repeatsCycle.
  ///
  /// In en, this message translates to:
  /// **'Repeats {cycle}'**
  String repeatsCycle(String cycle);

  /// No description provided for @repeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get repeat;

  /// No description provided for @scheduledOnce.
  ///
  /// In en, this message translates to:
  /// **'Scheduled: it’s recorded automatically on {date}.'**
  String scheduledOnce(String date);

  /// No description provided for @scheduledRepeats.
  ///
  /// In en, this message translates to:
  /// **'Repeats {cycle}, starting {date}. Each one is recorded automatically.'**
  String scheduledRepeats(String cycle, String date);

  /// No description provided for @doesntRepeat.
  ///
  /// In en, this message translates to:
  /// **'Doesn’t repeat'**
  String get doesntRepeat;

  /// No description provided for @recordedOnce.
  ///
  /// In en, this message translates to:
  /// **'Recorded once, on the date you picked.'**
  String get recordedOnce;

  /// No description provided for @startingBalanceNoteInflow.
  ///
  /// In en, this message translates to:
  /// **'Starting balance (money you had). Its account and direction can’t be changed.'**
  String get startingBalanceNoteInflow;

  /// No description provided for @startingBalanceNoteOutflow.
  ///
  /// In en, this message translates to:
  /// **'Starting balance (money you owed). Its account and direction can’t be changed.'**
  String get startingBalanceNoteOutflow;

  /// No description provided for @addAccount.
  ///
  /// In en, this message translates to:
  /// **'Add account'**
  String get addAccount;

  /// No description provided for @pickAnAccount.
  ///
  /// In en, this message translates to:
  /// **'Pick an account.'**
  String get pickAnAccount;

  /// No description provided for @closedSuffix.
  ///
  /// In en, this message translates to:
  /// **'{name} · Closed'**
  String closedSuffix(String name);

  /// No description provided for @hiddenSuffix.
  ///
  /// In en, this message translates to:
  /// **'{name} · Hidden'**
  String hiddenSuffix(String name);

  /// No description provided for @selectHint.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get selectHint;

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryLabel;

  /// No description provided for @addIncomeCategoryFirst.
  ///
  /// In en, this message translates to:
  /// **'Add an income category first.'**
  String get addIncomeCategoryFirst;

  /// No description provided for @addExpenseCategoryFirst.
  ///
  /// In en, this message translates to:
  /// **'Add an expense category first.'**
  String get addExpenseCategoryFirst;

  /// No description provided for @addCategory.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get addCategory;

  /// No description provided for @pickACategory.
  ///
  /// In en, this message translates to:
  /// **'Pick a category.'**
  String get pickACategory;

  /// No description provided for @pickIncomeCategory.
  ///
  /// In en, this message translates to:
  /// **'Pick an income category.'**
  String get pickIncomeCategory;

  /// No description provided for @pickExpenseCategory.
  ///
  /// In en, this message translates to:
  /// **'Pick an expense category.'**
  String get pickExpenseCategory;

  /// No description provided for @kindAsset.
  ///
  /// In en, this message translates to:
  /// **'Asset'**
  String get kindAsset;

  /// No description provided for @kindBankAccount.
  ///
  /// In en, this message translates to:
  /// **'Bank Account'**
  String get kindBankAccount;

  /// No description provided for @kindCashOnHand.
  ///
  /// In en, this message translates to:
  /// **'Cash on hand'**
  String get kindCashOnHand;

  /// No description provided for @kindEWallet.
  ///
  /// In en, this message translates to:
  /// **'E-Wallet'**
  String get kindEWallet;

  /// No description provided for @kindCreditCard.
  ///
  /// In en, this message translates to:
  /// **'Credit card'**
  String get kindCreditCard;

  /// No description provided for @kindLiability.
  ///
  /// In en, this message translates to:
  /// **'Liability'**
  String get kindLiability;

  /// No description provided for @kindLoan.
  ///
  /// In en, this message translates to:
  /// **'Loan'**
  String get kindLoan;

  /// No description provided for @outstandingBalance.
  ///
  /// In en, this message translates to:
  /// **'Outstanding balance'**
  String get outstandingBalance;

  /// No description provided for @currentBalance.
  ///
  /// In en, this message translates to:
  /// **'Current balance'**
  String get currentBalance;

  /// No description provided for @percentUsed.
  ///
  /// In en, this message translates to:
  /// **'{percent}% used'**
  String percentUsed(String percent);

  /// No description provided for @amountRemaining.
  ///
  /// In en, this message translates to:
  /// **'{amount} remaining'**
  String amountRemaining(String amount);

  /// No description provided for @netWorth.
  ///
  /// In en, this message translates to:
  /// **'Net Worth'**
  String get netWorth;

  /// No description provided for @assets.
  ///
  /// In en, this message translates to:
  /// **'Assets'**
  String get assets;

  /// No description provided for @liabilities.
  ///
  /// In en, this message translates to:
  /// **'Liabilities'**
  String get liabilities;

  /// No description provided for @netWorthLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load your net worth.'**
  String get netWorthLoadFailed;

  /// No description provided for @accountsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load your accounts.'**
  String get accountsLoadFailed;

  /// No description provided for @noAccountsYet.
  ///
  /// In en, this message translates to:
  /// **'No accounts yet'**
  String get noAccountsYet;

  /// No description provided for @noAccountsMessage.
  ///
  /// In en, this message translates to:
  /// **'Tap “Add account” to add your cash, cards, assets or debts.'**
  String get noAccountsMessage;

  /// No description provided for @onBudget.
  ///
  /// In en, this message translates to:
  /// **'On-budget'**
  String get onBudget;

  /// No description provided for @excludedOnBudget.
  ///
  /// In en, this message translates to:
  /// **'Excluded on budget'**
  String get excludedOnBudget;

  /// No description provided for @closedSection.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get closedSection;

  /// No description provided for @closeAccount.
  ///
  /// In en, this message translates to:
  /// **'Close account'**
  String get closeAccount;

  /// No description provided for @reopenAccount.
  ///
  /// In en, this message translates to:
  /// **'Reopen account'**
  String get reopenAccount;

  /// No description provided for @closeAccountBody.
  ///
  /// In en, this message translates to:
  /// **'Closed accounts stop appearing in forms. Their transactions are kept, and you can reopen the account later.'**
  String get closeAccountBody;

  /// No description provided for @reopenAccountBody.
  ///
  /// In en, this message translates to:
  /// **'The account will appear in forms again.'**
  String get reopenAccountBody;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @reopen.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get reopen;

  /// No description provided for @accountClosed.
  ///
  /// In en, this message translates to:
  /// **'Account closed.'**
  String get accountClosed;

  /// No description provided for @accountReopened.
  ///
  /// In en, this message translates to:
  /// **'Account reopened.'**
  String get accountReopened;

  /// No description provided for @deleteAccountRecordTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccountRecordTitle;

  /// No description provided for @deleteAccountRecordBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this account? This can’t be undone.'**
  String get deleteAccountRecordBody;

  /// No description provided for @accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Account deleted.'**
  String get accountDeleted;

  /// No description provided for @cantDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Can’t delete account'**
  String get cantDeleteAccount;

  /// No description provided for @cantDeleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'{reason} You can close the account instead to hide it from forms.'**
  String cantDeleteAccountBody(String reason);

  /// No description provided for @tabTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get tabTransactions;

  /// No description provided for @tabAmortization.
  ///
  /// In en, this message translates to:
  /// **'Amortization'**
  String get tabAmortization;

  /// No description provided for @importLabel.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importLabel;

  /// No description provided for @importTooltip.
  ///
  /// In en, this message translates to:
  /// **'Import bank statement (CSV or PDF)'**
  String get importTooltip;

  /// No description provided for @moreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get moreActions;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @sortTransactions.
  ///
  /// In en, this message translates to:
  /// **'Sort transactions'**
  String get sortTransactions;

  /// No description provided for @ascending.
  ///
  /// In en, this message translates to:
  /// **'Ascending'**
  String get ascending;

  /// No description provided for @descending.
  ///
  /// In en, this message translates to:
  /// **'Descending'**
  String get descending;

  /// No description provided for @sort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sort;

  /// No description provided for @transactionsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load transactions.'**
  String get transactionsLoadFailed;

  /// No description provided for @noTransactionsYet.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get noTransactionsYet;

  /// No description provided for @accountTransactionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Transactions posted to this account will show up here.'**
  String get accountTransactionsEmpty;

  /// No description provided for @transactionWord.
  ///
  /// In en, this message translates to:
  /// **'Transaction'**
  String get transactionWord;

  /// No description provided for @scheduleLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load the schedule.'**
  String get scheduleLoadFailed;

  /// No description provided for @noPaymentSchedule.
  ///
  /// In en, this message translates to:
  /// **'No payment schedule'**
  String get noPaymentSchedule;

  /// No description provided for @payments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get payments;

  /// No description provided for @paymentsProgress.
  ///
  /// In en, this message translates to:
  /// **'{paid} of {total} payments made · {amount} paid'**
  String paymentsProgress(String paid, String total, String amount);

  /// No description provided for @paymentNumber.
  ///
  /// In en, this message translates to:
  /// **'Payment {number}'**
  String paymentNumber(String number);

  /// No description provided for @paymentNumberPaid.
  ///
  /// In en, this message translates to:
  /// **'Payment {number} · Paid'**
  String paymentNumberPaid(String number);

  /// No description provided for @goalVariableDescription.
  ///
  /// In en, this message translates to:
  /// **'The contribution amount is varied and inconsistent.'**
  String get goalVariableDescription;

  /// No description provided for @goalFixedDescription.
  ///
  /// In en, this message translates to:
  /// **'The contribution amount is fixed with a consistent schedule.'**
  String get goalFixedDescription;

  /// No description provided for @editGoal.
  ///
  /// In en, this message translates to:
  /// **'Edit goal'**
  String get editGoal;

  /// No description provided for @newGoal.
  ///
  /// In en, this message translates to:
  /// **'New goal'**
  String get newGoal;

  /// No description provided for @goalTypeQuestion.
  ///
  /// In en, this message translates to:
  /// **'What kind of goal is it?'**
  String get goalTypeQuestion;

  /// No description provided for @goalTypeGoal.
  ///
  /// In en, this message translates to:
  /// **'{type} goal'**
  String goalTypeGoal(String type);

  /// No description provided for @goalDetails.
  ///
  /// In en, this message translates to:
  /// **'Goal details'**
  String get goalDetails;

  /// No description provided for @goalTypeGoalDetails.
  ///
  /// In en, this message translates to:
  /// **'{type} goal details'**
  String goalTypeGoalDetails(String type);

  /// No description provided for @goalNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Emergency Fund'**
  String get goalNameHint;

  /// No description provided for @goalNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a goal name.'**
  String get goalNameRequired;

  /// No description provided for @targetAmount.
  ///
  /// In en, this message translates to:
  /// **'Target amount'**
  String get targetAmount;

  /// No description provided for @targetAmountRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the target amount.'**
  String get targetAmountRequired;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get startDate;

  /// No description provided for @startDateHint.
  ///
  /// In en, this message translates to:
  /// **'When contributions start'**
  String get startDateHint;

  /// No description provided for @startDateRequired.
  ///
  /// In en, this message translates to:
  /// **'Pick when contributions start.'**
  String get startDateRequired;

  /// No description provided for @goalTermMonths.
  ///
  /// In en, this message translates to:
  /// **'Goal term (months)'**
  String get goalTermMonths;

  /// No description provided for @goalTermRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the goal term in months.'**
  String get goalTermRequired;

  /// No description provided for @contributionPeriod.
  ///
  /// In en, this message translates to:
  /// **'Contribution period'**
  String get contributionPeriod;

  /// No description provided for @contributionPeriodHint.
  ///
  /// In en, this message translates to:
  /// **'How often you contribute'**
  String get contributionPeriodHint;

  /// No description provided for @contributionPeriodRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a contribution period.'**
  String get contributionPeriodRequired;

  /// No description provided for @contributionDays.
  ///
  /// In en, this message translates to:
  /// **'Contribution days'**
  String get contributionDays;

  /// No description provided for @reminderEachContribution.
  ///
  /// In en, this message translates to:
  /// **'Get a notification before each contribution is due.'**
  String get reminderEachContribution;

  /// No description provided for @goalLabel.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get goalLabel;

  /// No description provided for @errorGoalNotFound.
  ///
  /// In en, this message translates to:
  /// **'This goal doesn’t exist anymore.'**
  String get errorGoalNotFound;

  /// No description provided for @goalNoFunds.
  ///
  /// In en, this message translates to:
  /// **'This goal has no funds to move.'**
  String get goalNoFunds;

  /// No description provided for @fundsMoved.
  ///
  /// In en, this message translates to:
  /// **'Funds moved.'**
  String get fundsMoved;

  /// No description provided for @goalMarkedAchieved.
  ///
  /// In en, this message translates to:
  /// **'Goal marked as achieved.'**
  String get goalMarkedAchieved;

  /// No description provided for @goalMarkedNotAchieved.
  ///
  /// In en, this message translates to:
  /// **'Goal marked as not achieved.'**
  String get goalMarkedNotAchieved;

  /// No description provided for @deleteGoal.
  ///
  /// In en, this message translates to:
  /// **'Delete goal'**
  String get deleteGoal;

  /// No description provided for @deleteGoalWithFunds.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”? Its {amount} in funds goes back to the money bag.'**
  String deleteGoalWithFunds(String name, String amount);

  /// No description provided for @deleteGoalBody.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”?'**
  String deleteGoalBody(String name);

  /// No description provided for @goalDeleted.
  ///
  /// In en, this message translates to:
  /// **'Goal deleted.'**
  String get goalDeleted;

  /// No description provided for @achieved.
  ///
  /// In en, this message translates to:
  /// **'Achieved'**
  String get achieved;

  /// No description provided for @totalFunded.
  ///
  /// In en, this message translates to:
  /// **'Total funded'**
  String get totalFunded;

  /// No description provided for @leftToReachGoal.
  ///
  /// In en, this message translates to:
  /// **'Left to reach goal'**
  String get leftToReachGoal;

  /// No description provided for @moveFunds.
  ///
  /// In en, this message translates to:
  /// **'Move funds'**
  String get moveFunds;

  /// No description provided for @markAchieved.
  ///
  /// In en, this message translates to:
  /// **'Mark achieved'**
  String get markAchieved;

  /// No description provided for @markAsNotAchieved.
  ///
  /// In en, this message translates to:
  /// **'Mark as not achieved'**
  String get markAsNotAchieved;

  /// No description provided for @markAsAchieved.
  ///
  /// In en, this message translates to:
  /// **'Mark as achieved'**
  String get markAsAchieved;

  /// No description provided for @contributionSchedule.
  ///
  /// In en, this message translates to:
  /// **'Contribution schedule'**
  String get contributionSchedule;

  /// No description provided for @contributionProgress.
  ///
  /// In en, this message translates to:
  /// **'{funded} of {total} contributions funded · {amount} per {period} period'**
  String contributionProgress(
    String funded,
    String total,
    String amount,
    String period,
  );

  /// No description provided for @contributionNumber.
  ///
  /// In en, this message translates to:
  /// **'Contribution {number}'**
  String contributionNumber(String number);

  /// No description provided for @contributionNumberFunded.
  ///
  /// In en, this message translates to:
  /// **'Contribution {number} · Funded'**
  String contributionNumberFunded(String number);

  /// No description provided for @timeMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute} other{{count} minutes}}'**
  String timeMinutes(int count);

  /// No description provided for @timeHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour} other{{count} hours}}'**
  String timeHours(int count);

  /// No description provided for @timeDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String timeDays(int count);

  /// No description provided for @timeWeeks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 week} other{{count} weeks}}'**
  String timeWeeks(int count);

  /// No description provided for @timeMonths.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month} other{{count} months}}'**
  String timeMonths(int count);

  /// No description provided for @timeYears.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 year} other{{count} years}}'**
  String timeYears(int count);

  /// No description provided for @timeLeft.
  ///
  /// In en, this message translates to:
  /// **'{time} left'**
  String timeLeft(String time);

  /// No description provided for @dueNow.
  ///
  /// In en, this message translates to:
  /// **'Due now'**
  String get dueNow;

  /// No description provided for @scheduledTransaction.
  ///
  /// In en, this message translates to:
  /// **'Scheduled transaction'**
  String get scheduledTransaction;

  /// No description provided for @scheduledFinishedOrMissing.
  ///
  /// In en, this message translates to:
  /// **'This scheduled transaction has finished or doesn’t exist anymore.'**
  String get scheduledFinishedOrMissing;

  /// No description provided for @scheduledMissing.
  ///
  /// In en, this message translates to:
  /// **'This scheduled transaction doesn’t exist anymore.'**
  String get scheduledMissing;

  /// No description provided for @deleteScheduledTransaction.
  ///
  /// In en, this message translates to:
  /// **'Delete scheduled transaction'**
  String get deleteScheduledTransaction;

  /// No description provided for @deleteScheduledBody.
  ///
  /// In en, this message translates to:
  /// **'It won’t post again. Transactions it already recorded are kept.'**
  String get deleteScheduledBody;

  /// No description provided for @editEarnedInterestOn.
  ///
  /// In en, this message translates to:
  /// **'Edit earned interest on {account}'**
  String editEarnedInterestOn(String account);

  /// No description provided for @earnedInterest.
  ///
  /// In en, this message translates to:
  /// **'Earned interest'**
  String get earnedInterest;

  /// No description provided for @oneTime.
  ///
  /// In en, this message translates to:
  /// **'One-time'**
  String get oneTime;

  /// No description provided for @paidCycle.
  ///
  /// In en, this message translates to:
  /// **'Paid {cycle}'**
  String paidCycle(String cycle);

  /// No description provided for @paidFrom.
  ///
  /// In en, this message translates to:
  /// **'Paid from'**
  String get paidFrom;

  /// No description provided for @paidTo.
  ///
  /// In en, this message translates to:
  /// **'Paid to'**
  String get paidTo;

  /// No description provided for @dueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get dueDate;

  /// No description provided for @postsAt.
  ///
  /// In en, this message translates to:
  /// **'Posts at'**
  String get postsAt;

  /// No description provided for @firstDate.
  ///
  /// In en, this message translates to:
  /// **'First date'**
  String get firstDate;

  /// No description provided for @ends.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get ends;

  /// No description provided for @never.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get never;

  /// No description provided for @paidBy.
  ///
  /// In en, this message translates to:
  /// **'Paid by'**
  String get paidBy;

  /// No description provided for @interest.
  ///
  /// In en, this message translates to:
  /// **'Interest'**
  String get interest;

  /// No description provided for @period.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get period;

  /// No description provided for @rate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get rate;

  /// No description provided for @ratePerYear.
  ///
  /// In en, this message translates to:
  /// **'{rate}% a year'**
  String ratePerYear(String rate);

  /// No description provided for @dayCount.
  ///
  /// In en, this message translates to:
  /// **'Day count'**
  String get dayCount;

  /// No description provided for @grossInterest.
  ///
  /// In en, this message translates to:
  /// **'Gross interest'**
  String get grossInterest;

  /// No description provided for @estimatedFromBalance.
  ///
  /// In en, this message translates to:
  /// **'Estimated from the current balance'**
  String get estimatedFromBalance;

  /// No description provided for @withholdingTax.
  ///
  /// In en, this message translates to:
  /// **'Withholding tax'**
  String get withholdingTax;

  /// No description provided for @interestStatement.
  ///
  /// In en, this message translates to:
  /// **'INTEREST STATEMENT'**
  String get interestStatement;

  /// No description provided for @scheduledTransactionCaps.
  ///
  /// In en, this message translates to:
  /// **'SCHEDULED TRANSACTION'**
  String get scheduledTransactionCaps;

  /// No description provided for @descriptionCaps.
  ///
  /// In en, this message translates to:
  /// **'DESCRIPTION'**
  String get descriptionCaps;

  /// No description provided for @amountCaps.
  ///
  /// In en, this message translates to:
  /// **'AMOUNT'**
  String get amountCaps;

  /// No description provided for @netInterest.
  ///
  /// In en, this message translates to:
  /// **'Net interest'**
  String get netInterest;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @inTime.
  ///
  /// In en, this message translates to:
  /// **'in {time}'**
  String inTime(String time);

  /// No description provided for @shortly.
  ///
  /// In en, this message translates to:
  /// **'shortly'**
  String get shortly;

  /// No description provided for @creditedAutomatically.
  ///
  /// In en, this message translates to:
  /// **'Credited automatically {when}. The final amount is calculated on the due date.'**
  String creditedAutomatically(String when);

  /// No description provided for @recordedAutomatically.
  ///
  /// In en, this message translates to:
  /// **'Recorded automatically {when}.'**
  String recordedAutomatically(String when);

  /// No description provided for @estimatedSuffix.
  ///
  /// In en, this message translates to:
  /// **'{label} · Estimated'**
  String estimatedSuffix(String label);

  /// No description provided for @transaction.
  ///
  /// In en, this message translates to:
  /// **'Transaction'**
  String get transaction;

  /// No description provided for @deleteTransfer.
  ///
  /// In en, this message translates to:
  /// **'Delete transfer'**
  String get deleteTransfer;

  /// No description provided for @deleteTransaction.
  ///
  /// In en, this message translates to:
  /// **'Delete transaction'**
  String get deleteTransaction;

  /// No description provided for @deleteTransferBody.
  ///
  /// In en, this message translates to:
  /// **'Both sides of this transfer will be deleted and the balances of both accounts updated. This can’t be undone.'**
  String get deleteTransferBody;

  /// No description provided for @deleteTransactionBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this transaction? This can’t be undone.'**
  String get deleteTransactionBody;

  /// No description provided for @transferDeleted.
  ///
  /// In en, this message translates to:
  /// **'Transfer deleted.'**
  String get transferDeleted;

  /// No description provided for @transactionDeleted.
  ///
  /// In en, this message translates to:
  /// **'Transaction deleted.'**
  String get transactionDeleted;

  /// No description provided for @editTransfer.
  ///
  /// In en, this message translates to:
  /// **'Edit transfer'**
  String get editTransfer;

  /// No description provided for @recordedBy.
  ///
  /// In en, this message translates to:
  /// **'Recorded by'**
  String get recordedBy;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @reference.
  ///
  /// In en, this message translates to:
  /// **'Ref. {id}'**
  String reference(String id);

  /// No description provided for @scheduledTransactions.
  ///
  /// In en, this message translates to:
  /// **'Scheduled transactions'**
  String get scheduledTransactions;

  /// No description provided for @estimatedCycle.
  ///
  /// In en, this message translates to:
  /// **'{cycle} · Estimated'**
  String estimatedCycle(String cycle);

  /// No description provided for @scheduledLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load your scheduled transactions.'**
  String get scheduledLoadFailed;

  /// No description provided for @nothingScheduled.
  ///
  /// In en, this message translates to:
  /// **'Nothing scheduled'**
  String get nothingScheduled;

  /// No description provided for @nothingScheduledBody.
  ///
  /// In en, this message translates to:
  /// **'Pick a future date or a repeat cycle when you add a transaction, and it will show here.'**
  String get nothingScheduledBody;

  /// No description provided for @budget.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get budget;

  /// No description provided for @budgetCategoryMissing.
  ///
  /// In en, this message translates to:
  /// **'This budget’s category doesn’t exist anymore.'**
  String get budgetCategoryMissing;

  /// No description provided for @budgetNoFundsToMove.
  ///
  /// In en, this message translates to:
  /// **'This budget has no funds this month to move.'**
  String get budgetNoFundsToMove;

  /// No description provided for @hideCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Hide category?'**
  String get hideCategoryTitle;

  /// No description provided for @hideCategoryBody.
  ///
  /// In en, this message translates to:
  /// **'It will disappear from Budgets, but its transactions are kept. To bring it back, tap the eye icon on the Categories page.'**
  String get hideCategoryBody;

  /// No description provided for @hide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get hide;

  /// No description provided for @categoryHiddenSnack.
  ///
  /// In en, this message translates to:
  /// **'Category hidden. Unhide it with the eye icon in Categories.'**
  String get categoryHiddenSnack;

  /// No description provided for @categoryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Category deleted.'**
  String get categoryDeleted;

  /// No description provided for @budgetMonthSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Budget · {month}'**
  String budgetMonthSubtitle(String month);

  /// No description provided for @fundedThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Funded this month'**
  String get fundedThisMonth;

  /// No description provided for @spent.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get spent;

  /// No description provided for @hideCategory.
  ///
  /// In en, this message translates to:
  /// **'Hide category'**
  String get hideCategory;

  /// No description provided for @editCategory.
  ///
  /// In en, this message translates to:
  /// **'Edit category'**
  String get editCategory;

  /// No description provided for @deleteCategory.
  ///
  /// In en, this message translates to:
  /// **'Delete category'**
  String get deleteCategory;

  /// No description provided for @transactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get transactions;

  /// No description provided for @noTransactions.
  ///
  /// In en, this message translates to:
  /// **'No transactions'**
  String get noTransactions;

  /// No description provided for @nothingSpentIn.
  ///
  /// In en, this message translates to:
  /// **'Nothing was spent in this category in {month}.'**
  String nothingSpentIn(String month);

  /// No description provided for @releaseToMoneyBag.
  ///
  /// In en, this message translates to:
  /// **'Release to money bag'**
  String get releaseToMoneyBag;

  /// No description provided for @moneyBag.
  ///
  /// In en, this message translates to:
  /// **'Money bag'**
  String get moneyBag;

  /// No description provided for @onlyInMoneyBag.
  ///
  /// In en, this message translates to:
  /// **'Only {amount} is in the money bag.'**
  String onlyInMoneyBag(String amount);

  /// No description provided for @onlyCanBeMoved.
  ///
  /// In en, this message translates to:
  /// **'Only {amount} can be moved.'**
  String onlyCanBeMoved(String amount);

  /// No description provided for @fundBudgetOrGoal.
  ///
  /// In en, this message translates to:
  /// **'Fund a budget or goal'**
  String get fundBudgetOrGoal;

  /// No description provided for @moneyBagAvailable.
  ///
  /// In en, this message translates to:
  /// **'{amount} in the money bag · budgets are funded for {month}'**
  String moneyBagAvailable(String amount, String month);

  /// No description provided for @availableToMove.
  ///
  /// In en, this message translates to:
  /// **'{amount} available to move'**
  String availableToMove(String amount);

  /// No description provided for @moveTo.
  ///
  /// In en, this message translates to:
  /// **'Move to'**
  String get moveTo;

  /// No description provided for @chooseDestination.
  ///
  /// In en, this message translates to:
  /// **'Choose where the money goes.'**
  String get chooseDestination;

  /// No description provided for @noBudgetsOrGoals.
  ///
  /// In en, this message translates to:
  /// **'No budgets or goals yet'**
  String get noBudgetsOrGoals;

  /// No description provided for @chooseBudgetOrGoal.
  ///
  /// In en, this message translates to:
  /// **'Choose a budget or goal'**
  String get chooseBudgetOrGoal;

  /// No description provided for @fund.
  ///
  /// In en, this message translates to:
  /// **'Fund'**
  String get fund;

  /// No description provided for @move.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get move;

  /// No description provided for @noMatchingTransactions.
  ///
  /// In en, this message translates to:
  /// **'No matching transactions'**
  String get noMatchingTransactions;

  /// No description provided for @noMatchingTransactionsBody.
  ///
  /// In en, this message translates to:
  /// **'Try changing or clearing your filters.'**
  String get noMatchingTransactionsBody;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @filterTransactions.
  ///
  /// In en, this message translates to:
  /// **'Filter transactions'**
  String get filterTransactions;

  /// No description provided for @filter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filter;

  /// No description provided for @filterCount.
  ///
  /// In en, this message translates to:
  /// **'Filter ({count})'**
  String filterCount(String count);

  /// No description provided for @removeFilter.
  ///
  /// In en, this message translates to:
  /// **'Remove filter'**
  String get removeFilter;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearAll;

  /// No description provided for @yourTransactionsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load your transactions.'**
  String get yourTransactionsLoadFailed;

  /// No description provided for @typeLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get typeLabel;

  /// No description provided for @allTypes.
  ///
  /// In en, this message translates to:
  /// **'All types'**
  String get allTypes;

  /// No description provided for @allAccounts.
  ///
  /// In en, this message translates to:
  /// **'All accounts'**
  String get allAccounts;

  /// No description provided for @accountClosedSuffix.
  ///
  /// In en, this message translates to:
  /// **'{name} · Closed'**
  String accountClosedSuffix(String name);

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get allCategories;

  /// No description provided for @dateRange.
  ///
  /// In en, this message translates to:
  /// **'Date range'**
  String get dateRange;

  /// No description provided for @anyDate.
  ///
  /// In en, this message translates to:
  /// **'Any date'**
  String get anyDate;

  /// No description provided for @clearDates.
  ///
  /// In en, this message translates to:
  /// **'Clear dates'**
  String get clearDates;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @budgetFundingLine.
  ///
  /// In en, this message translates to:
  /// **'{funded} funded {sign} {carry} from last month'**
  String budgetFundingLine(String funded, String sign, String carry);

  /// No description provided for @overspent.
  ///
  /// In en, this message translates to:
  /// **'Overspent'**
  String get overspent;

  /// No description provided for @left.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get left;

  /// No description provided for @overdraft.
  ///
  /// In en, this message translates to:
  /// **'Overdraft'**
  String get overdraft;

  /// No description provided for @rolledOver.
  ///
  /// In en, this message translates to:
  /// **'Rolled over'**
  String get rolledOver;

  /// No description provided for @targetAmountLine.
  ///
  /// In en, this message translates to:
  /// **'{amount} target amount'**
  String targetAmountLine(String amount);

  /// No description provided for @achievedSuffix.
  ///
  /// In en, this message translates to:
  /// **'{text} · Achieved'**
  String achievedSuffix(String text);

  /// No description provided for @moneyBagTitle.
  ///
  /// In en, this message translates to:
  /// **'Money Bag'**
  String get moneyBagTitle;

  /// No description provided for @loadFailedTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load. Try again'**
  String get loadFailedTryAgain;

  /// No description provided for @fundsAssigned.
  ///
  /// In en, this message translates to:
  /// **'Funds assigned.'**
  String get fundsAssigned;

  /// No description provided for @budgets.
  ///
  /// In en, this message translates to:
  /// **'Budgets'**
  String get budgets;

  /// No description provided for @goals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get goals;

  /// No description provided for @budgetsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load your budgets.'**
  String get budgetsLoadFailed;

  /// No description provided for @noBudgetsYet.
  ///
  /// In en, this message translates to:
  /// **'No budgets yet'**
  String get noBudgetsYet;

  /// No description provided for @noBudgetsYetBody.
  ///
  /// In en, this message translates to:
  /// **'Tap “Add budget” to set aside money for an expense category. A budget carries over to the months after.'**
  String get noBudgetsYetBody;

  /// No description provided for @addGoal.
  ///
  /// In en, this message translates to:
  /// **'Add goal'**
  String get addGoal;

  /// No description provided for @goalsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load your goals.'**
  String get goalsLoadFailed;

  /// No description provided for @noGoalsYet.
  ///
  /// In en, this message translates to:
  /// **'No goals yet'**
  String get noGoalsYet;

  /// No description provided for @noGoalsYetBody.
  ///
  /// In en, this message translates to:
  /// **'Tap “Add goal” to start saving for something.'**
  String get noGoalsYetBody;

  /// No description provided for @noTransactionsYetBody.
  ///
  /// In en, this message translates to:
  /// **'Tap + to record money coming in, going out, or moving between your accounts.'**
  String get noTransactionsYetBody;

  /// No description provided for @fundedLabel.
  ///
  /// In en, this message translates to:
  /// **'Funded'**
  String get fundedLabel;

  /// No description provided for @income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get income;

  /// No description provided for @expense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get expense;

  /// No description provided for @noIncomeOrExpenses.
  ///
  /// In en, this message translates to:
  /// **'No income or expenses yet.'**
  String get noIncomeOrExpenses;

  /// No description provided for @incomeExpenseLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load your incomes and expenses.'**
  String get incomeExpenseLoadFailed;

  /// No description provided for @incomesVsExpenses.
  ///
  /// In en, this message translates to:
  /// **'Incomes vs Expenses'**
  String get incomesVsExpenses;

  /// No description provided for @noSpendingPeriod.
  ///
  /// In en, this message translates to:
  /// **'No spending {period}.'**
  String noSpendingPeriod(String period);

  /// No description provided for @noSpendingPeriodYet.
  ///
  /// In en, this message translates to:
  /// **'No spending {period} yet.'**
  String noSpendingPeriodYet(String period);

  /// No description provided for @periodThisWeek.
  ///
  /// In en, this message translates to:
  /// **'this week'**
  String get periodThisWeek;

  /// No description provided for @periodThisMonth.
  ///
  /// In en, this message translates to:
  /// **'this month'**
  String get periodThisMonth;

  /// No description provided for @periodThisYear.
  ///
  /// In en, this message translates to:
  /// **'this year'**
  String get periodThisYear;

  /// No description provided for @spendingLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load your spending.'**
  String get spendingLoadFailed;

  /// No description provided for @mostSpentCategories.
  ///
  /// In en, this message translates to:
  /// **'Most Spent Categories'**
  String get mostSpentCategories;

  /// No description provided for @budgetSeries.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get budgetSeries;

  /// No description provided for @actual.
  ///
  /// In en, this message translates to:
  /// **'Actual'**
  String get actual;

  /// No description provided for @addExpenseCategoryToCompare.
  ///
  /// In en, this message translates to:
  /// **'Add an expense category to compare budgets with spending.'**
  String get addExpenseCategoryToCompare;

  /// No description provided for @nothingFundedOrSpent.
  ///
  /// In en, this message translates to:
  /// **'Nothing funded or spent this month.'**
  String get nothingFundedOrSpent;

  /// No description provided for @budgetsVsActuals.
  ///
  /// In en, this message translates to:
  /// **'Budgets vs Actuals'**
  String get budgetsVsActuals;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @shareOfSpending.
  ///
  /// In en, this message translates to:
  /// **'{percent} of spending'**
  String shareOfSpending(String percent);

  /// No description provided for @totalSpentAmount.
  ///
  /// In en, this message translates to:
  /// **'Total spent {amount}'**
  String totalSpentAmount(String amount);

  /// No description provided for @noSpending.
  ///
  /// In en, this message translates to:
  /// **'No spending'**
  String get noSpending;

  /// No description provided for @totalSpent.
  ///
  /// In en, this message translates to:
  /// **'Total spent'**
  String get totalSpent;

  /// No description provided for @deleteCategoryNamed.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”?'**
  String deleteCategoryNamed(String name);

  /// No description provided for @deleteCategoryNamedFunds.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”? Any funds in its budget go back to the money bag.'**
  String deleteCategoryNamedFunds(String name);

  /// No description provided for @transactionCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 transaction} other{{count} transactions}}'**
  String transactionCount(int count);

  /// No description provided for @newCategory.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get newCategory;

  /// No description provided for @categoryNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Groceries'**
  String get categoryNameHint;

  /// No description provided for @enterCategoryName.
  ///
  /// In en, this message translates to:
  /// **'Enter a category name.'**
  String get enterCategoryName;

  /// No description provided for @chooseAnIconError.
  ///
  /// In en, this message translates to:
  /// **'Choose an icon.'**
  String get chooseAnIconError;

  /// No description provided for @categoryMissing.
  ///
  /// In en, this message translates to:
  /// **'This category doesn’t exist anymore.'**
  String get categoryMissing;

  /// No description provided for @noCategoriesOfType.
  ///
  /// In en, this message translates to:
  /// **'No {type} categories'**
  String noCategoriesOfType(String type);

  /// No description provided for @tapPlusToAdd.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add one.'**
  String get tapPlusToAdd;

  /// No description provided for @showCategory.
  ///
  /// In en, this message translates to:
  /// **'Show category'**
  String get showCategory;

  /// No description provided for @deleteCategoryConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this category?'**
  String get deleteCategoryConfirm;

  /// No description provided for @cannotDeleteCategory.
  ///
  /// In en, this message translates to:
  /// **'Can’t delete category'**
  String get cannotDeleteCategory;

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @chooseIcon.
  ///
  /// In en, this message translates to:
  /// **'Choose icon'**
  String get chooseIcon;

  /// No description provided for @voiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Voice search isn’t available. Allow Fundsy to use the microphone and try again.'**
  String get voiceUnavailable;

  /// No description provided for @voiceStopped.
  ///
  /// In en, this message translates to:
  /// **'Voice search stopped. Try again.'**
  String get voiceStopped;

  /// No description provided for @voiceNoMatch.
  ///
  /// In en, this message translates to:
  /// **'Didn’t catch that. Tap the microphone and try again.'**
  String get voiceNoMatch;

  /// No description provided for @voiceAllowMic.
  ///
  /// In en, this message translates to:
  /// **'Allow microphone access for Fundsy to search by voice.'**
  String get voiceAllowMic;

  /// No description provided for @voiceNeedsConnection.
  ///
  /// In en, this message translates to:
  /// **'Voice search needs an internet connection.'**
  String get voiceNeedsConnection;

  /// No description provided for @listeningEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Listening…'**
  String get listeningEllipsis;

  /// No description provided for @searchFundsy.
  ///
  /// In en, this message translates to:
  /// **'Search Fundsy'**
  String get searchFundsy;

  /// No description provided for @stopListening.
  ///
  /// In en, this message translates to:
  /// **'Stop listening'**
  String get stopListening;

  /// No description provided for @searchByVoice.
  ///
  /// In en, this message translates to:
  /// **'Search by voice'**
  String get searchByVoice;

  /// No description provided for @searchLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load your data to search.'**
  String get searchLoadFailed;

  /// No description provided for @searchListeningHint.
  ///
  /// In en, this message translates to:
  /// **'Listening… say a name, a description, an amount or a date.'**
  String get searchListeningHint;

  /// No description provided for @searchIdleHint.
  ///
  /// In en, this message translates to:
  /// **'Search accounts, categories, goals and transactions by name, description, note, amount or date.'**
  String get searchIdleHint;

  /// No description provided for @noMatchesYet.
  ///
  /// In en, this message translates to:
  /// **'No matches yet.'**
  String get noMatchesYet;

  /// No description provided for @noResultsFor.
  ///
  /// In en, this message translates to:
  /// **'No results for “{query}”.'**
  String noResultsFor(String query);

  /// No description provided for @allCount.
  ///
  /// In en, this message translates to:
  /// **'All ({count})'**
  String allCount(String count);

  /// No description provided for @labelCount.
  ///
  /// In en, this message translates to:
  /// **'{label} ({count})'**
  String labelCount(String label, String count);

  /// No description provided for @hidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get hidden;

  /// No description provided for @listening.
  ///
  /// In en, this message translates to:
  /// **'Listening'**
  String get listening;

  /// No description provided for @calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// No description provided for @inflowThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Inflow this month'**
  String get inflowThisMonth;

  /// No description provided for @outflowThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Outflow this month'**
  String get outflowThisMonth;

  /// No description provided for @inAmount.
  ///
  /// In en, this message translates to:
  /// **'In: {amount}'**
  String inAmount(String amount);

  /// No description provided for @outAmount.
  ///
  /// In en, this message translates to:
  /// **'Out: {amount}'**
  String outAmount(String amount);

  /// No description provided for @tapDayForAmounts.
  ///
  /// In en, this message translates to:
  /// **'Tap a day for exact amounts.'**
  String get tapDayForAmounts;

  /// No description provided for @monthLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load this month.'**
  String get monthLoadFailed;

  /// No description provided for @upcomingLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load your upcoming transactions.'**
  String get upcomingLoadFailed;

  /// No description provided for @upcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcoming;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @onDueDate.
  ///
  /// In en, this message translates to:
  /// **'On the due date'**
  String get onDueDate;

  /// No description provided for @daysBeforeDue.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day before the due date} other{{days} days before the due date}}'**
  String daysBeforeDue(int days);

  /// No description provided for @reminderDefaultDescription.
  ///
  /// In en, this message translates to:
  /// **'Get a notification before it’s due.'**
  String get reminderDefaultDescription;

  /// No description provided for @setAReminder.
  ///
  /// In en, this message translates to:
  /// **'Set a reminder'**
  String get setAReminder;

  /// No description provided for @remindMe.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get remindMe;

  /// No description provided for @noNotificationsYet.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet. Reminders you set show up here once they’re delivered.'**
  String get noNotificationsYet;

  /// No description provided for @notificationsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load your notifications.'**
  String get notificationsLoadFailed;

  /// No description provided for @read.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get read;

  /// No description provided for @unread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get unread;

  /// No description provided for @yesterdayAt.
  ///
  /// In en, this message translates to:
  /// **'Yesterday · {time}'**
  String yesterdayAt(String time);

  /// No description provided for @scanReceipt.
  ///
  /// In en, this message translates to:
  /// **'Scan receipt'**
  String get scanReceipt;

  /// No description provided for @scanReceiptHint.
  ///
  /// In en, this message translates to:
  /// **'Fit the whole receipt in the frame, in good light.'**
  String get scanReceiptHint;

  /// No description provided for @capturePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get capturePhoto;

  /// No description provided for @openGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get openGallery;

  /// No description provided for @flashOff.
  ///
  /// In en, this message translates to:
  /// **'Flash: off. Tap to flash when taking the photo'**
  String get flashOff;

  /// No description provided for @flashOn.
  ///
  /// In en, this message translates to:
  /// **'Flash: on when taking the photo. Tap to keep the light on'**
  String get flashOn;

  /// No description provided for @flashTorch.
  ///
  /// In en, this message translates to:
  /// **'Flash: light kept on. Tap to turn it off'**
  String get flashTorch;

  /// No description provided for @flashUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This phone’s camera has no flash.'**
  String get flashUnavailable;

  /// No description provided for @readingReceipt.
  ///
  /// In en, this message translates to:
  /// **'Reading your receipt…'**
  String get readingReceipt;

  /// No description provided for @receiptTextTitle.
  ///
  /// In en, this message translates to:
  /// **'Text found on the receipt'**
  String get receiptTextTitle;

  /// No description provided for @receiptTextHint.
  ///
  /// In en, this message translates to:
  /// **'This is what Fundsy read from your photo. Tap Confirm to fill in the transaction with it.'**
  String get receiptTextHint;

  /// No description provided for @receiptTextConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get receiptTextConfirm;

  /// No description provided for @receiptScanned.
  ///
  /// In en, this message translates to:
  /// **'Check the details from your receipt before saving.'**
  String get receiptScanned;

  /// No description provided for @errorReceiptNoText.
  ///
  /// In en, this message translates to:
  /// **'No text was found. Try again with the whole receipt in view and good lighting.'**
  String get errorReceiptNoText;

  /// No description provided for @errorReceiptUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t read the receipt’s details. Try a clearer photo.'**
  String get errorReceiptUnreadable;

  /// No description provided for @errorReceiptAiUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Receipt scanning isn’t available right now. Try again later, or enter the details yourself.'**
  String get errorReceiptAiUnavailable;

  /// No description provided for @cameraPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Allow camera access for Fundsy to scan receipts, or choose a photo from your gallery.'**
  String get cameraPermissionDenied;

  /// No description provided for @cameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The camera isn’t available. You can still choose a photo from your gallery.'**
  String get cameraUnavailable;

  /// No description provided for @galleryUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open your gallery.'**
  String get galleryUnavailable;

  /// No description provided for @statementSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Import bank statement'**
  String get statementSheetTitle;

  /// No description provided for @statementSheetBody.
  ///
  /// In en, this message translates to:
  /// **'Upload your bank statement as a CSV or PDF file. Its table needs these headings.'**
  String get statementSheetBody;

  /// No description provided for @statementColumnDateTime.
  ///
  /// In en, this message translates to:
  /// **'Date and time'**
  String get statementColumnDateTime;

  /// No description provided for @statementColumnTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get statementColumnTime;

  /// No description provided for @statementColumnDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get statementColumnDescription;

  /// No description provided for @statementColumnDebit.
  ///
  /// In en, this message translates to:
  /// **'Debit'**
  String get statementColumnDebit;

  /// No description provided for @statementColumnCredit.
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get statementColumnCredit;

  /// No description provided for @statementColumnCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get statementColumnCategory;

  /// No description provided for @statementColumnDateTimeHint.
  ///
  /// In en, this message translates to:
  /// **'Required, e.g. 2026-12-11 13:45 or Dec 11, 2026'**
  String get statementColumnDateTimeHint;

  /// No description provided for @statementColumnDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get statementColumnDescriptionHint;

  /// No description provided for @statementColumnDebitHint.
  ///
  /// In en, this message translates to:
  /// **'Money out. Required when Credit is empty'**
  String get statementColumnDebitHint;

  /// No description provided for @statementColumnCreditHint.
  ///
  /// In en, this message translates to:
  /// **'Money in. Required when Debit is empty'**
  String get statementColumnCreditHint;

  /// No description provided for @statementColumnCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'Optional. The name of one of your categories'**
  String get statementColumnCategoryHint;

  /// No description provided for @statementChooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get statementChooseFile;

  /// No description provided for @statementChooseAnother.
  ///
  /// In en, this message translates to:
  /// **'Choose another file'**
  String get statementChooseAnother;

  /// No description provided for @statementFileFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open the file.'**
  String get statementFileFailed;

  /// No description provided for @statementReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review statement'**
  String get statementReviewTitle;

  /// No description provided for @statementNothingTitle.
  ///
  /// In en, this message translates to:
  /// **'No statement to review'**
  String get statementNothingTitle;

  /// No description provided for @statementNothingBody.
  ///
  /// In en, this message translates to:
  /// **'Choose a CSV file to import.'**
  String get statementNothingBody;

  /// No description provided for @statementSummary.
  ///
  /// In en, this message translates to:
  /// **'Passed: {passed} · Failed: {failed}'**
  String statementSummary(String passed, String failed);

  /// No description provided for @statementHeadings.
  ///
  /// In en, this message translates to:
  /// **'Headings'**
  String get statementHeadings;

  /// No description provided for @statementRow.
  ///
  /// In en, this message translates to:
  /// **'Row {row}'**
  String statementRow(String row);

  /// No description provided for @statementRowWith.
  ///
  /// In en, this message translates to:
  /// **'Row {row} · {detail}'**
  String statementRowWith(String row, String detail);

  /// No description provided for @statementHeadingsFound.
  ///
  /// In en, this message translates to:
  /// **'Found: {columns}'**
  String statementHeadingsFound(String columns);

  /// No description provided for @statementRecords.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get statementRecords;

  /// No description provided for @statementFixHint.
  ///
  /// In en, this message translates to:
  /// **'Fix the rows that failed in your file, then choose it again.'**
  String get statementFixHint;

  /// No description provided for @statementConfirm.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Import 1 transaction} other{Import {count} transactions}}'**
  String statementConfirm(int count);

  /// No description provided for @statementImported.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Imported 1 transaction.} other{Imported {count} transactions.}}'**
  String statementImported(int count);

  /// No description provided for @statementIssueMissingHeadings.
  ///
  /// In en, this message translates to:
  /// **'Missing headings: {columns}.'**
  String statementIssueMissingHeadings(String columns);

  /// No description provided for @statementIssueDuplicateHeading.
  ///
  /// In en, this message translates to:
  /// **'“{heading}” appears more than once.'**
  String statementIssueDuplicateHeading(String heading);

  /// No description provided for @statementIssueNoRecords.
  ///
  /// In en, this message translates to:
  /// **'The file has no transactions under the headings.'**
  String get statementIssueNoRecords;

  /// No description provided for @statementIssueTooManyRecords.
  ///
  /// In en, this message translates to:
  /// **'The file has more than {max} transactions. Split it into smaller files.'**
  String statementIssueTooManyRecords(String max);

  /// No description provided for @statementIssueDateTimeMissing.
  ///
  /// In en, this message translates to:
  /// **'Date and time is empty.'**
  String get statementIssueDateTimeMissing;

  /// No description provided for @statementIssueDateTimeInvalid.
  ///
  /// In en, this message translates to:
  /// **'“{value}” isn’t a valid date and time. Use YYYY-MM-DD HH:MM or Dec 11, 2026.'**
  String statementIssueDateTimeInvalid(String value);

  /// No description provided for @statementIssueDateTimeInFuture.
  ///
  /// In en, this message translates to:
  /// **'The date and time is in the future.'**
  String get statementIssueDateTimeInFuture;

  /// No description provided for @statementIssueDescriptionMissing.
  ///
  /// In en, this message translates to:
  /// **'Description is empty.'**
  String get statementIssueDescriptionMissing;

  /// No description provided for @statementIssueDescriptionTooLong.
  ///
  /// In en, this message translates to:
  /// **'Description is longer than {max} characters.'**
  String statementIssueDescriptionTooLong(String max);

  /// No description provided for @statementIssueAmountMissing.
  ///
  /// In en, this message translates to:
  /// **'Debit and Credit are both empty. Fill in one of them.'**
  String get statementIssueAmountMissing;

  /// No description provided for @statementIssueAmountInBoth.
  ///
  /// In en, this message translates to:
  /// **'Debit and Credit both have amounts. Fill in only one.'**
  String get statementIssueAmountInBoth;

  /// No description provided for @statementIssueAmountInvalid.
  ///
  /// In en, this message translates to:
  /// **'{column} “{value}” isn’t a valid amount.'**
  String statementIssueAmountInvalid(String column, String value);

  /// No description provided for @statementIssueAmountNotPositive.
  ///
  /// In en, this message translates to:
  /// **'{column} must be greater than zero.'**
  String statementIssueAmountNotPositive(String column);

  /// No description provided for @statementIssueExpenseCategoryUnknown.
  ///
  /// In en, this message translates to:
  /// **'No expense category is named “{name}”.'**
  String statementIssueExpenseCategoryUnknown(String name);

  /// No description provided for @statementIssueIncomeCategoryUnknown.
  ///
  /// In en, this message translates to:
  /// **'No income category is named “{name}”.'**
  String statementIssueIncomeCategoryUnknown(String name);

  /// No description provided for @errorStatementUnsupportedFile.
  ///
  /// In en, this message translates to:
  /// **'Upload a CSV or PDF file.'**
  String get errorStatementUnsupportedFile;

  /// No description provided for @errorStatementTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The file is larger than 5 MB.'**
  String get errorStatementTooLarge;

  /// No description provided for @errorStatementUnreadable.
  ///
  /// In en, this message translates to:
  /// **'This file can’t be read. Make sure it’s a CSV file.'**
  String get errorStatementUnreadable;

  /// No description provided for @errorStatementNotReady.
  ///
  /// In en, this message translates to:
  /// **'Fix the rows that failed before importing.'**
  String get errorStatementNotReady;

  /// No description provided for @statementPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Password required'**
  String get statementPasswordTitle;

  /// No description provided for @statementPasswordBody.
  ///
  /// In en, this message translates to:
  /// **'This PDF is protected. Enter the password your bank gave you.'**
  String get statementPasswordBody;

  /// No description provided for @statementPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'PDF password'**
  String get statementPasswordLabel;

  /// No description provided for @statementPasswordOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get statementPasswordOpen;

  /// No description provided for @errorStatementDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Some of these transactions were already imported into this account.'**
  String get errorStatementDuplicate;

  /// No description provided for @errorStatementPdfPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'This PDF is protected by a password.'**
  String get errorStatementPdfPasswordRequired;

  /// No description provided for @errorStatementPdfPasswordWrong.
  ///
  /// In en, this message translates to:
  /// **'That password is wrong. Try again.'**
  String get errorStatementPdfPasswordWrong;

  /// No description provided for @errorStatementPdfNoText.
  ///
  /// In en, this message translates to:
  /// **'This PDF has no readable text (it may be a scanned image). Download your statement as a CSV file instead.'**
  String get errorStatementPdfNoText;

  /// No description provided for @errorStatementPdfNoTable.
  ///
  /// In en, this message translates to:
  /// **'No table with Date and time, Description, Debit and Credit headings was found in this PDF.'**
  String get errorStatementPdfNoTable;

  /// No description provided for @defaultCategoryEarnedInterest.
  ///
  /// In en, this message translates to:
  /// **'Earned Interest'**
  String get defaultCategoryEarnedInterest;

  /// No description provided for @defaultCategoryCommission.
  ///
  /// In en, this message translates to:
  /// **'Commission'**
  String get defaultCategoryCommission;

  /// No description provided for @defaultCategorySalary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get defaultCategorySalary;

  /// No description provided for @defaultCategoryFreelanceWork.
  ///
  /// In en, this message translates to:
  /// **'Freelance Work'**
  String get defaultCategoryFreelanceWork;

  /// No description provided for @defaultCategoryOtherIncome.
  ///
  /// In en, this message translates to:
  /// **'Other Income'**
  String get defaultCategoryOtherIncome;

  /// No description provided for @defaultCategoryBills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get defaultCategoryBills;

  /// No description provided for @defaultCategoryClothing.
  ///
  /// In en, this message translates to:
  /// **'Clothing'**
  String get defaultCategoryClothing;

  /// No description provided for @defaultCategoryEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get defaultCategoryEducation;

  /// No description provided for @defaultCategoryEntertainment.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get defaultCategoryEntertainment;

  /// No description provided for @defaultCategoryFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get defaultCategoryFood;

  /// No description provided for @defaultCategoryGroceries.
  ///
  /// In en, this message translates to:
  /// **'Groceries'**
  String get defaultCategoryGroceries;

  /// No description provided for @defaultCategoryTransportation.
  ///
  /// In en, this message translates to:
  /// **'Transportation'**
  String get defaultCategoryTransportation;

  /// No description provided for @defaultCategoryMiscellaneous.
  ///
  /// In en, this message translates to:
  /// **'Miscellaneous'**
  String get defaultCategoryMiscellaneous;

  /// No description provided for @errorCategoryProtectedDelete.
  ///
  /// In en, this message translates to:
  /// **'Fundsy needs this category for earned interest or imported statements, so it can’t be deleted.'**
  String get errorCategoryProtectedDelete;

  /// No description provided for @errorCategoryProtectedRename.
  ///
  /// In en, this message translates to:
  /// **'Fundsy needs this category, so it can’t be renamed. You can still change its icon and color.'**
  String get errorCategoryProtectedRename;

  /// No description provided for @categoryNameLocked.
  ///
  /// In en, this message translates to:
  /// **'Every account’s interest is posted here, so its name can’t change. You can still change its icon and color.'**
  String get categoryNameLocked;

  /// No description provided for @errorBiometricNotEnrolled.
  ///
  /// In en, this message translates to:
  /// **'Set up a fingerprint or face unlock in your phone’s settings first.'**
  String get errorBiometricNotEnrolled;

  /// No description provided for @errorBiometricUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This phone doesn’t support fingerprint or face unlock.'**
  String get errorBiometricUnsupported;

  /// No description provided for @errorBiometricLockedOut.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again later or use your phone’s PIN.'**
  String get errorBiometricLockedOut;

  /// No description provided for @securityAuthentication.
  ///
  /// In en, this message translates to:
  /// **'Authentication'**
  String get securityAuthentication;

  /// No description provided for @biometricTitle.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint or face unlock'**
  String get biometricTitle;

  /// No description provided for @biometricDescription.
  ///
  /// In en, this message translates to:
  /// **'Unlock Fundsy with your fingerprint or face when you open it.'**
  String get biometricDescription;

  /// No description provided for @biometricEnableReason.
  ///
  /// In en, this message translates to:
  /// **'Confirm it’s you to turn on fingerprint or face unlock.'**
  String get biometricEnableReason;

  /// No description provided for @biometricDisableReason.
  ///
  /// In en, this message translates to:
  /// **'Confirm it’s you to turn off fingerprint or face unlock.'**
  String get biometricDisableReason;

  /// No description provided for @appLockReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock Fundsy'**
  String get appLockReason;

  /// No description provided for @appLockTitle.
  ///
  /// In en, this message translates to:
  /// **'Fundsy is locked'**
  String get appLockTitle;

  /// No description provided for @appLockBody.
  ///
  /// In en, this message translates to:
  /// **'Use your fingerprint, face or phone PIN to continue.'**
  String get appLockBody;

  /// No description provided for @appLockUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get appLockUnlock;

  /// No description provided for @greetingFallbackName.
  ///
  /// In en, this message translates to:
  /// **'friend'**
  String get greetingFallbackName;

  /// No description provided for @greetingMorning1.
  ///
  /// In en, this message translates to:
  /// **'Let’s start the day on budget.'**
  String get greetingMorning1;

  /// No description provided for @greetingMorning2.
  ///
  /// In en, this message translates to:
  /// **'Your money’s ready for a plan.'**
  String get greetingMorning2;

  /// No description provided for @greetingMorning3.
  ///
  /// In en, this message translates to:
  /// **'A quick check-in keeps spending in check.'**
  String get greetingMorning3;

  /// No description provided for @greetingMorning4.
  ///
  /// In en, this message translates to:
  /// **'Small savings today add up tomorrow.'**
  String get greetingMorning4;

  /// No description provided for @greetingMorning5.
  ///
  /// In en, this message translates to:
  /// **'Coffee first, then your budget.'**
  String get greetingMorning5;

  /// No description provided for @greetingMorning6.
  ///
  /// In en, this message translates to:
  /// **'A fresh day for smart money moves.'**
  String get greetingMorning6;

  /// No description provided for @greetingMorning7.
  ///
  /// In en, this message translates to:
  /// **'Log your spending as you go today.'**
  String get greetingMorning7;

  /// No description provided for @greetingMorning8.
  ///
  /// In en, this message translates to:
  /// **'Give every bit of your money a job today.'**
  String get greetingMorning8;

  /// No description provided for @greetingAfternoon1.
  ///
  /// In en, this message translates to:
  /// **'How’s the budget holding up?'**
  String get greetingAfternoon1;

  /// No description provided for @greetingAfternoon2.
  ///
  /// In en, this message translates to:
  /// **'Time for a quick spending check.'**
  String get greetingAfternoon2;

  /// No description provided for @greetingAfternoon3.
  ///
  /// In en, this message translates to:
  /// **'Halfway through the day: still on track?'**
  String get greetingAfternoon3;

  /// No description provided for @greetingAfternoon4.
  ///
  /// In en, this message translates to:
  /// **'Have you logged lunch yet?'**
  String get greetingAfternoon4;

  /// No description provided for @greetingAfternoon5.
  ///
  /// In en, this message translates to:
  /// **'Your goals are one step closer.'**
  String get greetingAfternoon5;

  /// No description provided for @greetingAfternoon6.
  ///
  /// In en, this message translates to:
  /// **'A planned purchase beats an impulse buy.'**
  String get greetingAfternoon6;

  /// No description provided for @greetingAfternoon7.
  ///
  /// In en, this message translates to:
  /// **'Keep your money bag in balance.'**
  String get greetingAfternoon7;

  /// No description provided for @greetingAfternoon8.
  ///
  /// In en, this message translates to:
  /// **'A little saved now goes a long way.'**
  String get greetingAfternoon8;

  /// No description provided for @greetingEvening1.
  ///
  /// In en, this message translates to:
  /// **'Let’s look back at today’s spending.'**
  String get greetingEvening1;

  /// No description provided for @greetingEvening2.
  ///
  /// In en, this message translates to:
  /// **'Log anything you missed today.'**
  String get greetingEvening2;

  /// No description provided for @greetingEvening3.
  ///
  /// In en, this message translates to:
  /// **'See how your budgets did today.'**
  String get greetingEvening3;

  /// No description provided for @greetingEvening4.
  ///
  /// In en, this message translates to:
  /// **'Every entry makes your forecast smarter.'**
  String get greetingEvening4;

  /// No description provided for @greetingEvening5.
  ///
  /// In en, this message translates to:
  /// **'Time to unwind and plan tomorrow.'**
  String get greetingEvening5;

  /// No description provided for @greetingEvening6.
  ///
  /// In en, this message translates to:
  /// **'A quiet evening is a good time to check your goals.'**
  String get greetingEvening6;

  /// No description provided for @greetingNight1.
  ///
  /// In en, this message translates to:
  /// **'That late-night cart can wait till morning.'**
  String get greetingNight1;

  /// No description provided for @greetingNight2.
  ///
  /// In en, this message translates to:
  /// **'Your budget’s safe and sound.'**
  String get greetingNight2;

  /// No description provided for @greetingNight3.
  ///
  /// In en, this message translates to:
  /// **'Wrap up the day by logging your expenses.'**
  String get greetingNight3;

  /// No description provided for @greetingNight4.
  ///
  /// In en, this message translates to:
  /// **'Sleep on big purchases.'**
  String get greetingNight4;

  /// No description provided for @statementSummarySkipped.
  ///
  /// In en, this message translates to:
  /// **'Passed: {passed} · Failed: {failed} · Skipped: {skipped}'**
  String statementSummarySkipped(String passed, String failed, String skipped);

  /// No description provided for @statementRowSkipped.
  ///
  /// In en, this message translates to:
  /// **'Row {row} · Already imported, skipped'**
  String statementRowSkipped(String row);

  /// No description provided for @statementNothingNew.
  ///
  /// In en, this message translates to:
  /// **'Every transaction in this file is already in this account.'**
  String get statementNothingNew;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'The email or password is incorrect.'**
  String get errorInvalidCredentials;

  /// No description provided for @errorEmailNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Verify your email before logging in.'**
  String get errorEmailNotVerified;

  /// No description provided for @errorEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists. Log in instead.'**
  String get errorEmailTaken;

  /// No description provided for @errorInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get errorInvalidEmail;

  /// No description provided for @errorInvalidName.
  ///
  /// In en, this message translates to:
  /// **'Enter a name of 1 to 50 characters.'**
  String get errorInvalidName;

  /// No description provided for @errorWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'The password must be 8 to 72 characters with a lowercase letter, an uppercase letter, a number and a symbol.'**
  String get errorWeakPassword;

  /// No description provided for @errorIncorrectPassword.
  ///
  /// In en, this message translates to:
  /// **'Your current password is incorrect.'**
  String get errorIncorrectPassword;

  /// No description provided for @errorInvalidCode.
  ///
  /// In en, this message translates to:
  /// **'The code is wrong or has expired. Request a new one.'**
  String get errorInvalidCode;

  /// No description provided for @errorTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in a moment.'**
  String get errorTooManyRequests;

  /// No description provided for @errorTooManyRequestsWait.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in {seconds, plural, =1{1 second} other{{seconds} seconds}}.'**
  String errorTooManyRequestsWait(int seconds);

  /// No description provided for @errorSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'You’ve been logged out. Please log in again.'**
  String get errorSessionExpired;

  /// No description provided for @verifyEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your email'**
  String get verifyEmailTitle;

  /// No description provided for @twoFactorCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your sign-in code'**
  String get twoFactorCodeTitle;

  /// No description provided for @verifyCodeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to {email}. It expires in 5 minutes.'**
  String verifyCodeSubtitle(String email);

  /// No description provided for @verificationCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get verificationCodeLabel;

  /// No description provided for @verificationCodeHint.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get verificationCodeHint;

  /// No description provided for @verificationCodeRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code.'**
  String get verificationCodeRequired;

  /// No description provided for @verifyCodeAction.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verifyCodeAction;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendCode;

  /// No description provided for @resendCodeIn.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {seconds}s'**
  String resendCodeIn(int seconds);

  /// No description provided for @codeResent.
  ///
  /// In en, this message translates to:
  /// **'We sent you a new code.'**
  String get codeResent;

  /// No description provided for @twoFactorPasswordPrompt.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password to change two-factor authentication.'**
  String get twoFactorPasswordPrompt;

  /// Shown in access logs and active sessions when the device sent no name.
  ///
  /// In en, this message translates to:
  /// **'Unknown device'**
  String get unknownDevice;

  /// The assistant's name, shown as the chat screen's title.
  ///
  /// In en, this message translates to:
  /// **'Fundsy'**
  String get chatAssistantName;

  /// Under the assistant's name in the chat app bar.
  ///
  /// In en, this message translates to:
  /// **'Your personal finance companion'**
  String get chatAssistantTagline;

  /// Heading of the empty chat.
  ///
  /// In en, this message translates to:
  /// **'Hi {name}, I’m Fundsy'**
  String chatWelcomeTitle(String name);

  /// Under the empty chat's heading.
  ///
  /// In en, this message translates to:
  /// **'Your own companion for your personal finances. Ask me about your spending, budgets, goals and accounts, or anything about money.'**
  String get chatWelcomeBody;

  /// A suggested first question in the empty chat.
  ///
  /// In en, this message translates to:
  /// **'How am I doing this month?'**
  String get chatSuggestionMonth;

  /// A suggested first question in the empty chat.
  ///
  /// In en, this message translates to:
  /// **'Where does most of my money go?'**
  String get chatSuggestionSpending;

  /// A suggested first question in the empty chat.
  ///
  /// In en, this message translates to:
  /// **'How can I reach my goals faster?'**
  String get chatSuggestionGoals;

  /// A suggested first question in the empty chat.
  ///
  /// In en, this message translates to:
  /// **'What can you help me with?'**
  String get chatSuggestionWhoAreYou;

  /// Hint of the chat's text box.
  ///
  /// In en, this message translates to:
  /// **'Message Fundsy'**
  String get chatInputHint;

  /// Tooltip of the chat's send button.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get chatSend;

  /// Tooltip of the chat's microphone button.
  ///
  /// In en, this message translates to:
  /// **'Dictate a message'**
  String get chatDictate;

  /// App bar action that clears the chat.
  ///
  /// In en, this message translates to:
  /// **'New conversation'**
  String get chatNewConversation;

  /// Accessibility label of the typing indicator.
  ///
  /// In en, this message translates to:
  /// **'Fundsy is typing'**
  String get chatTyping;

  /// Banner above the chat input while offline.
  ///
  /// In en, this message translates to:
  /// **'You’re offline. Connect to the internet to chat with Fundsy.'**
  String get chatOffline;

  /// Under a message that got no reply.
  ///
  /// In en, this message translates to:
  /// **'Fundsy couldn’t reply. {reason}'**
  String chatReplyFailed(String reason);

  /// Small text under the chat input.
  ///
  /// In en, this message translates to:
  /// **'Fundsy can make mistakes. Check important figures.'**
  String get chatDisclaimer;

  /// Snackbar after long-pressing a message.
  ///
  /// In en, this message translates to:
  /// **'Message copied'**
  String get chatCopied;

  /// Dictation couldn't start.
  ///
  /// In en, this message translates to:
  /// **'Voice typing isn’t available. Allow Fundsy to use the microphone and try again.'**
  String get chatVoiceUnavailable;

  /// Dictation failed.
  ///
  /// In en, this message translates to:
  /// **'Voice typing stopped. Try again.'**
  String get chatVoiceStopped;

  /// Microphone permission denied.
  ///
  /// In en, this message translates to:
  /// **'Allow microphone access for Fundsy to dictate messages.'**
  String get chatVoiceAllowMic;

  /// The speech recognizer needs the network.
  ///
  /// In en, this message translates to:
  /// **'Voice typing needs an internet connection.'**
  String get chatVoiceNeedsConnection;

  /// Button that starts a risk analysis.
  ///
  /// In en, this message translates to:
  /// **'Run analysis'**
  String get riskAnalysisRun;

  /// Button that runs a new risk analysis.
  ///
  /// In en, this message translates to:
  /// **'Run again'**
  String get riskAnalysisRunAgain;

  /// Shown while the analysis runs.
  ///
  /// In en, this message translates to:
  /// **'Simulating thousands of possible futures…'**
  String get riskAnalysisRunning;

  /// Empty state title.
  ///
  /// In en, this message translates to:
  /// **'See what could happen to your finances'**
  String get riskAnalysisIntroTitle;

  /// Empty state description.
  ///
  /// In en, this message translates to:
  /// **'Fundsy simulates thousands of possible futures from your transactions, budgets, goals and debts, then scores each risk by how likely it is and how much it would cost you.'**
  String get riskAnalysisIntroBody;

  /// Offline banner.
  ///
  /// In en, this message translates to:
  /// **'You’re offline. Connect to the internet to run a risk analysis.'**
  String get riskAnalysisOffline;

  /// Tooltip and sheet title for the analysis assumptions.
  ///
  /// In en, this message translates to:
  /// **'Assumptions'**
  String get riskAnalysisSettings;

  /// Gauge card title.
  ///
  /// In en, this message translates to:
  /// **'Financial Risk Evaluation'**
  String get riskEvaluationTitle;

  /// Gauge headline fallback, low risk.
  ///
  /// In en, this message translates to:
  /// **'You are less likely to experience financial risk'**
  String get riskEvaluationLow;

  /// Gauge headline fallback, moderate risk.
  ///
  /// In en, this message translates to:
  /// **'You face a moderate level of financial risk'**
  String get riskEvaluationModerate;

  /// Gauge headline fallback, high risk.
  ///
  /// In en, this message translates to:
  /// **'You are likely to face financial risk'**
  String get riskEvaluationHigh;

  /// Gauge headline fallback, critical risk.
  ///
  /// In en, this message translates to:
  /// **'Your finances are at serious risk'**
  String get riskEvaluationCritical;

  /// Accessibility label of the gauge.
  ///
  /// In en, this message translates to:
  /// **'Risk score {score} of 100'**
  String riskEvaluationScore(String score);

  /// Shown when the AI text is missing.
  ///
  /// In en, this message translates to:
  /// **'Fundsy’s explanation isn’t available right now. The numbers are still up to date.'**
  String get riskNarrativeUnavailable;

  /// Section title of the chart.
  ///
  /// In en, this message translates to:
  /// **'Net worth outlook'**
  String get riskNetWorthTitle;

  /// Chart caption fallback.
  ///
  /// In en, this message translates to:
  /// **'Your possible net worth in {month}, most likely first.'**
  String riskNetWorthCaption(String month);

  /// Label of the current net worth.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get riskNetWorthNow;

  /// Label of the median net worth.
  ///
  /// In en, this message translates to:
  /// **'Middle outcome'**
  String get riskNetWorthMiddle;

  /// Open-ended lowest bar.
  ///
  /// In en, this message translates to:
  /// **'Below {amount}'**
  String riskChartBelow(String amount);

  /// Open-ended highest bar.
  ///
  /// In en, this message translates to:
  /// **'{amount} or more'**
  String riskChartAbove(String amount);

  /// A bar range.
  ///
  /// In en, this message translates to:
  /// **'{min} to {max}'**
  String riskChartRange(String min, String max);

  /// Bar tooltip.
  ///
  /// In en, this message translates to:
  /// **'{percent} chance'**
  String riskChartChance(String percent);

  /// Section title.
  ///
  /// In en, this message translates to:
  /// **'Risks'**
  String get riskRisksTitle;

  /// Empty risks title.
  ///
  /// In en, this message translates to:
  /// **'No significant risks found'**
  String get riskRisksEmpty;

  /// Empty risks description.
  ///
  /// In en, this message translates to:
  /// **'None of the simulated futures showed a risk worth flagging.'**
  String get riskRisksEmptyBody;

  /// How a risk score is computed.
  ///
  /// In en, this message translates to:
  /// **'Likelihood {likelihood} × Impact {impact} = {score}'**
  String riskScoreFormula(String likelihood, String impact, String score);

  /// Risk card figures.
  ///
  /// In en, this message translates to:
  /// **'{percent} chance · about {amount} at stake'**
  String riskChanceAndImpact(String percent, String amount);

  /// Risk level.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get riskLevelLow;

  /// Risk level.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get riskLevelModerate;

  /// Risk level.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get riskLevelHigh;

  /// Risk level.
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get riskLevelCritical;

  /// Risk kind.
  ///
  /// In en, this message translates to:
  /// **'Cash shortfall'**
  String get riskKindCashShortfall;

  /// Risk kind.
  ///
  /// In en, this message translates to:
  /// **'Unpaid bills'**
  String get riskKindUnpaidObligations;

  /// Risk kind.
  ///
  /// In en, this message translates to:
  /// **'Net worth decline'**
  String get riskKindNetWorthDecline;

  /// Risk kind.
  ///
  /// In en, this message translates to:
  /// **'Low emergency fund'**
  String get riskKindLowEmergencyFund;

  /// Risk kind.
  ///
  /// In en, this message translates to:
  /// **'Income loss'**
  String get riskKindIncomeLoss;

  /// Risk kind.
  ///
  /// In en, this message translates to:
  /// **'Overdue debt'**
  String get riskKindDebtOverdue;

  /// Risk kind.
  ///
  /// In en, this message translates to:
  /// **'Debt off track'**
  String get riskKindDebtOffTrack;

  /// Risk kind.
  ///
  /// In en, this message translates to:
  /// **'Missed goal'**
  String get riskKindGoalMissed;

  /// Risk kind.
  ///
  /// In en, this message translates to:
  /// **'Goal off track'**
  String get riskKindGoalOffTrack;

  /// Risk kind.
  ///
  /// In en, this message translates to:
  /// **'Budget overrun'**
  String get riskKindBudgetOverrun;

  /// Risk kind the app does not know.
  ///
  /// In en, this message translates to:
  /// **'Risk'**
  String get riskKindUnknown;

  /// Section title.
  ///
  /// In en, this message translates to:
  /// **'Recommendations'**
  String get riskRecommendationsTitle;

  /// Recommendation priority.
  ///
  /// In en, this message translates to:
  /// **'High priority'**
  String get riskPriorityHigh;

  /// Recommendation priority.
  ///
  /// In en, this message translates to:
  /// **'Medium priority'**
  String get riskPriorityMedium;

  /// Recommendation priority.
  ///
  /// In en, this message translates to:
  /// **'Low priority'**
  String get riskPriorityLow;

  /// Recommendation button.
  ///
  /// In en, this message translates to:
  /// **'Open budget'**
  String get riskActionOpenBudget;

  /// Recommendation button.
  ///
  /// In en, this message translates to:
  /// **'Open goal'**
  String get riskActionOpenGoal;

  /// Recommendation button.
  ///
  /// In en, this message translates to:
  /// **'Open account'**
  String get riskActionOpenAccount;

  /// Recommendation button.
  ///
  /// In en, this message translates to:
  /// **'Open plan'**
  String get riskActionOpenPlan;

  /// Recommendation button.
  ///
  /// In en, this message translates to:
  /// **'Open scheduled transactions'**
  String get riskActionOpenSchedules;

  /// Footer under the results.
  ///
  /// In en, this message translates to:
  /// **'Based on {count} simulated futures over {months} months · {date}'**
  String riskFooter(String count, String months, String date);

  /// Shown when estimates were used.
  ///
  /// In en, this message translates to:
  /// **'Based on your estimates, not your transaction history.'**
  String get riskUsedEstimates;

  /// Assumption field.
  ///
  /// In en, this message translates to:
  /// **'Time frame'**
  String get riskSettingsHorizon;

  /// Horizon option.
  ///
  /// In en, this message translates to:
  /// **'{months} months'**
  String riskHorizonOption(String months);

  /// Assumption field.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get riskSettingsIncomeStability;

  /// Assumption field.
  ///
  /// In en, this message translates to:
  /// **'Chance of losing your income'**
  String get riskSettingsIncomeLoss;

  /// Assumption field.
  ///
  /// In en, this message translates to:
  /// **'Unexpected expenses'**
  String get riskSettingsEmergencies;

  /// Assumption field.
  ///
  /// In en, this message translates to:
  /// **'Extra debt payments go to'**
  String get riskSettingsDebtStrategy;

  /// Assumption field.
  ///
  /// In en, this message translates to:
  /// **'Extra debt payment a month'**
  String get riskSettingsExtraPayment;

  /// Income stability.
  ///
  /// In en, this message translates to:
  /// **'Stable (salary)'**
  String get incomeStabilityStable;

  /// Income stability.
  ///
  /// In en, this message translates to:
  /// **'Varies month to month'**
  String get incomeStabilityVariable;

  /// Income stability.
  ///
  /// In en, this message translates to:
  /// **'Freelance or business'**
  String get incomeStabilityFreelance;

  /// Income loss risk.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get incomeLossRiskNone;

  /// Income loss risk.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get incomeLossRiskLow;

  /// Income loss risk.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get incomeLossRiskMedium;

  /// Income loss risk.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get incomeLossRiskHigh;

  /// Emergency frequency.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get emergencyFrequencyNone;

  /// Emergency frequency.
  ///
  /// In en, this message translates to:
  /// **'Rare (about every two years)'**
  String get emergencyFrequencyRare;

  /// Emergency frequency.
  ///
  /// In en, this message translates to:
  /// **'Occasional (about once a year)'**
  String get emergencyFrequencyOccasional;

  /// Emergency frequency.
  ///
  /// In en, this message translates to:
  /// **'Frequent (about twice a year)'**
  String get emergencyFrequencyFrequent;

  /// Debt strategy.
  ///
  /// In en, this message translates to:
  /// **'Highest interest first'**
  String get debtStrategyAvalanche;

  /// Debt strategy.
  ///
  /// In en, this message translates to:
  /// **'Smallest balance first'**
  String get debtStrategySnowball;

  /// Estimates sheet title.
  ///
  /// In en, this message translates to:
  /// **'Tell Fundsy about a typical month'**
  String get riskEstimatesTitle;

  /// Estimates sheet description.
  ///
  /// In en, this message translates to:
  /// **'Fundsy needs three complete months of transactions to learn your patterns. Until then, enter your usual monthly income and spending.'**
  String get riskEstimatesBody;

  /// Estimates field.
  ///
  /// In en, this message translates to:
  /// **'Monthly income'**
  String get riskEstimatesIncome;

  /// Estimates field.
  ///
  /// In en, this message translates to:
  /// **'Monthly spending'**
  String get riskEstimatesExpenses;

  /// Too little history for a risk analysis.
  ///
  /// In en, this message translates to:
  /// **'A risk analysis needs at least three complete months of transactions, or your estimates.'**
  String get errorRiskHistoryTooShort;

  /// Shown when a feature that needs the server is used while the device is offline.
  ///
  /// In en, this message translates to:
  /// **'You’re not connected to the internet.'**
  String get errorNoInternet;

  /// Shown when the Fundsy server can’t be reached or answers with an error.
  ///
  /// In en, this message translates to:
  /// **'Fundsy couldn’t connect right now. Please try again in a moment.'**
  String get errorServerUnavailable;

  /// The chat's daily token allowance is used up.
  ///
  /// In en, this message translates to:
  /// **'You’ve reached today’s chat limit. You can chat with Fundsy again at {time}.'**
  String errorChatQuotaExceeded(String time);

  /// Replaces the chat input once the daily allowance is used up.
  ///
  /// In en, this message translates to:
  /// **'Daily chat limit reached'**
  String get chatLimitReachedTitle;

  /// Under the daily limit title; time is when it resets.
  ///
  /// In en, this message translates to:
  /// **'You can chat with Fundsy again at {time}.'**
  String chatLimitReachedBody(String time);

  /// Under the chat input when less than a third of the daily allowance is left.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of today’s chat limit left'**
  String chatAllowanceLow(String percent);

  /// No description provided for @greetingTitleMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning, {name}'**
  String greetingTitleMorning(String name);

  /// No description provided for @greetingTitleAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon, {name}'**
  String greetingTitleAfternoon(String name);

  /// No description provided for @greetingTitleEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening, {name}'**
  String greetingTitleEvening(String name);

  /// No description provided for @greetingTitleNight.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String greetingTitleNight(String name);

  /// No description provided for @sessionExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Please log in again'**
  String get sessionExpiredTitle;

  /// No description provided for @sessionExpiredBody.
  ///
  /// In en, this message translates to:
  /// **'For your security, you’ve been logged out. Log in to keep your data backed up. You can also keep using Fundsy without logging in: your data stays on this phone.'**
  String get sessionExpiredBody;

  /// No description provided for @sessionExpiredNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get sessionExpiredNotNow;

  /// No description provided for @reauthTitle.
  ///
  /// In en, this message translates to:
  /// **'Log in again'**
  String get reauthTitle;

  /// No description provided for @reauthSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Log in again to keep your data backed up.'**
  String get reauthSubtitle;

  /// No description provided for @switchAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Log in to another account?'**
  String get switchAccountTitle;

  /// No description provided for @switchAccountBody.
  ///
  /// In en, this message translates to:
  /// **'The data of {email} will be removed from this phone. Any changes that haven’t been backed up will be lost.'**
  String switchAccountBody(String email);

  /// No description provided for @switchAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Erase and log in'**
  String get switchAccountConfirm;

  /// No description provided for @chatSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Log in again to keep chatting with Fundsy.'**
  String get chatSessionExpired;

  /// No description provided for @riskSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Log in again to run a risk analysis.'**
  String get riskSessionExpired;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your account’s email and we’ll send you a 6-digit code.'**
  String get forgotPasswordSubtitle;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @resetCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the code'**
  String get resetCodeTitle;

  /// No description provided for @resetCodeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'If {email} has a Fundsy account, we sent it a 6-digit code. It expires in 5 minutes.'**
  String resetCodeSubtitle(String email);

  /// No description provided for @newPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a new password'**
  String get newPasswordTitle;

  /// No description provided for @newPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'It must be different from your old password.'**
  String get newPasswordSubtitle;

  /// No description provided for @resetPasswordAction.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetPasswordAction;

  /// No description provided for @passwordResetDone.
  ///
  /// In en, this message translates to:
  /// **'Password updated. Log in with your new password.'**
  String get passwordResetDone;

  /// No description provided for @errorSamePassword.
  ///
  /// In en, this message translates to:
  /// **'The new password can’t be the same as your old password.'**
  String get errorSamePassword;

  /// No description provided for @errorResetExpired.
  ///
  /// In en, this message translates to:
  /// **'This reset has expired. Request a new code and try again.'**
  String get errorResetExpired;

  /// No description provided for @iconPickerCustomIcons.
  ///
  /// In en, this message translates to:
  /// **'Icons'**
  String get iconPickerCustomIcons;

  /// No description provided for @iconPickerBanksAndWallets.
  ///
  /// In en, this message translates to:
  /// **'Banks and e-wallets'**
  String get iconPickerBanksAndWallets;

  /// No description provided for @brandInterestDescription.
  ///
  /// In en, this message translates to:
  /// **'We’ll use {bank}’s usual savings interest: {rate}% a year, paid {cycle}.'**
  String brandInterestDescription(String bank, String rate, String cycle);

  /// No description provided for @brandInterestWithMinimum.
  ///
  /// In en, this message translates to:
  /// **'We’ll use {bank}’s usual savings interest: {rate}% a year, paid {cycle}, on balances of {amount} or more.'**
  String brandInterestWithMinimum(
    String bank,
    String rate,
    String cycle,
    String amount,
  );

  /// No description provided for @brandNoInterest.
  ///
  /// In en, this message translates to:
  /// **'{bank} wallets don’t earn interest, so none is recorded.'**
  String brandNoInterest(String bank);

  /// No description provided for @brandInterestUseOwn.
  ///
  /// In en, this message translates to:
  /// **'Use my own interest details'**
  String get brandInterestUseOwn;

  /// No description provided for @brandInterestUsePreset.
  ///
  /// In en, this message translates to:
  /// **'Use {bank}’s usual interest'**
  String brandInterestUsePreset(String bank);

  /// No description provided for @defaultCategoryBonus.
  ///
  /// In en, this message translates to:
  /// **'Bonus & 13th Month'**
  String get defaultCategoryBonus;

  /// No description provided for @defaultCategoryBusinessIncome.
  ///
  /// In en, this message translates to:
  /// **'Business Income'**
  String get defaultCategoryBusinessIncome;

  /// No description provided for @defaultCategoryInvestmentReturns.
  ///
  /// In en, this message translates to:
  /// **'Investment Returns'**
  String get defaultCategoryInvestmentReturns;

  /// No description provided for @defaultCategoryRentalIncome.
  ///
  /// In en, this message translates to:
  /// **'Rental Income'**
  String get defaultCategoryRentalIncome;

  /// No description provided for @defaultCategoryAllowance.
  ///
  /// In en, this message translates to:
  /// **'Allowance'**
  String get defaultCategoryAllowance;

  /// No description provided for @defaultCategoryRemittancesReceived.
  ///
  /// In en, this message translates to:
  /// **'Remittances Received'**
  String get defaultCategoryRemittancesReceived;

  /// No description provided for @defaultCategoryPension.
  ///
  /// In en, this message translates to:
  /// **'Pension'**
  String get defaultCategoryPension;

  /// No description provided for @defaultCategoryGiftsReceived.
  ///
  /// In en, this message translates to:
  /// **'Gifts Received'**
  String get defaultCategoryGiftsReceived;

  /// No description provided for @defaultCategoryRefunds.
  ///
  /// In en, this message translates to:
  /// **'Refunds & Reimbursements'**
  String get defaultCategoryRefunds;

  /// No description provided for @defaultCategoryFuel.
  ///
  /// In en, this message translates to:
  /// **'Fuel'**
  String get defaultCategoryFuel;

  /// No description provided for @defaultCategoryRentHousing.
  ///
  /// In en, this message translates to:
  /// **'Rent & Housing'**
  String get defaultCategoryRentHousing;

  /// No description provided for @defaultCategoryElectricity.
  ///
  /// In en, this message translates to:
  /// **'Electricity'**
  String get defaultCategoryElectricity;

  /// No description provided for @defaultCategoryWater.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get defaultCategoryWater;

  /// No description provided for @defaultCategoryInternetPhone.
  ///
  /// In en, this message translates to:
  /// **'Internet & Phone'**
  String get defaultCategoryInternetPhone;

  /// No description provided for @defaultCategoryMobileLoad.
  ///
  /// In en, this message translates to:
  /// **'Mobile Load'**
  String get defaultCategoryMobileLoad;

  /// No description provided for @defaultCategoryHealth.
  ///
  /// In en, this message translates to:
  /// **'Health & Medical'**
  String get defaultCategoryHealth;

  /// No description provided for @defaultCategoryInsurance.
  ///
  /// In en, this message translates to:
  /// **'Insurance'**
  String get defaultCategoryInsurance;

  /// No description provided for @defaultCategoryKids.
  ///
  /// In en, this message translates to:
  /// **'Kids & Childcare'**
  String get defaultCategoryKids;

  /// No description provided for @defaultCategoryFamilySupport.
  ///
  /// In en, this message translates to:
  /// **'Family Support'**
  String get defaultCategoryFamilySupport;

  /// No description provided for @defaultCategoryPersonalCare.
  ///
  /// In en, this message translates to:
  /// **'Personal Care'**
  String get defaultCategoryPersonalCare;

  /// No description provided for @defaultCategorySubscriptions.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get defaultCategorySubscriptions;

  /// No description provided for @defaultCategoryShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get defaultCategoryShopping;

  /// No description provided for @defaultCategoryTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get defaultCategoryTravel;

  /// No description provided for @defaultCategoryGiftsDonations.
  ///
  /// In en, this message translates to:
  /// **'Gifts & Donations'**
  String get defaultCategoryGiftsDonations;

  /// No description provided for @defaultCategoryPets.
  ///
  /// In en, this message translates to:
  /// **'Pets'**
  String get defaultCategoryPets;

  /// No description provided for @defaultCategoryHomeMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Home Maintenance'**
  String get defaultCategoryHomeMaintenance;

  /// No description provided for @defaultCategoryGovernmentContributions.
  ///
  /// In en, this message translates to:
  /// **'Government Contributions'**
  String get defaultCategoryGovernmentContributions;

  /// No description provided for @defaultCategoryTaxesFees.
  ///
  /// In en, this message translates to:
  /// **'Taxes & Fees'**
  String get defaultCategoryTaxesFees;

  /// No description provided for @defaultCategoryCreditCardPayments.
  ///
  /// In en, this message translates to:
  /// **'Credit Card Payments'**
  String get defaultCategoryCreditCardPayments;

  /// No description provided for @defaultCategoryLoanPayments.
  ///
  /// In en, this message translates to:
  /// **'Loan Payments'**
  String get defaultCategoryLoanPayments;

  /// No description provided for @defaultCategorySavings.
  ///
  /// In en, this message translates to:
  /// **'Savings & Investments'**
  String get defaultCategorySavings;

  /// No description provided for @cannotDeleteHasTransactions.
  ///
  /// In en, this message translates to:
  /// **'“{name}” has {transactions}, so it can’t be deleted.'**
  String cannotDeleteHasTransactions(String name, String transactions);

  /// No description provided for @cannotDeleteHideInstead.
  ///
  /// In en, this message translates to:
  /// **'You can hide it instead: its transactions are kept, and it’s left out of your lists. Bring it back anytime from the Categories page.'**
  String get cannotDeleteHideInstead;

  /// No description provided for @addBudget.
  ///
  /// In en, this message translates to:
  /// **'Add budget'**
  String get addBudget;

  /// No description provided for @newBudget.
  ///
  /// In en, this message translates to:
  /// **'New budget'**
  String get newBudget;

  /// No description provided for @budgetStartsIn.
  ///
  /// In en, this message translates to:
  /// **'This budget starts in {month} and carries over to the months after.'**
  String budgetStartsIn(String month);

  /// No description provided for @budgetCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Expense category'**
  String get budgetCategoryLabel;

  /// No description provided for @budgetChooseCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get budgetChooseCategory;

  /// No description provided for @budgetCategoryRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose an expense category.'**
  String get budgetCategoryRequired;

  /// No description provided for @budgetNoCategoriesLeft.
  ///
  /// In en, this message translates to:
  /// **'Every expense category already has a budget.'**
  String get budgetNoCategoriesLeft;

  /// No description provided for @allocateFunds.
  ///
  /// In en, this message translates to:
  /// **'Allocate funds'**
  String get allocateFunds;

  /// No description provided for @leftInMoneyBag.
  ///
  /// In en, this message translates to:
  /// **'Left in Money bag'**
  String get leftInMoneyBag;

  /// No description provided for @errorBudgetExists.
  ///
  /// In en, this message translates to:
  /// **'This category already has a budget.'**
  String get errorBudgetExists;

  /// No description provided for @deleteBudget.
  ///
  /// In en, this message translates to:
  /// **'Delete budget'**
  String get deleteBudget;

  /// No description provided for @deleteBudgetTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete budget?'**
  String get deleteBudgetTitle;

  /// No description provided for @deleteBudgetBody.
  ///
  /// In en, this message translates to:
  /// **'This deletes the “{name}” budget from {month} on. Its money goes back to the Money bag.'**
  String deleteBudgetBody(String name, String month);

  /// No description provided for @budgetDeletedPlainSnack.
  ///
  /// In en, this message translates to:
  /// **'Budget deleted.'**
  String get budgetDeletedPlainSnack;

  /// No description provided for @budgetDeletedSnack.
  ///
  /// In en, this message translates to:
  /// **'Budget deleted. {amount} went back to the Money bag.'**
  String budgetDeletedSnack(String amount);

  /// No description provided for @errorBudgetHasTransactions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{It has 1 transaction in {month}. Move or delete it first.} other{It has {count} transactions in {month}. Move or delete them first.}}'**
  String errorBudgetHasTransactions(int count, String month);

  /// No description provided for @cannotDeleteBudget.
  ///
  /// In en, this message translates to:
  /// **'Can’t delete budget'**
  String get cannotDeleteBudget;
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
      <String>['en', 'fil'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fil':
      return AppLocalizationsFil();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
