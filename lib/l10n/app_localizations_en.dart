// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Fundsy';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonOk => 'OK';

  @override
  String get commonClose => 'Close';

  @override
  String get commonTryAgain => 'Try again';

  @override
  String get commonSeeMore => 'See more';

  @override
  String get commonClear => 'Clear';

  @override
  String get commonSomethingWentWrong =>
      'Something went wrong. Please try again.';

  @override
  String get drawerAccount => 'Account';

  @override
  String get drawerPreferences => 'Preferences';

  @override
  String get drawerSecurity => 'Security';

  @override
  String get drawerPrivacyPolicy => 'Privacy Policy';

  @override
  String get logOut => 'Log out';

  @override
  String get logOutConfirmTitle => 'Log out?';

  @override
  String get logOutConfirmBody =>
      'Your latest changes are saved to your account first. Then your data is removed from this phone, and it all comes back when you log in again.';

  @override
  String get logOutFailed => 'Couldn’t log out. Please try again.';

  @override
  String get profileDetails => 'Details';

  @override
  String get profileName => 'Name';

  @override
  String get profileEmail => 'Email';

  @override
  String get profileEmailReadOnly => 'Your email can’t be changed.';

  @override
  String get profileNameRequired => 'Enter your name.';

  @override
  String get profileNameTooLong => 'Use 50 characters or fewer.';

  @override
  String get profileNameSaved => 'Name saved.';

  @override
  String get profileNameSaveFailed =>
      'Couldn’t save your name. Please try again.';

  @override
  String get profileLoadFailed => 'Couldn’t load your account.';

  @override
  String get profileMissing => 'No account details yet.';

  @override
  String get profileMissingMessage =>
      'Log out and log in again to set up your account.';

  @override
  String get profileManage => 'Manage';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountTitle => 'Delete your account?';

  @override
  String get deleteAccountBody =>
      'Everything you saved in Fundsy is erased, on every phone.';

  @override
  String get deleteAccountWarning => 'This can’t be undone.';

  @override
  String get deleteAccountConfirmWord => 'DELETE';

  @override
  String get deleteAccountOfflineTitle => 'You’re offline';

  @override
  String get deleteAccountOfflineBody =>
      'Connect to the internet to delete your account.';

  @override
  String get deleteAccountLogInTitle => 'Log in again first';

  @override
  String get deleteAccountLogInBody => 'To delete your account, log in again.';

  @override
  String get deleteAccountFailed =>
      'Couldn’t delete your account. Please try again.';

  @override
  String deleteAccountFailedReason(String reason) {
    return 'Couldn’t delete your account. $reason';
  }

  @override
  String get deleteAccountInProgress => 'Deleting your account…';

  @override
  String get resetData => 'Reset data';

  @override
  String get resetDataTitle => 'Reset all your data?';

  @override
  String get resetDataBody =>
      'Fundsy goes back to how it was when you started. You stay logged in.';

  @override
  String get resetDataWarning => 'This can’t be undone.';

  @override
  String get resetDataConfirmWord => 'RESET';

  @override
  String resetDataTypeToConfirm(String word) {
    return 'Type $word to confirm';
  }

  @override
  String get resetDataConfirm => 'Reset';

  @override
  String get resetDataInProgress => 'Resetting your data…';

  @override
  String get resetDataDone => 'Your data was reset.';

  @override
  String get resetDataFailed => 'Couldn’t reset your data. Please try again.';

  @override
  String get logOutUploading => 'Saving your latest changes…';

  @override
  String get logOutInProgress => 'Logging out…';

  @override
  String get waitAMomentHint => 'This may take a moment.';

  @override
  String get logOutUnsyncedTitle => 'Some changes aren’t saved yet';

  @override
  String logOutUnsyncedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes aren’t',
      one: '1 change isn’t',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'they will',
      one: 'it will',
    );
    String _temp2 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'them',
      one: 'it',
    );
    return '$_temp0 saved to your account yet. If you log out now, $_temp1 be lost. Connect to the internet and try again to keep $_temp2.';
  }

  @override
  String get logOutAnyway => 'Log out anyway';

  @override
  String get preferencesAppearance => 'Appearance';

  @override
  String get preferencesTheme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystemDescription => 'Follow your device’s setting.';

  @override
  String get preferencesLanguageAndRegion => 'Language & region';

  @override
  String get preferencesLanguage => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageFilipino => 'Filipino';

  @override
  String get preferencesCurrency => 'Currency';

  @override
  String get currencyPickerTitle => 'Choose a currency';

  @override
  String get currencySearchHint => 'Search by name, code or country';

  @override
  String currencyNoResults(String query) {
    return 'No currency matches “$query”.';
  }

  @override
  String get currencyChangeNote =>
      'Amounts aren’t converted when you change the currency: only the symbol changes.';

  @override
  String get preferencesNotifications => 'Notifications';

  @override
  String get notificationsEnabled => 'Enable notifications';

  @override
  String get notificationsEnabledDescription =>
      'Reminders for due dates, goals and scheduled transactions.';

  @override
  String get dailyReminder => 'Daily reminder to log expenses';

  @override
  String get dailyReminderDescription =>
      'A notification every day to record your expenses.';

  @override
  String get dailyReminderTime => 'Time';

  @override
  String get dailyReminderSaveFailed =>
      'Couldn’t save the daily reminder. Please try again.';

  @override
  String get preferencesSaveFailed =>
      'Couldn’t save your preferences. Please try again.';

  @override
  String get preferencesSync => 'Backup';

  @override
  String get syncOffline =>
      'You’re offline. Your changes are saved on this phone and will be backed up when you’re connected again.';

  @override
  String get syncChecking => 'Checking your connection…';

  @override
  String get syncUpToDate => 'Everything is backed up.';

  @override
  String get syncOfflinePending =>
      'You’re offline. Your changes will be backed up when you’re connected again.';

  @override
  String get syncUnavailable =>
      'Your changes are saved on this phone. Fundsy will back them up as soon as it can.';

  @override
  String get syncPushed => 'All your changes are backed up.';

  @override
  String get syncIdle =>
      'Your changes are saved on this phone and backed up automatically.';

  @override
  String get securityPassword => 'Password';

  @override
  String get changePassword => 'Change password';

  @override
  String get changePasswordDescription =>
      'Use at least 8 characters with uppercase and lowercase letters, a number and a special character.';

  @override
  String get currentPassword => 'Current password';

  @override
  String get newPassword => 'New password';

  @override
  String get confirmNewPassword => 'Confirm new password';

  @override
  String get currentPasswordRequired => 'Enter your current password.';

  @override
  String get passwordsDontMatch => 'Passwords don’t match.';

  @override
  String get passwordSameAsCurrent =>
      'Use a password different from your current one.';

  @override
  String get passwordChanged => 'Password changed.';

  @override
  String get twoFactorTitle => 'Two-factor authentication';

  @override
  String get twoFactorDescription =>
      'When you log in, we’ll email you a code to enter.';

  @override
  String get accessLogs => 'Access logs';

  @override
  String get accessLogsEmpty => 'No activity yet.';

  @override
  String get accessActionLogIn => 'Log in';

  @override
  String get accessActionOtpRequest => 'Verification code sent';

  @override
  String get accessActionLogOut => 'Log out';

  @override
  String get accessActionSync => 'Backup';

  @override
  String get accessStatusSuccess => 'Success';

  @override
  String get accessStatusFailed => 'Failed';

  @override
  String get accessLogTime => 'Time';

  @override
  String get accessLogAction => 'Action';

  @override
  String get accessLogDevice => 'Device';

  @override
  String get accessLogStatus => 'Status';

  @override
  String get activeSessions => 'Signed-in devices';

  @override
  String get sessionThisDevice => 'This device';

  @override
  String sessionLastActive(String time) {
    return 'Last active $time';
  }

  @override
  String sessionLogOutTitle(String device) {
    return 'Log out $device?';
  }

  @override
  String get sessionLogOutBody => 'That device will have to log in again.';

  @override
  String get sessionLoggedOut => 'Device logged out.';

  @override
  String get sessionsEmpty => 'No other devices are signed in.';

  @override
  String get reminderDailyTitle => 'Expenses';

  @override
  String get reminderDailyBody => 'Record your expenses today';

  @override
  String reminderPayBody(String account, String date) {
    return 'Pay your $account on or before $date';
  }

  @override
  String reminderPayLiabilityBody(String date) {
    return 'Pay your liability on or before $date';
  }

  @override
  String reminderGoalTitle(String goal) {
    return '$goal needs funding';
  }

  @override
  String reminderGoalBody(String goal, String date) {
    return 'Fund your $goal on or before $date to stay on track';
  }

  @override
  String get reminderTransferTitle => 'Transfer';

  @override
  String get reminderScheduledTransactionTitle => 'Scheduled transaction';

  @override
  String privacyLastUpdated(String date) {
    return 'Last updated: $date';
  }

  @override
  String get privacyToBeConfirmed => 'To be confirmed';

  @override
  String get privacyIntroTitle => 'About this policy';

  @override
  String get privacyIntroBody =>
      'This Privacy Policy explains what information Fundsy collects, where it is kept, how it is used (including by Fundsy\'s AI features) and the choices you have. Fundsy is developed by SquadCore [To be confirmed: registered business name and address].\nWe handle your personal information in line with the Data Privacy Act of 2012 (Republic Act No. 10173) of the Philippines and its implementing rules.';

  @override
  String get privacyCollectTitle => 'Information we collect';

  @override
  String get privacyCollectBody =>
      'Information you give us:\n• Your account: your name, your email address and your password. Your password is never kept on your phone, and Fundsy keeps it only in a scrambled form that can\'t be turned back into your password.\n• Your finances: your accounts (names, types, balances, credit limits, interest and loan details), transactions (amounts, dates and times, descriptions, notes, categories), transfers, categories, budgets, goals, scheduled transactions and reminders.\n• Your preferences: theme, language, currency and notification settings.\n• What you give the AI features: your chat messages, the text read from receipts you scan, and the assumptions and estimates you enter for a risk analysis.\n\nInformation created when you use Fundsy:\n• Access logs: log-ins (including failed attempts), verification code requests, log-outs and backups (at most one entry an hour for each phone), each with the time, whether it worked, and your phone\'s Fundsy and Android versions. We don\'t keep your IP address or your location in them.\n• Logged-in phones: one entry for each phone, with its Fundsy and Android versions and when it was last used.\n• Your AI use: how much of your daily chat allowance you\'ve used, and your latest risk analysis results.\n• Notifications sent to you, kept only on your phone.\n\nTo stop abuse, Fundsy counts repeated attempts (such as log-ins) for a short time. The internet address used to count them is kept only in scrambled form, and the count is deleted when the time is up.\nWe don\'t collect your contacts, your precise location, or your photos and other files.';

  @override
  String get privacyUseTitle => 'How we use your information';

  @override
  String get privacyUseBody =>
      'We use your information to:\n• show your balances, budgets, goals, reports, calendar and reminders;\n• back up your data and keep it the same on every phone you log in on;\n• run the AI features you choose to use: the chat assistant, receipt scanning and the risk analysis;\n• keep your account safe: verification codes, two-step log-in, access logs, logged-in phones and limits on repeated attempts;\n• email you about your account, such as verification codes. We don\'t send marketing emails.\n\nWe don\'t sell your information, share it for advertising, or use it to build advertising profiles.';

  @override
  String get privacyStorageTitle => 'Where your data is stored';

  @override
  String get privacyStorageBody =>
      'Fundsy works offline first. Everything you record is saved on your phone first, and the app works without an internet connection.\nWhen you\'re online, your changes are backed up in the background to Fundsy\'s online service, so they\'re safe and your other phones receive them. Fundsy\'s online service and its database are hosted by Render (render.com) in [To be confirmed: Render region, e.g. Singapore or Oregon, USA]. Only Fundsy\'s online service can reach the database. If it is hosted outside the Philippines, your data is transferred there and protected as this policy describes.\nYour preferences are saved on your phone and backed up the same way. The keys that keep you logged in are kept in your phone\'s secure storage.';

  @override
  String get privacyAiTitle => 'AI features';

  @override
  String get privacyAiBody =>
      'Fundsy\'s AI features go through Fundsy\'s own online service, which sends requests to DeepSeek, an AI company based in China, where your requests are processed. The app never sends your data to DeepSeek directly. Each feature sends only what it needs:\n• Chat assistant: your conversation (up to the last 20 messages) and a summary of your backed-up data: your name and currency, your accounts with their balances, your Money Bag, this month\'s budgets, your goals, your income and spending for the last 3 months, your 30 most recent transactions (date, description, amount, account and category) and your upcoming scheduled transactions. Your email address and your notes are not sent. Changes that aren\'t backed up yet aren\'t included.\n• Receipt scanning: the text read from the receipt on your phone, with the names and types of your open accounts and visible categories, so the AI can suggest which ones to use. The photo is never sent.\n• Risk analysis: the simulation runs on Fundsy\'s own online service, not at DeepSeek. DeepSeek receives only the results (scores, chances and amounts) and the names of the accounts, goals and categories involved, to write the explanations and recommendations. Your name and email address are not sent.\nRequests to DeepSeek carry a random Fundsy user ID, never your email address.\nFundsy doesn\'t store your chat messages or the AI\'s replies: it keeps only how much of your daily chat allowance you\'ve used, for 24 hours. Risk analysis results are kept for 30 days so you can see your latest one. Receipt suggestions are not stored.\n[To be confirmed: how long DeepSeek keeps API requests and whether it may use them to improve its models, from DeepSeek\'s current terms]\nAI answers can be wrong. They are suggestions, not financial advice, and Fundsy never changes your transactions or plans from an AI answer: you always confirm first.';

  @override
  String get privacyOnDeviceTitle => 'Processing on your device';

  @override
  String get privacyOnDeviceBody =>
      '• Receipt scanning: the text is read from the photo on your phone with Google ML Kit. The photo stays on your phone.\n• Statement import: CSV and PDF files are read on your phone. Only the transactions you confirm are saved (and backed up like any other transaction); the file itself isn\'t sent anywhere.\n• Voice typing (search and chat): your speech is turned into text by your phone\'s speech recognition service (for example, Google\'s on Android), which may process the audio under its own privacy policy. Fundsy receives only the text.\n• Reminders and earned interest are worked out and scheduled on your phone.\n• Fingerprint or face unlock is handled by your phone. Fundsy never receives your fingerprint or face.';

  @override
  String get privacySharingTitle => 'Sharing your information';

  @override
  String get privacySharingBody =>
      'We share your information only:\n• with the service providers that run Fundsy for us: Render (hosting and database), [To be confirmed: email service name] (sending verification codes) and DeepSeek (the AI features described above). Each receives only what it needs to do this;\n• when the law requires it, such as a valid court order;\n• with your consent.\nWe don\'t sell your information.';

  @override
  String get privacyRetentionTitle => 'How long we keep your data';

  @override
  String get privacyRetentionBody =>
      '• On your phone: your data stays until you delete it, log out or delete your account. Logging out backs up any unsaved changes, then erases Fundsy\'s data from that phone.\n• Your account and financial data in Fundsy\'s online backup: kept while your account exists. Deleting your account erases them right away, with your preferences, access logs, logged-in phones and risk analysis results. [To be confirmed: how long the hosting provider\'s database backups keep copies after that]\n• Access logs: 90 days.\n• Risk analysis results: 30 days.\n• Chat allowance: 24 hours. Chat messages aren\'t stored.\n• Verification codes: they stop working within minutes and are deleted after 1 day.\n• Logged-in phones: removed when you log out, or 30 days after the phone was last used.\n• Sign-ups whose email address is never verified: deleted after 7 days.\n• Counts of repeated attempts: deleted when their time is up.';

  @override
  String get privacySecurityTitle => 'How we protect your data';

  @override
  String get privacySecurityBody =>
      '• Data travels between the app and Fundsy\'s online service over an encrypted connection (HTTPS).\n• Passwords, verification codes and the keys that keep you logged in are kept only in scrambled form.\n• Each phone has its own log-in, which ends after 30 days without use. You can log out any phone from Security.\n• Your data is kept apart from other users\' data: Fundsy only ever reads and changes your own.\n• Only Fundsy\'s online service can reach the database. [To be confirmed: whether the hosting provider encrypts stored data]\n• Repeated attempts (log-ins, codes, AI requests) are limited.\n• Data on your phone is protected by your phone\'s own security, so use a screen lock. You can also turn on two-step log-in with an emailed code, lock Fundsy with your fingerprint, face or phone PIN, review your access logs, and log out phones you don\'t recognize.';

  @override
  String get privacyRightsTitle => 'Your rights';

  @override
  String get privacyRightsBody =>
      'Under the Data Privacy Act, you have the right to:\n• be informed about how your data is used (this policy);\n• access your data: everything you\'ve recorded is in the app, and you can ask us for a copy in a common format [To be confirmed: how to request it];\n• correct your data: edit your transactions, accounts and other entries, and your name in Account;\n• object and withdraw your consent: you can stop using the AI features at any time, or delete your account;\n• have your data erased: Delete account in Account erases it from your phone and from Fundsy\'s online backup;\n• file a complaint with the National Privacy Commission (privacy.gov.ph).';

  @override
  String get privacyPermissionsTitle => 'Device permissions';

  @override
  String get privacyPermissionsBody =>
      'Fundsy asks for a permission only when you use the feature that needs it, and works without it:\n• Camera and photos: to scan receipts.\n• Microphone and speech recognition: for voice typing in search and the chat.\n• Files: only the statement file you choose to import.\n• Notifications: for reminders. You can turn them off in Preferences.\n• Fingerprint or face unlock: for the app lock, if you turn it on in Security.\n• Internet: to back up your data and use the AI features.';

  @override
  String get privacyChildrenTitle => 'Children';

  @override
  String get privacyChildrenBody =>
      'Fundsy is not meant for children under [To be confirmed: minimum age], and we don\'t knowingly collect their information.';

  @override
  String get privacyChangesTitle => 'Changes to this policy';

  @override
  String get privacyChangesBody =>
      'When we change this policy, we\'ll update the date above and tell you in the app before the changes take effect.';

  @override
  String get privacyContactTitle => 'Contact us';

  @override
  String get privacyContactBody =>
      'For questions about your privacy or to exercise your rights, contact our Data Protection Officer at [To be confirmed: email address].';

  @override
  String get errorCheckEntries =>
      'Some details aren’t valid. Please check them and try again.';

  @override
  String get errorAccountTypeLocked => 'An account’s type can’t be changed.';

  @override
  String errorAccountHasTransactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'This account is used in $count transactions.',
      one: 'This account is used in 1 transaction.',
    );
    return '$_temp0';
  }

  @override
  String errorAccountHasSchedules(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'This account is used in $count scheduled transactions.',
      one: 'This account is used in 1 scheduled transaction.',
    );
    return '$_temp0';
  }

  @override
  String get errorCategoryTypeLocked => 'A category’s type can’t be changed.';

  @override
  String errorCategoryInTransactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'This category is used in $count transactions.',
      one: 'This category is used in 1 transaction.',
    );
    return '$_temp0';
  }

  @override
  String errorCategoryInSchedules(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'This category is used in $count scheduled transactions.',
      one: 'This category is used in 1 scheduled transaction.',
    );
    return '$_temp0';
  }

  @override
  String errorCategoryInEarnedInterest(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'This category is used by $count accounts’ earned interest.',
      one: 'This category is used by 1 account’s earned interest.',
    );
    return '$_temp0';
  }

  @override
  String get errorMoneyBagShort => 'There isn’t enough money in the money bag.';

  @override
  String get errorBudgetShort =>
      'This budget doesn’t have enough funds to move.';

  @override
  String get errorGoalShort => 'This goal doesn’t have enough funds to move.';

  @override
  String get errorOnlyExpenseBudgets =>
      'Only expense categories can be budgeted.';

  @override
  String errorAccountClosedForSchedules(String account) {
    return '$account is closed. Reopen it to schedule transactions.';
  }

  @override
  String get errorScheduleNeedsIncomeCategory =>
      'This needs an income category.';

  @override
  String get errorScheduleNeedsExpenseCategory =>
      'This needs an expense category.';

  @override
  String get errorTransferLegEdit =>
      'This is part of a transfer. Edit the transfer instead.';

  @override
  String get errorTransferLegDelete =>
      'This is part of a transfer. Delete the transfer instead.';

  @override
  String get errorTransactionKindLocked =>
      'This transaction’s type can’t be changed.';

  @override
  String get errorTransferWithinBudgetHasNoCategory =>
      'This transfer stays within the same side of the budget, so it has no category.';

  @override
  String get errorTransferAcrossBudgetNeedsCategory =>
      'This transfer moves money across the budget, so it needs a category.';

  @override
  String get errorLeavingBudgetNeedsExpense =>
      'Money leaving the budget needs an expense category.';

  @override
  String get errorEnteringBudgetNeedsIncome =>
      'Money entering the budget needs an income category.';

  @override
  String errorAccountClosedForTransactions(String account) {
    return '$account is closed. Reopen it to record transactions.';
  }

  @override
  String get errorAccountNotFound => 'This account doesn’t exist anymore.';

  @override
  String get errorCategoryNotFound => 'This category doesn’t exist anymore.';

  @override
  String get errorTransactionNotFound =>
      'This transaction or one of its accounts doesn’t exist anymore.';

  @override
  String get errorRecordNotFound => 'This item doesn’t exist anymore.';

  @override
  String get errorBudgetOrGoalNotFound =>
      'This budget or goal doesn’t exist anymore.';

  @override
  String get accountTypeCash => 'Cash';

  @override
  String get accountTypeCredit => 'Credit';

  @override
  String get accountTypeAsset => 'Asset';

  @override
  String get accountTypeLiability => 'Liability';

  @override
  String get accountTypeLoan => 'Loan';

  @override
  String get categoryTypeIncome => 'Income';

  @override
  String get categoryTypeExpense => 'Expense';

  @override
  String get goalTypeVariable => 'Variable';

  @override
  String get goalTypeFixed => 'Fixed';

  @override
  String get frequencyDaily => 'Daily';

  @override
  String get frequencyWeekly => 'Weekly';

  @override
  String get frequencyBiWeekly => 'Every two weeks';

  @override
  String get frequencySemiMonthly => 'Twice a month';

  @override
  String get frequencyMonthly => 'Monthly';

  @override
  String get frequencyQuarterly => 'Quarterly';

  @override
  String get frequencySemiAnnually => 'Semi-annually';

  @override
  String get frequencyAnnually => 'Annually';

  @override
  String get reportPeriodWeekShort => 'W';

  @override
  String get reportPeriodMonthShort => 'M';

  @override
  String get reportPeriodYearShort => 'Y';

  @override
  String get reportPeriodWeek => '1 week';

  @override
  String get reportPeriodMonth => '1 month';

  @override
  String get reportPeriodYear => '1 year';

  @override
  String get searchKindAccounts => 'Accounts';

  @override
  String get searchKindCategories => 'Categories';

  @override
  String get searchKindGoals => 'Goals';

  @override
  String get searchKindTransactions => 'Transactions';

  @override
  String get transactionTypeInflow => 'Inflow';

  @override
  String get transactionTypeOutflow => 'Outflow';

  @override
  String get transactionTypeTransfer => 'Transfer';

  @override
  String get transactionTypeIncome => 'Income';

  @override
  String get transactionTypeExpense => 'Expense';

  @override
  String get transactionSortNewestFirst => 'Newest first';

  @override
  String get transactionSortOldestFirst => 'Oldest first';

  @override
  String get transactionSortHighestAmount => 'Highest amount';

  @override
  String get transactionSortLowestAmount => 'Lowest amount';

  @override
  String get transactionPeriodUpcoming => 'Upcoming';

  @override
  String get transactionPeriodToday => 'Today';

  @override
  String get transactionPeriodYesterday => 'Yesterday';

  @override
  String get transactionPeriodThisWeek => 'This week';

  @override
  String get transactionPeriodLastWeek => 'Last week';

  @override
  String get transactionPeriodThisMonth => 'This month';

  @override
  String get transactionPeriodLastMonth => 'Last month';

  @override
  String get transactionPeriodLongAgo => 'A long time ago';

  @override
  String get comingSoon => 'This screen is coming soon.';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get navHome => 'Home';

  @override
  String get navAccounts => 'Accounts';

  @override
  String get navPlan => 'Plan';

  @override
  String get navTransactions => 'Transactions';

  @override
  String get addTransaction => 'Add transaction';

  @override
  String get search => 'Search';

  @override
  String get notifications => 'Notifications';

  @override
  String notificationsNew(String count) {
    return 'Notifications, $count new';
  }

  @override
  String get riskAnalysis => 'Risk Analysis';

  @override
  String get chat => 'Chat';

  @override
  String get pickADate => 'Pick a date';

  @override
  String get clearDate => 'Clear date';

  @override
  String get startingBalance => 'Starting balance';

  @override
  String get unknownAccount => 'Unknown account';

  @override
  String dateRangeFrom(String date) {
    return 'From $date';
  }

  @override
  String dateRangeUntil(String date) {
    return 'Until $date';
  }

  @override
  String get validationPreferredNameRequired => 'Preferred name is required.';

  @override
  String get validationNameTooShort => 'Name must be at least 2 characters.';

  @override
  String get validationEmailRequired => 'Email address is required.';

  @override
  String get validationEmailInvalid => 'Enter a valid email address.';

  @override
  String get validationPasswordRequired => 'Password is required.';

  @override
  String validationPasswordNeeds(String missing) {
    return 'Password needs: $missing.';
  }

  @override
  String get validationConfirmPassword => 'Please confirm your password.';

  @override
  String get validationPasswordsDontMatch => 'Passwords do not match.';

  @override
  String passwordRuleLength(String count) {
    return 'At least $count characters';
  }

  @override
  String get passwordRuleLowercase => 'One lowercase letter';

  @override
  String get passwordRuleUppercase => 'One uppercase letter';

  @override
  String get passwordRuleNumber => 'One number';

  @override
  String get passwordRuleSpecial => 'One special character';

  @override
  String get logInFailed => 'Couldn’t log in. Please try again.';

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String get logInSubtitle => 'Log in to continue managing your finances.';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get passwordLabel => 'Password';

  @override
  String get enterPasswordHint => 'Enter your password';

  @override
  String get logIn => 'Log in';

  @override
  String get noAccountPrompt => 'Don’t have an account?';

  @override
  String get signUp => 'Sign up';

  @override
  String get signUpStepNameTitle => 'What should we call you?';

  @override
  String get signUpStepNameSubtitle => 'Enter the name you’d like us to use.';

  @override
  String get signUpStepEmailTitle => 'What’s your email?';

  @override
  String get signUpStepEmailSubtitle => 'You’ll use it to log in to Fundsy.';

  @override
  String get signUpStepPasswordTitle => 'Create a password';

  @override
  String get signUpStepPasswordSubtitle =>
      'Make it strong to keep your finances safe.';

  @override
  String get signUpStepConfirmTitle => 'Confirm your password';

  @override
  String get signUpStepConfirmSubtitle =>
      'Type your password again to make sure it matches.';

  @override
  String signUpPrivacyAgreement(String policy) {
    return 'By signing up to Fundsy, you agree to the app\'s $policy.';
  }

  @override
  String get signUpFailed => 'Couldn’t sign up. Please try again.';

  @override
  String get back => 'Back';

  @override
  String get next => 'Next';

  @override
  String get preferredName => 'Preferred name';

  @override
  String get preferredNameHint => 'e.g. Alex';

  @override
  String get createPasswordHint => 'Create a password';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get reenterPasswordHint => 'Re-enter your password';

  @override
  String stepOf(String current, String total) {
    return 'Step $current of $total';
  }

  @override
  String get onboardingTitle => 'Your money, in control.';

  @override
  String get onboardingSubtitle => 'Budget, plan and stay ahead of risks.';

  @override
  String get getStarted => 'Get started';

  @override
  String get haveAccountPrompt => 'Already have an account?';

  @override
  String ordinal(String n) {
    return '${n}th';
  }

  @override
  String get commonAdd => 'Add';

  @override
  String get commonNext => 'Next';

  @override
  String get commonBack => 'Back';

  @override
  String get commonName => 'Name';

  @override
  String get commonIcon => 'Icon';

  @override
  String get commonCustom => 'Custom';

  @override
  String get chooseAnIcon => 'Choose an icon';

  @override
  String get validationEnterAmount => 'Enter an amount.';

  @override
  String get validationValidAmount => 'Enter a valid amount.';

  @override
  String get validationPositiveAmount => 'Enter a positive amount.';

  @override
  String get validationGreaterThanZero => 'Must be greater than zero.';

  @override
  String get validationEnterRate => 'Enter a rate, e.g. 2.5.';

  @override
  String get validationPercentRange => 'Must be between 0 and 100.';

  @override
  String get validationChooseDay => 'Choose a day.';

  @override
  String get rateHint => 'e.g. 2.5';

  @override
  String get semiMonthlyFirstAndFifteenth => '1st and 15th day of the month';

  @override
  String get semiMonthlyFifteenthAndLast => '15th and last day of the month';

  @override
  String get paymentDays => 'Payment days';

  @override
  String get firstDay => 'First day';

  @override
  String get secondDay => 'Second day';

  @override
  String get lastDay => 'Last day';

  @override
  String get stepOneOfTwo => 'Step 1 of 2';

  @override
  String get stepTwoOfTwo => 'Step 2 of 2';

  @override
  String get reminderBeforeDue => 'Get a notification before it’s due.';

  @override
  String get accountOptionCashTitle => 'Cash or Bank Account';

  @override
  String get accountOptionCashDescription =>
      'Your physical cash, digital wallet, or bank account.';

  @override
  String get accountOptionCreditDescription => 'Your credit card.';

  @override
  String get accountOptionLiabilityDescription => 'Things that you owe.';

  @override
  String get accountOptionLoanDescription => 'Your bank loans.';

  @override
  String get includeOnBudget => 'Include on budget';

  @override
  String get includeOnBudgetOnDescription =>
      'Income here goes to your money bag, and its spending counts in your budgets.';

  @override
  String get includeOnBudgetOffDescription =>
      'Counted in your net worth only, not in your budget.';

  @override
  String get includeOnBudgetLocked =>
      'Chosen when the account was added. It can’t be changed.';

  @override
  String get dayCountActual360 => 'Interest is calculated on a 360-day year.';

  @override
  String get dayCountActual365 => 'Interest is calculated on a 365-day year.';

  @override
  String get dayCountActualActual =>
      'Interest is calculated on the actual number of days in the year.';

  @override
  String get editAccount => 'Edit account';

  @override
  String get newAccount => 'New account';

  @override
  String get accountTypeQuestion => 'What kind of account is it?';

  @override
  String get accountDetails => 'Account details';

  @override
  String accountTypeDetails(String type) {
    return '$type details';
  }

  @override
  String get accountNameHintCash => 'e.g. Wallet';

  @override
  String get accountNameHintCredit => 'e.g. BDO Credit Card';

  @override
  String get accountNameHintAsset => 'e.g. Retirement Fund';

  @override
  String get accountNameHintLiability => 'e.g. Owed to Mom';

  @override
  String get accountNameHintLoan => 'e.g. Car Loan';

  @override
  String get accountNameRequired => 'Enter an account name.';

  @override
  String get startingBalanceBorrowed => 'Starting balance (amount borrowed)';

  @override
  String get startingBalanceOwedHint => 'Amount you owe, e.g. 5,000.00';

  @override
  String get amountHint => 'e.g. 5,000.00';

  @override
  String get earnsInterest => 'Earns interest';

  @override
  String get earnsInterestOnDescription =>
      'Interest is recorded automatically every payout. Turn off to pause it; your interest details are kept.';

  @override
  String get earnsInterestOffDescription =>
      'Turn on for savings or checking accounts that pay interest. It’s recorded automatically every payout.';

  @override
  String get interestRateLabel => 'Interest rate (% per year)';

  @override
  String get withholdingTaxLabel => 'Withholding tax (%)';

  @override
  String get withholdingTaxHint => 'e.g. 20';

  @override
  String get requiredDailyBalance => 'Required daily balance to earn interest';

  @override
  String get requiredDailyBalanceHint => 'e.g. 10,000.00 (0 if none)';

  @override
  String get dayCountConvention => 'Day count convention';

  @override
  String get payoutCycle => 'Payout cycle';

  @override
  String get payoutCycleHint => 'How often interest is paid';

  @override
  String get payoutCycleRequired => 'Choose a payout cycle.';

  @override
  String get interestStartsOn => 'Interest starts on';

  @override
  String get interestStartsOnHint => 'Payout periods count from this date';

  @override
  String get interestStartRequired => 'Pick the date interest starts.';

  @override
  String get categoriesLoadFailed => 'Couldn’t load your categories.';

  @override
  String get interestCategory => 'Interest category';

  @override
  String get interestCategoryNeedsIncome =>
      'Earned interest is recorded as income. Add an income category first.';

  @override
  String get addIncomeCategory => 'Add income category';

  @override
  String get interestCategoryMissing =>
      'Add an income category for earned interest.';

  @override
  String get interestCategoryHint => 'Income category for interest';

  @override
  String get chooseIncomeCategory => 'Choose an income category.';

  @override
  String get creditLimit => 'Credit limit';

  @override
  String get statementDay => 'Statement day';

  @override
  String dayOfMonth(String day) {
    return '$day of the month';
  }

  @override
  String get statementDayHint => 'Day your statement is generated';

  @override
  String get statementDayRequired => 'Choose the statement day.';

  @override
  String get paymentGracePeriod => 'Payment grace period';

  @override
  String graceDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days after the statement',
      one: '1 day after the statement',
    );
    return '$_temp0';
  }

  @override
  String get gracePeriodHint => 'Days until payment is due';

  @override
  String get gracePeriodRequired => 'Choose the grace period.';

  @override
  String get reminderCreditDue =>
      'Get a notification before your credit card bill is due.';

  @override
  String get dueDateOptional => 'Due date (optional)';

  @override
  String get dueDateHint => 'When it must be paid';

  @override
  String get loanStartDate => 'Loan start date';

  @override
  String get loanStartDateHint => 'When the loan was released';

  @override
  String get loanStartRequired => 'Pick the loan’s start date.';

  @override
  String get contractualRate => 'Annual contractual rate (%)';

  @override
  String get contractualRateHint => 'e.g. 12';

  @override
  String get loanTermMonths => 'Loan term (months)';

  @override
  String get loanTermRequired => 'Enter the loan term in months.';

  @override
  String get loanTermMin => 'Must be at least one month.';

  @override
  String get paymentCycle => 'Payment cycle';

  @override
  String get paymentCycleHint => 'How often you pay';

  @override
  String get paymentCycleRequired => 'Choose a payment cycle.';

  @override
  String get reminderEachPayment =>
      'Get a notification before each payment is due.';

  @override
  String transferDescription(String source, String destination) {
    return 'Transfer from $source to $destination';
  }

  @override
  String get accountFallback => 'account';

  @override
  String get accountsAndCategoriesLoadFailed =>
      'Couldn’t load your accounts and categories.';

  @override
  String get editScheduledTransaction => 'Edit scheduled transaction';

  @override
  String get editTransaction => 'Edit transaction';

  @override
  String get newScheduledTransaction => 'New scheduled transaction';

  @override
  String get newTransaction => 'New transaction';

  @override
  String get schedule => 'Schedule';

  @override
  String get dateLabel => 'Date';

  @override
  String get timeLabel => 'Time';

  @override
  String get amountLabel => 'Amount';

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String get noteHint => 'Add more details';

  @override
  String get reminderBeforePosts => 'Get a notification before it posts.';

  @override
  String get postingDays => 'Posting days';

  @override
  String get endsOnOptional => 'Ends on (optional)';

  @override
  String get endsOnHint => 'Repeats until you stop it';

  @override
  String get endsOnAfterStart => 'Pick a date on or after the first one.';

  @override
  String get accountLabel => 'Account';

  @override
  String get addInflowAccountFirst => 'Add a cash or asset account first.';

  @override
  String get addOutflowAccountFirst =>
      'Add a cash, credit or asset account first.';

  @override
  String get descriptionLabel => 'Description';

  @override
  String get fromLabel => 'From';

  @override
  String get toLabel => 'To';

  @override
  String get addAccountFirst => 'Add an account first.';

  @override
  String get addAnotherAccount => 'Add another account to transfer to.';

  @override
  String get leavingBudgetNeedsCategory =>
      'Money leaving your budget needs to be categorized.';

  @override
  String get enteringBudgetNeedsCategory =>
      'Money entering your budget needs to be categorized.';

  @override
  String repeatsCycle(String cycle) {
    return 'Repeats $cycle';
  }

  @override
  String get repeat => 'Repeat';

  @override
  String scheduledOnce(String date) {
    return 'Scheduled: it’s recorded automatically on $date.';
  }

  @override
  String scheduledRepeats(String cycle, String date) {
    return 'Repeats $cycle, starting $date. Each one is recorded automatically.';
  }

  @override
  String get doesntRepeat => 'Doesn’t repeat';

  @override
  String get recordedOnce => 'Recorded once, on the date you picked.';

  @override
  String get startingBalanceNoteInflow =>
      'Starting balance (money you had). Its account and direction can’t be changed.';

  @override
  String get startingBalanceNoteOutflow =>
      'Starting balance (money you owed). Its account and direction can’t be changed.';

  @override
  String get addAccount => 'Add account';

  @override
  String get pickAnAccount => 'Pick an account.';

  @override
  String closedSuffix(String name) {
    return '$name · Closed';
  }

  @override
  String hiddenSuffix(String name) {
    return '$name · Hidden';
  }

  @override
  String get selectHint => 'Select';

  @override
  String get categoryLabel => 'Category';

  @override
  String get addIncomeCategoryFirst => 'Add an income category first.';

  @override
  String get addExpenseCategoryFirst => 'Add an expense category first.';

  @override
  String get addCategory => 'Add category';

  @override
  String get pickACategory => 'Pick a category.';

  @override
  String get pickIncomeCategory => 'Pick an income category.';

  @override
  String get pickExpenseCategory => 'Pick an expense category.';

  @override
  String get kindAsset => 'Asset';

  @override
  String get kindBankAccount => 'Bank Account';

  @override
  String get kindCashOnHand => 'Cash on hand';

  @override
  String get kindEWallet => 'E-Wallet';

  @override
  String get kindCreditCard => 'Credit card';

  @override
  String get kindLiability => 'Liability';

  @override
  String get kindLoan => 'Loan';

  @override
  String get outstandingBalance => 'Outstanding balance';

  @override
  String get currentBalance => 'Current balance';

  @override
  String percentUsed(String percent) {
    return '$percent% used';
  }

  @override
  String amountRemaining(String amount) {
    return '$amount remaining';
  }

  @override
  String get netWorth => 'Net Worth';

  @override
  String get assets => 'Assets';

  @override
  String get liabilities => 'Liabilities';

  @override
  String get netWorthLoadFailed => 'Couldn’t load your net worth.';

  @override
  String get accountsLoadFailed => 'Couldn’t load your accounts.';

  @override
  String get noAccountsYet => 'No accounts yet';

  @override
  String get noAccountsMessage =>
      'Tap “Add account” to add your cash, cards, assets or debts.';

  @override
  String get onBudget => 'On-budget';

  @override
  String get excludedOnBudget => 'Excluded on budget';

  @override
  String get closedSection => 'Closed';

  @override
  String get closeAccount => 'Close account';

  @override
  String get reopenAccount => 'Reopen account';

  @override
  String get closeAccountBody =>
      'Closed accounts stop appearing in forms. Their transactions are kept, and you can reopen the account later.';

  @override
  String get reopenAccountBody => 'The account will appear in forms again.';

  @override
  String get close => 'Close';

  @override
  String get reopen => 'Reopen';

  @override
  String get accountClosed => 'Account closed.';

  @override
  String get accountReopened => 'Account reopened.';

  @override
  String get deleteAccountRecordTitle => 'Delete account';

  @override
  String get deleteAccountRecordBody =>
      'Are you sure you want to delete this account? This can’t be undone.';

  @override
  String get accountDeleted => 'Account deleted.';

  @override
  String get cantDeleteAccount => 'Can’t delete account';

  @override
  String cantDeleteAccountBody(String reason) {
    return '$reason You can close the account instead to hide it from forms.';
  }

  @override
  String get tabTransactions => 'Transactions';

  @override
  String get tabAmortization => 'Amortization';

  @override
  String get importLabel => 'Import';

  @override
  String get importTooltip => 'Import bank statement (CSV or PDF)';

  @override
  String get moreActions => 'More actions';

  @override
  String get more => 'More';

  @override
  String get sortTransactions => 'Sort transactions';

  @override
  String get ascending => 'Ascending';

  @override
  String get descending => 'Descending';

  @override
  String get sort => 'Sort';

  @override
  String get transactionsLoadFailed => 'Couldn’t load transactions.';

  @override
  String get noTransactionsYet => 'No transactions yet';

  @override
  String get accountTransactionsEmpty =>
      'Transactions posted to this account will show up here.';

  @override
  String get transactionWord => 'Transaction';

  @override
  String get scheduleLoadFailed => 'Couldn’t load the schedule.';

  @override
  String get noPaymentSchedule => 'No payment schedule';

  @override
  String get payments => 'Payments';

  @override
  String paymentsProgress(String paid, String total, String amount) {
    return '$paid of $total payments made · $amount paid';
  }

  @override
  String paymentNumber(String number) {
    return 'Payment $number';
  }

  @override
  String paymentNumberPaid(String number) {
    return 'Payment $number · Paid';
  }

  @override
  String get goalVariableDescription =>
      'The contribution amount is varied and inconsistent.';

  @override
  String get goalFixedDescription =>
      'The contribution amount is fixed with a consistent schedule.';

  @override
  String get editGoal => 'Edit goal';

  @override
  String get newGoal => 'New goal';

  @override
  String get goalTypeQuestion => 'What kind of goal is it?';

  @override
  String goalTypeGoal(String type) {
    return '$type goal';
  }

  @override
  String get goalDetails => 'Goal details';

  @override
  String goalTypeGoalDetails(String type) {
    return '$type goal details';
  }

  @override
  String get goalNameHint => 'e.g. Emergency Fund';

  @override
  String get goalNameRequired => 'Enter a goal name.';

  @override
  String get targetAmount => 'Target amount';

  @override
  String get targetAmountRequired => 'Enter the target amount.';

  @override
  String get startDate => 'Start date';

  @override
  String get startDateHint => 'When contributions start';

  @override
  String get startDateRequired => 'Pick when contributions start.';

  @override
  String get goalTermMonths => 'Goal term (months)';

  @override
  String get goalTermRequired => 'Enter the goal term in months.';

  @override
  String get contributionPeriod => 'Contribution period';

  @override
  String get contributionPeriodHint => 'How often you contribute';

  @override
  String get contributionPeriodRequired => 'Choose a contribution period.';

  @override
  String get contributionDays => 'Contribution days';

  @override
  String get reminderEachContribution =>
      'Get a notification before each contribution is due.';

  @override
  String get goalLabel => 'Goal';

  @override
  String get errorGoalNotFound => 'This goal doesn’t exist anymore.';

  @override
  String get goalNoFunds => 'This goal has no funds to move.';

  @override
  String get fundsMoved => 'Funds moved.';

  @override
  String get goalMarkedAchieved => 'Goal marked as achieved.';

  @override
  String get goalMarkedNotAchieved => 'Goal marked as not achieved.';

  @override
  String get deleteGoal => 'Delete goal';

  @override
  String deleteGoalWithFunds(String name, String amount) {
    return 'Delete “$name”? Its $amount in funds goes back to the money bag.';
  }

  @override
  String deleteGoalBody(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get goalDeleted => 'Goal deleted.';

  @override
  String get achieved => 'Achieved';

  @override
  String get totalFunded => 'Total funded';

  @override
  String get leftToReachGoal => 'Left to reach goal';

  @override
  String get moveFunds => 'Move funds';

  @override
  String get markAchieved => 'Mark achieved';

  @override
  String get markAsNotAchieved => 'Mark as not achieved';

  @override
  String get markAsAchieved => 'Mark as achieved';

  @override
  String get contributionSchedule => 'Contribution schedule';

  @override
  String contributionProgress(
    String funded,
    String total,
    String amount,
    String period,
  ) {
    return '$funded of $total contributions funded · $amount per $period period';
  }

  @override
  String contributionNumber(String number) {
    return 'Contribution $number';
  }

  @override
  String contributionNumberFunded(String number) {
    return 'Contribution $number · Funded';
  }

  @override
  String timeMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String timeHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String timeDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String timeWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks',
      one: '1 week',
    );
    return '$_temp0';
  }

  @override
  String timeMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String timeYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String timeLeft(String time) {
    return '$time left';
  }

  @override
  String get dueNow => 'Due now';

  @override
  String get scheduledTransaction => 'Scheduled transaction';

  @override
  String get scheduledFinishedOrMissing =>
      'This scheduled transaction has finished or doesn’t exist anymore.';

  @override
  String get scheduledMissing =>
      'This scheduled transaction doesn’t exist anymore.';

  @override
  String get deleteScheduledTransaction => 'Delete scheduled transaction';

  @override
  String get deleteScheduledBody =>
      'It won’t post again. Transactions it already recorded are kept.';

  @override
  String editEarnedInterestOn(String account) {
    return 'Edit earned interest on $account';
  }

  @override
  String get earnedInterest => 'Earned interest';

  @override
  String get oneTime => 'One-time';

  @override
  String paidCycle(String cycle) {
    return 'Paid $cycle';
  }

  @override
  String get paidFrom => 'Paid from';

  @override
  String get paidTo => 'Paid to';

  @override
  String get dueDate => 'Due date';

  @override
  String get postsAt => 'Posts at';

  @override
  String get firstDate => 'First date';

  @override
  String get ends => 'Ends';

  @override
  String get never => 'Never';

  @override
  String get paidBy => 'Paid by';

  @override
  String get interest => 'Interest';

  @override
  String get period => 'Period';

  @override
  String get rate => 'Rate';

  @override
  String ratePerYear(String rate) {
    return '$rate% a year';
  }

  @override
  String get dayCount => 'Day count';

  @override
  String get grossInterest => 'Gross interest';

  @override
  String get estimatedFromBalance => 'Estimated from the current balance';

  @override
  String get withholdingTax => 'Withholding tax';

  @override
  String get interestStatement => 'INTEREST STATEMENT';

  @override
  String get scheduledTransactionCaps => 'SCHEDULED TRANSACTION';

  @override
  String get descriptionCaps => 'DESCRIPTION';

  @override
  String get amountCaps => 'AMOUNT';

  @override
  String get netInterest => 'Net interest';

  @override
  String get total => 'Total';

  @override
  String inTime(String time) {
    return 'in $time';
  }

  @override
  String get shortly => 'shortly';

  @override
  String creditedAutomatically(String when) {
    return 'Credited automatically $when. The final amount is calculated on the due date.';
  }

  @override
  String recordedAutomatically(String when) {
    return 'Recorded automatically $when.';
  }

  @override
  String estimatedSuffix(String label) {
    return '$label · Estimated';
  }

  @override
  String get transaction => 'Transaction';

  @override
  String get deleteTransfer => 'Delete transfer';

  @override
  String get deleteTransaction => 'Delete transaction';

  @override
  String get deleteTransferBody =>
      'Both sides of this transfer will be deleted and the balances of both accounts updated. This can’t be undone.';

  @override
  String get deleteTransactionBody =>
      'Are you sure you want to delete this transaction? This can’t be undone.';

  @override
  String get transferDeleted => 'Transfer deleted.';

  @override
  String get transactionDeleted => 'Transaction deleted.';

  @override
  String get editTransfer => 'Edit transfer';

  @override
  String get recordedBy => 'Recorded by';

  @override
  String get note => 'Note';

  @override
  String reference(String id) {
    return 'Ref. $id';
  }

  @override
  String get scheduledTransactions => 'Scheduled transactions';

  @override
  String estimatedCycle(String cycle) {
    return '$cycle · Estimated';
  }

  @override
  String get scheduledLoadFailed =>
      'Couldn’t load your scheduled transactions.';

  @override
  String get nothingScheduled => 'Nothing scheduled';

  @override
  String get nothingScheduledBody =>
      'Pick a future date or a repeat cycle when you add a transaction, and it will show here.';

  @override
  String get budget => 'Budget';

  @override
  String get budgetCategoryMissing =>
      'This budget’s category doesn’t exist anymore.';

  @override
  String get budgetNoFundsToMove =>
      'This budget has no funds this month to move.';

  @override
  String get hideCategoryTitle => 'Hide category?';

  @override
  String get hideCategoryBody =>
      'It will disappear from Budgets, but its transactions are kept. To bring it back, tap the eye icon on the Categories page.';

  @override
  String get hide => 'Hide';

  @override
  String get categoryHiddenSnack =>
      'Category hidden. Unhide it with the eye icon in Categories.';

  @override
  String get categoryDeleted => 'Category deleted.';

  @override
  String budgetMonthSubtitle(String month) {
    return 'Budget · $month';
  }

  @override
  String get fundedThisMonth => 'Funded this month';

  @override
  String get spent => 'Spent';

  @override
  String get hideCategory => 'Hide category';

  @override
  String get editCategory => 'Edit category';

  @override
  String get deleteCategory => 'Delete category';

  @override
  String get transactions => 'Transactions';

  @override
  String get noTransactions => 'No transactions';

  @override
  String nothingSpentIn(String month) {
    return 'Nothing was spent in this category in $month.';
  }

  @override
  String get releaseToMoneyBag => 'Release to money bag';

  @override
  String get moneyBag => 'Money bag';

  @override
  String onlyInMoneyBag(String amount) {
    return 'Only $amount is in the money bag.';
  }

  @override
  String onlyCanBeMoved(String amount) {
    return 'Only $amount can be moved.';
  }

  @override
  String get fundBudgetOrGoal => 'Fund a budget or goal';

  @override
  String moneyBagAvailable(String amount, String month) {
    return '$amount in the money bag · budgets are funded for $month';
  }

  @override
  String availableToMove(String amount) {
    return '$amount available to move';
  }

  @override
  String get moveTo => 'Move to';

  @override
  String get chooseDestination => 'Choose where the money goes.';

  @override
  String get noBudgetsOrGoals => 'No budgets or goals yet';

  @override
  String get chooseBudgetOrGoal => 'Choose a budget or goal';

  @override
  String get fund => 'Fund';

  @override
  String get move => 'Move';

  @override
  String get noMatchingTransactions => 'No matching transactions';

  @override
  String get noMatchingTransactionsBody =>
      'Try changing or clearing your filters.';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get filterTransactions => 'Filter transactions';

  @override
  String get filter => 'Filter';

  @override
  String filterCount(String count) {
    return 'Filter ($count)';
  }

  @override
  String get removeFilter => 'Remove filter';

  @override
  String get clearAll => 'Clear all';

  @override
  String get yourTransactionsLoadFailed => 'Couldn’t load your transactions.';

  @override
  String get typeLabel => 'Type';

  @override
  String get allTypes => 'All types';

  @override
  String get allAccounts => 'All accounts';

  @override
  String accountClosedSuffix(String name) {
    return '$name · Closed';
  }

  @override
  String get allCategories => 'All categories';

  @override
  String get dateRange => 'Date range';

  @override
  String get anyDate => 'Any date';

  @override
  String get clearDates => 'Clear dates';

  @override
  String get reset => 'Reset';

  @override
  String get apply => 'Apply';

  @override
  String budgetFundingLine(String funded, String sign, String carry) {
    return '$funded funded $sign $carry from last month';
  }

  @override
  String get overspent => 'Overspent';

  @override
  String get left => 'Left';

  @override
  String get overdraft => 'Overdraft';

  @override
  String get rolledOver => 'Rolled over';

  @override
  String targetAmountLine(String amount) {
    return '$amount target amount';
  }

  @override
  String achievedSuffix(String text) {
    return '$text · Achieved';
  }

  @override
  String get moneyBagTitle => 'Money Bag';

  @override
  String get loadFailedTryAgain => 'Couldn’t load. Try again';

  @override
  String get fundsAssigned => 'Funds assigned.';

  @override
  String get budgets => 'Budgets';

  @override
  String get goals => 'Goals';

  @override
  String get budgetsLoadFailed => 'Couldn’t load your budgets.';

  @override
  String get noBudgetsYet => 'No budgets yet';

  @override
  String get noBudgetsYetBody =>
      'Tap “Add budget” to set aside money for an expense category. A budget carries over to the months after.';

  @override
  String get addGoal => 'Add goal';

  @override
  String get goalsLoadFailed => 'Couldn’t load your goals.';

  @override
  String get noGoalsYet => 'No goals yet';

  @override
  String get noGoalsYetBody => 'Tap “Add goal” to start saving for something.';

  @override
  String get noTransactionsYetBody =>
      'Tap + to record money coming in, going out, or moving between your accounts.';

  @override
  String get fundedLabel => 'Funded';

  @override
  String get income => 'Income';

  @override
  String get expense => 'Expense';

  @override
  String get noIncomeOrExpenses => 'No income or expenses yet.';

  @override
  String get incomeExpenseLoadFailed =>
      'Couldn’t load your incomes and expenses.';

  @override
  String get incomesVsExpenses => 'Incomes vs Expenses';

  @override
  String noSpendingPeriod(String period) {
    return 'No spending $period.';
  }

  @override
  String noSpendingPeriodYet(String period) {
    return 'No spending $period yet.';
  }

  @override
  String get periodThisWeek => 'this week';

  @override
  String get periodThisMonth => 'this month';

  @override
  String get periodThisYear => 'this year';

  @override
  String get spendingLoadFailed => 'Couldn’t load your spending.';

  @override
  String get mostSpentCategories => 'Most Spent Categories';

  @override
  String get budgetSeries => 'Budget';

  @override
  String get actual => 'Actual';

  @override
  String get addExpenseCategoryToCompare =>
      'Add an expense category to compare budgets with spending.';

  @override
  String get nothingFundedOrSpent => 'Nothing funded or spent this month.';

  @override
  String get budgetsVsActuals => 'Budgets vs Actuals';

  @override
  String get categories => 'Categories';

  @override
  String shareOfSpending(String percent) {
    return '$percent of spending';
  }

  @override
  String totalSpentAmount(String amount) {
    return 'Total spent $amount';
  }

  @override
  String get noSpending => 'No spending';

  @override
  String get totalSpent => 'Total spent';

  @override
  String deleteCategoryNamed(String name) {
    return 'Delete “$name”?';
  }

  @override
  String deleteCategoryNamedFunds(String name) {
    return 'Delete “$name”? Any funds in its budget go back to the money bag.';
  }

  @override
  String transactionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions',
      one: '1 transaction',
    );
    return '$_temp0';
  }

  @override
  String get newCategory => 'New category';

  @override
  String get categoryNameHint => 'e.g. Groceries';

  @override
  String get enterCategoryName => 'Enter a category name.';

  @override
  String get chooseAnIconError => 'Choose an icon.';

  @override
  String get categoryMissing => 'This category doesn’t exist anymore.';

  @override
  String noCategoriesOfType(String type) {
    return 'No $type categories';
  }

  @override
  String get tapPlusToAdd => 'Tap + to add one.';

  @override
  String get showCategory => 'Show category';

  @override
  String get deleteCategoryConfirm =>
      'Are you sure you want to delete this category?';

  @override
  String get cannotDeleteCategory => 'Can’t delete category';

  @override
  String get select => 'Select';

  @override
  String get chooseIcon => 'Choose icon';

  @override
  String get voiceUnavailable =>
      'Voice search isn’t available. Allow Fundsy to use the microphone and try again.';

  @override
  String get voiceStopped => 'Voice search stopped. Try again.';

  @override
  String get voiceNoMatch =>
      'Didn’t catch that. Tap the microphone and try again.';

  @override
  String get voiceAllowMic =>
      'Allow microphone access for Fundsy to search by voice.';

  @override
  String get voiceNeedsConnection =>
      'Voice search needs an internet connection.';

  @override
  String get listeningEllipsis => 'Listening…';

  @override
  String get searchFundsy => 'Search Fundsy';

  @override
  String get stopListening => 'Stop listening';

  @override
  String get searchByVoice => 'Search by voice';

  @override
  String get searchLoadFailed => 'Couldn’t load your data to search.';

  @override
  String get searchListeningHint =>
      'Listening… say a name, a description, an amount or a date.';

  @override
  String get searchIdleHint =>
      'Search accounts, categories, goals and transactions by name, description, note, amount or date.';

  @override
  String get noMatchesYet => 'No matches yet.';

  @override
  String noResultsFor(String query) {
    return 'No results for “$query”.';
  }

  @override
  String allCount(String count) {
    return 'All ($count)';
  }

  @override
  String labelCount(String label, String count) {
    return '$label ($count)';
  }

  @override
  String get hidden => 'Hidden';

  @override
  String get listening => 'Listening';

  @override
  String get calendar => 'Calendar';

  @override
  String get inflowThisMonth => 'Inflow this month';

  @override
  String get outflowThisMonth => 'Outflow this month';

  @override
  String inAmount(String amount) {
    return 'In: $amount';
  }

  @override
  String outAmount(String amount) {
    return 'Out: $amount';
  }

  @override
  String get tapDayForAmounts => 'Tap a day for exact amounts.';

  @override
  String get monthLoadFailed => 'Couldn’t load this month.';

  @override
  String get upcomingLoadFailed => 'Couldn’t load your upcoming transactions.';

  @override
  String get upcoming => 'Upcoming';

  @override
  String get seeAll => 'See all';

  @override
  String get onDueDate => 'On the due date';

  @override
  String daysBeforeDue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days before the due date',
      one: '1 day before the due date',
    );
    return '$_temp0';
  }

  @override
  String get reminderDefaultDescription =>
      'Get a notification before it’s due.';

  @override
  String get setAReminder => 'Set a reminder';

  @override
  String get remindMe => 'Remind me';

  @override
  String get noNotificationsYet =>
      'No notifications yet. Reminders you set show up here once they’re delivered.';

  @override
  String get notificationsLoadFailed => 'Couldn’t load your notifications.';

  @override
  String get read => 'Read';

  @override
  String get unread => 'Unread';

  @override
  String yesterdayAt(String time) {
    return 'Yesterday · $time';
  }

  @override
  String get scanReceipt => 'Scan receipt';

  @override
  String get scanReceiptHint =>
      'Fit the whole receipt in the frame, in good light.';

  @override
  String get capturePhoto => 'Take photo';

  @override
  String get openGallery => 'Choose from gallery';

  @override
  String get flashOff => 'Flash: off. Tap to flash when taking the photo';

  @override
  String get flashOn =>
      'Flash: on when taking the photo. Tap to keep the light on';

  @override
  String get flashTorch => 'Flash: light kept on. Tap to turn it off';

  @override
  String get flashUnavailable => 'This phone’s camera has no flash.';

  @override
  String get readingReceipt => 'Reading your receipt…';

  @override
  String get receiptTextTitle => 'Text found on the receipt';

  @override
  String get receiptTextHint =>
      'This is what Fundsy read from your photo. Tap Confirm to fill in the transaction with it.';

  @override
  String get receiptTextConfirm => 'Confirm';

  @override
  String get receiptScanned =>
      'Check the details from your receipt before saving.';

  @override
  String get errorReceiptNoText =>
      'No text was found. Try again with the whole receipt in view and good lighting.';

  @override
  String get errorReceiptUnreadable =>
      'Couldn’t read the receipt’s details. Try a clearer photo.';

  @override
  String get errorReceiptAiUnavailable =>
      'Receipt scanning isn’t available right now. Try again later, or enter the details yourself.';

  @override
  String get cameraPermissionDenied =>
      'Allow camera access for Fundsy to scan receipts, or choose a photo from your gallery.';

  @override
  String get cameraUnavailable =>
      'The camera isn’t available. You can still choose a photo from your gallery.';

  @override
  String get galleryUnavailable => 'Couldn’t open your gallery.';

  @override
  String get statementSheetTitle => 'Import bank statement';

  @override
  String get statementSheetBody =>
      'Upload your bank statement as a CSV or PDF file. Its table needs these headings.';

  @override
  String get statementColumnDateTime => 'Date and time';

  @override
  String get statementColumnTime => 'Time';

  @override
  String get statementColumnDescription => 'Description';

  @override
  String get statementColumnDebit => 'Debit';

  @override
  String get statementColumnCredit => 'Credit';

  @override
  String get statementColumnCategory => 'Category';

  @override
  String get statementColumnDateTimeHint =>
      'Required, e.g. 2026-12-11 13:45 or Dec 11, 2026';

  @override
  String get statementColumnDescriptionHint => 'Required';

  @override
  String get statementColumnDebitHint =>
      'Money out. Required when Credit is empty';

  @override
  String get statementColumnCreditHint =>
      'Money in. Required when Debit is empty';

  @override
  String get statementColumnCategoryHint =>
      'Optional. The name of one of your categories';

  @override
  String get statementChooseFile => 'Choose file';

  @override
  String get statementChooseAnother => 'Choose another file';

  @override
  String get statementFileFailed => 'Couldn’t open the file.';

  @override
  String get statementReviewTitle => 'Review statement';

  @override
  String get statementNothingTitle => 'No statement to review';

  @override
  String get statementNothingBody => 'Choose a CSV file to import.';

  @override
  String statementSummary(String passed, String failed) {
    return 'Passed: $passed · Failed: $failed';
  }

  @override
  String get statementHeadings => 'Headings';

  @override
  String statementRow(String row) {
    return 'Row $row';
  }

  @override
  String statementRowWith(String row, String detail) {
    return 'Row $row · $detail';
  }

  @override
  String statementHeadingsFound(String columns) {
    return 'Found: $columns';
  }

  @override
  String get statementRecords => 'Transactions';

  @override
  String get statementFixHint =>
      'Fix the rows that failed in your file, then choose it again.';

  @override
  String statementConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import $count transactions',
      one: 'Import 1 transaction',
    );
    return '$_temp0';
  }

  @override
  String statementImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Imported $count transactions.',
      one: 'Imported 1 transaction.',
    );
    return '$_temp0';
  }

  @override
  String statementIssueMissingHeadings(String columns) {
    return 'Missing headings: $columns.';
  }

  @override
  String statementIssueDuplicateHeading(String heading) {
    return '“$heading” appears more than once.';
  }

  @override
  String get statementIssueNoRecords =>
      'The file has no transactions under the headings.';

  @override
  String statementIssueTooManyRecords(String max) {
    return 'The file has more than $max transactions. Split it into smaller files.';
  }

  @override
  String get statementIssueDateTimeMissing => 'Date and time is empty.';

  @override
  String statementIssueDateTimeInvalid(String value) {
    return '“$value” isn’t a valid date and time. Use YYYY-MM-DD HH:MM or Dec 11, 2026.';
  }

  @override
  String get statementIssueDateTimeInFuture =>
      'The date and time is in the future.';

  @override
  String get statementIssueDescriptionMissing => 'Description is empty.';

  @override
  String statementIssueDescriptionTooLong(String max) {
    return 'Description is longer than $max characters.';
  }

  @override
  String get statementIssueAmountMissing =>
      'Debit and Credit are both empty. Fill in one of them.';

  @override
  String get statementIssueAmountInBoth =>
      'Debit and Credit both have amounts. Fill in only one.';

  @override
  String statementIssueAmountInvalid(String column, String value) {
    return '$column “$value” isn’t a valid amount.';
  }

  @override
  String statementIssueAmountNotPositive(String column) {
    return '$column must be greater than zero.';
  }

  @override
  String statementIssueExpenseCategoryUnknown(String name) {
    return 'No expense category is named “$name”.';
  }

  @override
  String statementIssueIncomeCategoryUnknown(String name) {
    return 'No income category is named “$name”.';
  }

  @override
  String get errorStatementUnsupportedFile => 'Upload a CSV or PDF file.';

  @override
  String get errorStatementTooLarge => 'The file is larger than 5 MB.';

  @override
  String get errorStatementUnreadable =>
      'This file can’t be read. Make sure it’s a CSV file.';

  @override
  String get errorStatementNotReady =>
      'Fix the rows that failed before importing.';

  @override
  String get statementPasswordTitle => 'Password required';

  @override
  String get statementPasswordBody =>
      'This PDF is protected. Enter the password your bank gave you.';

  @override
  String get statementPasswordLabel => 'PDF password';

  @override
  String get statementPasswordOpen => 'Open';

  @override
  String get errorStatementDuplicate =>
      'Some of these transactions were already imported into this account.';

  @override
  String get errorStatementPdfPasswordRequired =>
      'This PDF is protected by a password.';

  @override
  String get errorStatementPdfPasswordWrong =>
      'That password is wrong. Try again.';

  @override
  String get errorStatementPdfNoText =>
      'This PDF has no readable text (it may be a scanned image). Download your statement as a CSV file instead.';

  @override
  String get errorStatementPdfNoTable =>
      'No table with Date and time, Description, Debit and Credit headings was found in this PDF.';

  @override
  String get defaultCategoryEarnedInterest => 'Earned Interest';

  @override
  String get defaultCategoryCommission => 'Commission';

  @override
  String get defaultCategorySalary => 'Salary';

  @override
  String get defaultCategoryFreelanceWork => 'Freelance Work';

  @override
  String get defaultCategoryOtherIncome => 'Other Income';

  @override
  String get defaultCategoryBills => 'Bills';

  @override
  String get defaultCategoryClothing => 'Clothing';

  @override
  String get defaultCategoryEducation => 'Education';

  @override
  String get defaultCategoryEntertainment => 'Entertainment';

  @override
  String get defaultCategoryFood => 'Food';

  @override
  String get defaultCategoryGroceries => 'Groceries';

  @override
  String get defaultCategoryTransportation => 'Transportation';

  @override
  String get defaultCategoryMiscellaneous => 'Miscellaneous';

  @override
  String get errorCategoryProtectedDelete =>
      'Fundsy needs this category for earned interest or imported statements, so it can’t be deleted.';

  @override
  String get errorCategoryProtectedRename =>
      'Fundsy needs this category, so it can’t be renamed. You can still change its icon and color.';

  @override
  String get categoryNameLocked =>
      'Every account’s interest is posted here, so its name can’t change. You can still change its icon and color.';

  @override
  String get errorBiometricNotEnrolled =>
      'Set up a fingerprint or face unlock in your phone’s settings first.';

  @override
  String get errorBiometricUnsupported =>
      'This phone doesn’t support fingerprint or face unlock.';

  @override
  String get errorBiometricLockedOut =>
      'Too many attempts. Try again later or use your phone’s PIN.';

  @override
  String get securityAuthentication => 'Authentication';

  @override
  String get biometricTitle => 'Fingerprint or face unlock';

  @override
  String get biometricDescription =>
      'Unlock Fundsy with your fingerprint or face when you open it.';

  @override
  String get biometricEnableReason =>
      'Confirm it’s you to turn on fingerprint or face unlock.';

  @override
  String get biometricDisableReason =>
      'Confirm it’s you to turn off fingerprint or face unlock.';

  @override
  String get appLockReason => 'Unlock Fundsy';

  @override
  String get appLockTitle => 'Fundsy is locked';

  @override
  String get appLockBody =>
      'Use your fingerprint, face or phone PIN to continue.';

  @override
  String get appLockUnlock => 'Unlock';

  @override
  String get greetingFallbackName => 'friend';

  @override
  String get greetingMorning1 => 'Let’s start the day on budget.';

  @override
  String get greetingMorning2 => 'Your money’s ready for a plan.';

  @override
  String get greetingMorning3 => 'A quick check-in keeps spending in check.';

  @override
  String get greetingMorning4 => 'Small savings today add up tomorrow.';

  @override
  String get greetingMorning5 => 'Coffee first, then your budget.';

  @override
  String get greetingMorning6 => 'A fresh day for smart money moves.';

  @override
  String get greetingMorning7 => 'Log your spending as you go today.';

  @override
  String get greetingMorning8 => 'Give every bit of your money a job today.';

  @override
  String get greetingAfternoon1 => 'How’s the budget holding up?';

  @override
  String get greetingAfternoon2 => 'Time for a quick spending check.';

  @override
  String get greetingAfternoon3 => 'Halfway through the day: still on track?';

  @override
  String get greetingAfternoon4 => 'Have you logged lunch yet?';

  @override
  String get greetingAfternoon5 => 'Your goals are one step closer.';

  @override
  String get greetingAfternoon6 => 'A planned purchase beats an impulse buy.';

  @override
  String get greetingAfternoon7 => 'Keep your money bag in balance.';

  @override
  String get greetingAfternoon8 => 'A little saved now goes a long way.';

  @override
  String get greetingEvening1 => 'Let’s look back at today’s spending.';

  @override
  String get greetingEvening2 => 'Log anything you missed today.';

  @override
  String get greetingEvening3 => 'See how your budgets did today.';

  @override
  String get greetingEvening4 => 'Every entry makes your forecast smarter.';

  @override
  String get greetingEvening5 => 'Time to unwind and plan tomorrow.';

  @override
  String get greetingEvening6 =>
      'A quiet evening is a good time to check your goals.';

  @override
  String get greetingNight1 => 'That late-night cart can wait till morning.';

  @override
  String get greetingNight2 => 'Your budget’s safe and sound.';

  @override
  String get greetingNight3 => 'Wrap up the day by logging your expenses.';

  @override
  String get greetingNight4 => 'Sleep on big purchases.';

  @override
  String statementSummarySkipped(String passed, String failed, String skipped) {
    return 'Passed: $passed · Failed: $failed · Skipped: $skipped';
  }

  @override
  String statementRowSkipped(String row) {
    return 'Row $row · Already imported, skipped';
  }

  @override
  String get statementNothingNew =>
      'Every transaction in this file is already in this account.';

  @override
  String get errorInvalidCredentials => 'The email or password is incorrect.';

  @override
  String get errorEmailNotVerified => 'Verify your email before logging in.';

  @override
  String get errorEmailTaken =>
      'An account with this email already exists. Log in instead.';

  @override
  String get errorInvalidEmail => 'Enter a valid email address.';

  @override
  String get errorInvalidName => 'Enter a name of 1 to 50 characters.';

  @override
  String get errorWeakPassword =>
      'The password must be 8 to 72 characters with a lowercase letter, an uppercase letter, a number and a symbol.';

  @override
  String get errorIncorrectPassword => 'Your current password is incorrect.';

  @override
  String get errorInvalidCode =>
      'The code is wrong or has expired. Request a new one.';

  @override
  String get errorTooManyRequests =>
      'Too many attempts. Try again in a moment.';

  @override
  String errorTooManyRequestsWait(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds seconds',
      one: '1 second',
    );
    return 'Too many attempts. Try again in $_temp0.';
  }

  @override
  String get errorSessionExpired =>
      'You’ve been logged out. Please log in again.';

  @override
  String get verifyEmailTitle => 'Verify your email';

  @override
  String get twoFactorCodeTitle => 'Enter your sign-in code';

  @override
  String verifyCodeSubtitle(String email) {
    return 'We sent a 6-digit code to $email. It expires in 5 minutes.';
  }

  @override
  String get verificationCodeLabel => 'Verification code';

  @override
  String get verificationCodeHint => '6-digit code';

  @override
  String get verificationCodeRequired => 'Enter the 6-digit code.';

  @override
  String get verifyCodeAction => 'Verify';

  @override
  String get resendCode => 'Resend code';

  @override
  String resendCodeIn(int seconds) {
    return 'Resend code in ${seconds}s';
  }

  @override
  String get codeResent => 'We sent you a new code.';

  @override
  String get twoFactorPasswordPrompt =>
      'Enter your current password to change two-factor authentication.';

  @override
  String get unknownDevice => 'Unknown device';

  @override
  String get chatAssistantName => 'Fundsy';

  @override
  String get chatAssistantTagline => 'Your personal finance companion';

  @override
  String chatWelcomeTitle(String name) {
    return 'Hi $name, I’m Fundsy';
  }

  @override
  String get chatWelcomeBody =>
      'Your own companion for your personal finances. Ask me about your spending, budgets, goals and accounts, or anything about money.';

  @override
  String get chatSuggestionMonth => 'How am I doing this month?';

  @override
  String get chatSuggestionSpending => 'Where does most of my money go?';

  @override
  String get chatSuggestionGoals => 'How can I reach my goals faster?';

  @override
  String get chatSuggestionWhoAreYou => 'What can you help me with?';

  @override
  String get chatInputHint => 'Message Fundsy';

  @override
  String get chatSend => 'Send';

  @override
  String get chatDictate => 'Dictate a message';

  @override
  String get chatNewConversation => 'New conversation';

  @override
  String get chatTyping => 'Fundsy is typing';

  @override
  String get chatOffline =>
      'You’re offline. Connect to the internet to chat with Fundsy.';

  @override
  String chatReplyFailed(String reason) {
    return 'Fundsy couldn’t reply. $reason';
  }

  @override
  String get chatDisclaimer =>
      'Fundsy can make mistakes. Check important figures.';

  @override
  String get chatCopied => 'Message copied';

  @override
  String get chatVoiceUnavailable =>
      'Voice typing isn’t available. Allow Fundsy to use the microphone and try again.';

  @override
  String get chatVoiceStopped => 'Voice typing stopped. Try again.';

  @override
  String get chatVoiceAllowMic =>
      'Allow microphone access for Fundsy to dictate messages.';

  @override
  String get chatVoiceNeedsConnection =>
      'Voice typing needs an internet connection.';

  @override
  String get riskAnalysisRun => 'Run analysis';

  @override
  String get riskAnalysisRunAgain => 'Run again';

  @override
  String get riskAnalysisRunning => 'Simulating thousands of possible futures…';

  @override
  String get riskAnalysisIntroTitle => 'See what could happen to your finances';

  @override
  String get riskAnalysisIntroBody =>
      'Fundsy simulates thousands of possible futures from your transactions, budgets, goals and debts, then scores each risk by how likely it is and how much it would cost you.';

  @override
  String get riskAnalysisOffline =>
      'You’re offline. Connect to the internet to run a risk analysis.';

  @override
  String get riskAnalysisSettings => 'Assumptions';

  @override
  String get riskEvaluationTitle => 'Financial Risk Evaluation';

  @override
  String get riskEvaluationLow =>
      'You are less likely to experience financial risk';

  @override
  String get riskEvaluationModerate =>
      'You face a moderate level of financial risk';

  @override
  String get riskEvaluationHigh => 'You are likely to face financial risk';

  @override
  String get riskEvaluationCritical => 'Your finances are at serious risk';

  @override
  String riskEvaluationScore(String score) {
    return 'Risk score $score of 100';
  }

  @override
  String get riskNarrativeUnavailable =>
      'Fundsy’s explanation isn’t available right now. The numbers are still up to date.';

  @override
  String get riskNetWorthTitle => 'Net worth outlook';

  @override
  String riskNetWorthCaption(String month) {
    return 'Your possible net worth in $month, most likely first.';
  }

  @override
  String get riskNetWorthNow => 'Now';

  @override
  String get riskNetWorthMiddle => 'Middle outcome';

  @override
  String riskChartBelow(String amount) {
    return 'Below $amount';
  }

  @override
  String riskChartAbove(String amount) {
    return '$amount or more';
  }

  @override
  String riskChartRange(String min, String max) {
    return '$min to $max';
  }

  @override
  String riskChartChance(String percent) {
    return '$percent chance';
  }

  @override
  String get riskRisksTitle => 'Risks';

  @override
  String get riskRisksEmpty => 'No significant risks found';

  @override
  String get riskRisksEmptyBody =>
      'None of the simulated futures showed a risk worth flagging.';

  @override
  String riskScoreFormula(String likelihood, String impact, String score) {
    return 'Likelihood $likelihood × Impact $impact = $score';
  }

  @override
  String riskChanceAndImpact(String percent, String amount) {
    return '$percent chance · about $amount at stake';
  }

  @override
  String get riskLevelLow => 'Low';

  @override
  String get riskLevelModerate => 'Moderate';

  @override
  String get riskLevelHigh => 'High';

  @override
  String get riskLevelCritical => 'Critical';

  @override
  String get riskKindCashShortfall => 'Cash shortfall';

  @override
  String get riskKindUnpaidObligations => 'Unpaid bills';

  @override
  String get riskKindNetWorthDecline => 'Net worth decline';

  @override
  String get riskKindLowEmergencyFund => 'Low emergency fund';

  @override
  String get riskKindIncomeLoss => 'Income loss';

  @override
  String get riskKindDebtOverdue => 'Overdue debt';

  @override
  String get riskKindDebtOffTrack => 'Debt off track';

  @override
  String get riskKindGoalMissed => 'Missed goal';

  @override
  String get riskKindGoalOffTrack => 'Goal off track';

  @override
  String get riskKindBudgetOverrun => 'Budget overrun';

  @override
  String get riskKindUnknown => 'Risk';

  @override
  String get riskRecommendationsTitle => 'Recommendations';

  @override
  String get riskPriorityHigh => 'High priority';

  @override
  String get riskPriorityMedium => 'Medium priority';

  @override
  String get riskPriorityLow => 'Low priority';

  @override
  String get riskActionOpenBudget => 'Open budget';

  @override
  String get riskActionOpenGoal => 'Open goal';

  @override
  String get riskActionOpenAccount => 'Open account';

  @override
  String get riskActionOpenPlan => 'Open plan';

  @override
  String get riskActionOpenSchedules => 'Open scheduled transactions';

  @override
  String riskFooter(String count, String months, String date) {
    return 'Based on $count simulated futures over $months months · $date';
  }

  @override
  String get riskUsedEstimates =>
      'Based on your estimates, not your transaction history.';

  @override
  String get riskSettingsHorizon => 'Time frame';

  @override
  String riskHorizonOption(String months) {
    return '$months months';
  }

  @override
  String get riskSettingsIncomeStability => 'Income';

  @override
  String get riskSettingsIncomeLoss => 'Chance of losing your income';

  @override
  String get riskSettingsEmergencies => 'Unexpected expenses';

  @override
  String get riskSettingsDebtStrategy => 'Extra debt payments go to';

  @override
  String get riskSettingsExtraPayment => 'Extra debt payment a month';

  @override
  String get incomeStabilityStable => 'Stable (salary)';

  @override
  String get incomeStabilityVariable => 'Varies month to month';

  @override
  String get incomeStabilityFreelance => 'Freelance or business';

  @override
  String get incomeLossRiskNone => 'None';

  @override
  String get incomeLossRiskLow => 'Low';

  @override
  String get incomeLossRiskMedium => 'Medium';

  @override
  String get incomeLossRiskHigh => 'High';

  @override
  String get emergencyFrequencyNone => 'None';

  @override
  String get emergencyFrequencyRare => 'Rare (about every two years)';

  @override
  String get emergencyFrequencyOccasional => 'Occasional (about once a year)';

  @override
  String get emergencyFrequencyFrequent => 'Frequent (about twice a year)';

  @override
  String get debtStrategyAvalanche => 'Highest interest first';

  @override
  String get debtStrategySnowball => 'Smallest balance first';

  @override
  String get riskEstimatesTitle => 'Tell Fundsy about a typical month';

  @override
  String get riskEstimatesBody =>
      'Fundsy needs three complete months of transactions to learn your patterns. Until then, enter your usual monthly income and spending.';

  @override
  String get riskEstimatesIncome => 'Monthly income';

  @override
  String get riskEstimatesExpenses => 'Monthly spending';

  @override
  String get errorRiskHistoryTooShort =>
      'A risk analysis needs at least three complete months of transactions, or your estimates.';

  @override
  String get errorNoInternet => 'You’re not connected to the internet.';

  @override
  String get errorServerUnavailable =>
      'Fundsy couldn’t connect right now. Please try again in a moment.';

  @override
  String errorChatQuotaExceeded(String time) {
    return 'You’ve reached today’s chat limit. You can chat with Fundsy again at $time.';
  }

  @override
  String get chatLimitReachedTitle => 'Daily chat limit reached';

  @override
  String chatLimitReachedBody(String time) {
    return 'You can chat with Fundsy again at $time.';
  }

  @override
  String chatAllowanceLow(String percent) {
    return '$percent% of today’s chat limit left';
  }

  @override
  String greetingTitleMorning(String name) {
    return 'Good morning, $name';
  }

  @override
  String greetingTitleAfternoon(String name) {
    return 'Good afternoon, $name';
  }

  @override
  String greetingTitleEvening(String name) {
    return 'Good evening, $name';
  }

  @override
  String greetingTitleNight(String name) {
    return 'Hello, $name';
  }

  @override
  String get sessionExpiredTitle => 'Please log in again';

  @override
  String get sessionExpiredBody =>
      'For your security, you’ve been logged out. Log in to keep your data backed up. You can also keep using Fundsy without logging in: your data stays on this phone.';

  @override
  String get sessionExpiredNotNow => 'Not now';

  @override
  String get reauthTitle => 'Log in again';

  @override
  String get reauthSubtitle => 'Log in again to keep your data backed up.';

  @override
  String get switchAccountTitle => 'Log in to another account?';

  @override
  String switchAccountBody(String email) {
    return 'The data of $email will be removed from this phone. Any changes that haven’t been backed up will be lost.';
  }

  @override
  String get switchAccountConfirm => 'Erase and log in';

  @override
  String get chatSessionExpired => 'Log in again to keep chatting with Fundsy.';

  @override
  String get riskSessionExpired => 'Log in again to run a risk analysis.';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get forgotPasswordTitle => 'Reset your password';

  @override
  String get forgotPasswordSubtitle =>
      'Enter your account’s email and we’ll send you a 6-digit code.';

  @override
  String get sendCode => 'Send code';

  @override
  String get resetCodeTitle => 'Enter the code';

  @override
  String resetCodeSubtitle(String email) {
    return 'If $email has a Fundsy account, we sent it a 6-digit code. It expires in 5 minutes.';
  }

  @override
  String get newPasswordTitle => 'Create a new password';

  @override
  String get newPasswordSubtitle =>
      'It must be different from your old password.';

  @override
  String get resetPasswordAction => 'Reset password';

  @override
  String get passwordResetDone =>
      'Password updated. Log in with your new password.';

  @override
  String get errorSamePassword =>
      'The new password can’t be the same as your old password.';

  @override
  String get errorResetExpired =>
      'This reset has expired. Request a new code and try again.';

  @override
  String get iconPickerCustomIcons => 'Icons';

  @override
  String get iconPickerBanksAndWallets => 'Banks and e-wallets';

  @override
  String brandInterestDescription(String bank, String rate, String cycle) {
    return 'We’ll use $bank’s usual savings interest: $rate% a year, paid $cycle.';
  }

  @override
  String brandInterestWithMinimum(
    String bank,
    String rate,
    String cycle,
    String amount,
  ) {
    return 'We’ll use $bank’s usual savings interest: $rate% a year, paid $cycle, on balances of $amount or more.';
  }

  @override
  String brandNoInterest(String bank) {
    return '$bank wallets don’t earn interest, so none is recorded.';
  }

  @override
  String get brandInterestUseOwn => 'Use my own interest details';

  @override
  String brandInterestUsePreset(String bank) {
    return 'Use $bank’s usual interest';
  }

  @override
  String get defaultCategoryBonus => 'Bonus & 13th Month';

  @override
  String get defaultCategoryBusinessIncome => 'Business Income';

  @override
  String get defaultCategoryInvestmentReturns => 'Investment Returns';

  @override
  String get defaultCategoryRentalIncome => 'Rental Income';

  @override
  String get defaultCategoryAllowance => 'Allowance';

  @override
  String get defaultCategoryRemittancesReceived => 'Remittances Received';

  @override
  String get defaultCategoryPension => 'Pension';

  @override
  String get defaultCategoryGiftsReceived => 'Gifts Received';

  @override
  String get defaultCategoryRefunds => 'Refunds & Reimbursements';

  @override
  String get defaultCategoryFuel => 'Fuel';

  @override
  String get defaultCategoryRentHousing => 'Rent & Housing';

  @override
  String get defaultCategoryElectricity => 'Electricity';

  @override
  String get defaultCategoryWater => 'Water';

  @override
  String get defaultCategoryInternetPhone => 'Internet & Phone';

  @override
  String get defaultCategoryMobileLoad => 'Mobile Load';

  @override
  String get defaultCategoryHealth => 'Health & Medical';

  @override
  String get defaultCategoryInsurance => 'Insurance';

  @override
  String get defaultCategoryKids => 'Kids & Childcare';

  @override
  String get defaultCategoryFamilySupport => 'Family Support';

  @override
  String get defaultCategoryPersonalCare => 'Personal Care';

  @override
  String get defaultCategorySubscriptions => 'Subscriptions';

  @override
  String get defaultCategoryShopping => 'Shopping';

  @override
  String get defaultCategoryTravel => 'Travel';

  @override
  String get defaultCategoryGiftsDonations => 'Gifts & Donations';

  @override
  String get defaultCategoryPets => 'Pets';

  @override
  String get defaultCategoryHomeMaintenance => 'Home Maintenance';

  @override
  String get defaultCategoryGovernmentContributions =>
      'Government Contributions';

  @override
  String get defaultCategoryTaxesFees => 'Taxes & Fees';

  @override
  String get defaultCategoryCreditCardPayments => 'Credit Card Payments';

  @override
  String get defaultCategoryLoanPayments => 'Loan Payments';

  @override
  String get defaultCategorySavings => 'Savings & Investments';

  @override
  String cannotDeleteHasTransactions(String name, String transactions) {
    return '“$name” has $transactions, so it can’t be deleted.';
  }

  @override
  String get cannotDeleteHideInstead =>
      'You can hide it instead: its transactions are kept, and it’s left out of your lists. Bring it back anytime from the Categories page.';

  @override
  String get addBudget => 'Add budget';

  @override
  String get newBudget => 'New budget';

  @override
  String budgetStartsIn(String month) {
    return 'This budget starts in $month and carries over to the months after.';
  }

  @override
  String get budgetCategoryLabel => 'Expense category';

  @override
  String get budgetChooseCategory => 'Choose a category';

  @override
  String get budgetCategoryRequired => 'Choose an expense category.';

  @override
  String get budgetNoCategoriesLeft =>
      'Every expense category already has a budget.';

  @override
  String get allocateFunds => 'Allocate funds';

  @override
  String get leftInMoneyBag => 'Left in Money bag';

  @override
  String get errorBudgetExists => 'This category already has a budget.';

  @override
  String get deleteBudget => 'Delete budget';

  @override
  String get deleteBudgetTitle => 'Delete budget?';

  @override
  String deleteBudgetBody(String name, String month) {
    return 'This deletes the “$name” budget from $month on. Its money goes back to the Money bag.';
  }

  @override
  String get budgetDeletedPlainSnack => 'Budget deleted.';

  @override
  String budgetDeletedSnack(String amount) {
    return 'Budget deleted. $amount went back to the Money bag.';
  }

  @override
  String errorBudgetHasTransactions(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'It has $count transactions in $month. Move or delete them first.',
      one: 'It has 1 transaction in $month. Move or delete it first.',
    );
    return '$_temp0';
  }

  @override
  String get cannotDeleteBudget => 'Can’t delete budget';
}
