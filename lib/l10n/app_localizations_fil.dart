// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Filipino Pilipino (`fil`).
class AppLocalizationsFil extends AppLocalizations {
  AppLocalizationsFil([String locale = 'fil']) : super(locale);

  @override
  String get appName => 'Fundsy';

  @override
  String get commonCancel => 'Kanselahin';

  @override
  String get commonSave => 'I-save';

  @override
  String get commonDelete => 'Burahin';

  @override
  String get commonEdit => 'I-edit';

  @override
  String get commonOk => 'OK';

  @override
  String get commonClose => 'Isara';

  @override
  String get commonTryAgain => 'Subukang muli';

  @override
  String get commonSeeMore => 'Tingnan pa';

  @override
  String get commonClear => 'I-clear';

  @override
  String get commonSomethingWentWrong =>
      'May nangyaring mali. Pakisubukang muli.';

  @override
  String get drawerAccount => 'Account';

  @override
  String get drawerPreferences => 'Mga Kagustuhan';

  @override
  String get drawerSecurity => 'Seguridad';

  @override
  String get drawerPrivacyPolicy => 'Patakaran sa Privacy';

  @override
  String get logOut => 'Mag-log out';

  @override
  String get logOutConfirmTitle => 'Mag-log out?';

  @override
  String get logOutConfirmBody =>
      'Ise-save muna sa iyong account ang mga huling pagbabago. Pagkatapos, aalisin ang iyong data sa phone na ito, at babalik ang lahat kapag nag-log in ka muli.';

  @override
  String get logOutFailed => 'Hindi maka-log out. Pakisubukang muli.';

  @override
  String get profileDetails => 'Mga Detalye';

  @override
  String get profileName => 'Pangalan';

  @override
  String get profileEmail => 'Email';

  @override
  String get profileEmailReadOnly => 'Hindi mapapalitan ang iyong email.';

  @override
  String get profileNameRequired => 'Ilagay ang iyong pangalan.';

  @override
  String get profileNameTooLong => 'Gumamit ng hindi hihigit sa 50 character.';

  @override
  String get profileNameSaved => 'Na-save ang pangalan.';

  @override
  String get profileNameSaveFailed =>
      'Hindi ma-save ang iyong pangalan. Pakisubukang muli.';

  @override
  String get profileLoadFailed => 'Hindi ma-load ang iyong account.';

  @override
  String get profileMissing => 'Wala pang detalye ng account.';

  @override
  String get profileMissingMessage =>
      'Mag-log out at mag-log in muli para i-set up ang iyong account.';

  @override
  String get deleteAccount => 'Burahin ang account';

  @override
  String get deleteAccountTitle => 'Burahin ang iyong account?';

  @override
  String get deleteAccountBody =>
      'Mabubura ang lahat ng na-save mo sa Fundsy, sa bawat phone.';

  @override
  String get deleteAccountWarning => 'Hindi na ito maibabalik.';

  @override
  String get deleteAccountConfirmWord => 'DELETE';

  @override
  String get deleteAccountOfflineTitle => 'Offline ka';

  @override
  String get deleteAccountOfflineBody =>
      'Kumonekta sa internet para mabura ang account mo.';

  @override
  String get deleteAccountLogInTitle => 'Mag-log in ulit muna';

  @override
  String get deleteAccountLogInBody =>
      'Mag-log in ulit para mabura ang account mo.';

  @override
  String get deleteAccountFailed =>
      'Hindi mabura ang iyong account. Pakisubukang muli.';

  @override
  String deleteAccountFailedReason(String reason) {
    return 'Hindi mabura ang iyong account. $reason';
  }

  @override
  String get deleteAccountInProgress => 'Binubura ang iyong account…';

  @override
  String get resetData => 'I-reset ang data';

  @override
  String get resetDataTitle => 'I-reset ang lahat ng data mo?';

  @override
  String get resetDataBody =>
      'Babalik ang Fundsy sa dati, gaya noong nagsimula ka. Mananatili kang naka-log in.';

  @override
  String get resetDataWarning => 'Hindi na ito maibabalik.';

  @override
  String get resetDataConfirmWord => 'RESET';

  @override
  String resetDataTypeToConfirm(String word) {
    return 'I-type ang $word para kumpirmahin';
  }

  @override
  String get resetDataConfirm => 'I-reset';

  @override
  String get resetDataInProgress => 'Nire-reset ang data mo…';

  @override
  String get resetDataDone => 'Na-reset na ang data mo.';

  @override
  String get resetDataFailed => 'Hindi ma-reset ang data mo. Pakisubukan ulit.';

  @override
  String get logOutUploading => 'Sine-save ang iyong mga huling pagbabago…';

  @override
  String get logOutInProgress => 'Nagla-log out…';

  @override
  String get waitAMomentHint => 'Maaaring abutin ito nang ilang sandali.';

  @override
  String get logOutUnsyncedTitle => 'May mga pagbabagong hindi pa naka-save';

  @override
  String logOutUnsyncedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pagbabago ang hindi pa naka-save sa iyong account',
    );
    return '$_temp0. Kapag nag-log out ka ngayon, mawawala ang mga ito. Kumonekta sa internet at subukang muli para hindi mawala.';
  }

  @override
  String get logOutAnyway => 'Mag-log out pa rin';

  @override
  String get preferencesAppearance => 'Itsura';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Maliwanag';

  @override
  String get themeDark => 'Madilim';

  @override
  String get themeSystemDescription => 'Sundin ang setting ng iyong device.';

  @override
  String get preferencesLanguageAndRegion => 'Wika at rehiyon';

  @override
  String get preferencesLanguage => 'Wika';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageFilipino => 'Filipino';

  @override
  String get preferencesCurrency => 'Salapi';

  @override
  String get currencyPickerTitle => 'Pumili ng salapi';

  @override
  String get currencySearchHint => 'Maghanap ayon sa pangalan, code o bansa';

  @override
  String currencyNoResults(String query) {
    return 'Walang salaping tumutugma sa “$query”.';
  }

  @override
  String get currencyChangeNote =>
      'Hindi kino-convert ang mga halaga kapag pinalitan mo ang salapi: ang simbolo lang ang nagbabago.';

  @override
  String get preferencesNotifications => 'Mga Notification';

  @override
  String get notificationsEnabled => 'I-on ang mga notification';

  @override
  String get notificationsEnabledDescription =>
      'Mga paalala para sa mga takdang petsa, layunin at nakaiskedyul na transaksyon.';

  @override
  String get dailyReminder => 'Araw-araw na paalala na itala ang mga gastos';

  @override
  String get dailyReminderDescription =>
      'Isang notification araw-araw para itala ang iyong mga gastos.';

  @override
  String get dailyReminderTime => 'Oras';

  @override
  String get dailyReminderSaveFailed =>
      'Hindi ma-save ang araw-araw na paalala. Pakisubukang muli.';

  @override
  String get preferencesSaveFailed =>
      'Hindi ma-save ang iyong mga kagustuhan. Pakisubukang muli.';

  @override
  String get preferencesSync => 'Backup';

  @override
  String get syncOffline =>
      'Offline ka. Naka-save sa phone na ito ang iyong mga pagbabago at iba-backup ang mga ito kapag nakakonekta ka na ulit.';

  @override
  String get syncChecking => 'Tinitingnan ang iyong koneksyon…';

  @override
  String get syncUpToDate => 'Naka-backup na ang lahat.';

  @override
  String get syncOfflinePending =>
      'Offline ka. Iba-backup ang iyong mga pagbabago kapag nakakonekta ka na ulit.';

  @override
  String get syncUnavailable =>
      'Naka-save sa phone na ito ang iyong mga pagbabago. Iba-backup ito ng Fundsy sa lalong madaling panahon.';

  @override
  String get syncPushed => 'Naka-backup na ang lahat ng iyong pagbabago.';

  @override
  String get syncIdle =>
      'Naka-save sa phone na ito ang iyong mga pagbabago at awtomatikong naiba-backup.';

  @override
  String get securityPassword => 'Password';

  @override
  String get changePassword => 'Palitan ang password';

  @override
  String get changePasswordDescription =>
      'Gumamit ng hindi bababa sa 8 character na may malaki at maliit na titik, numero at espesyal na character.';

  @override
  String get currentPassword => 'Kasalukuyang password';

  @override
  String get newPassword => 'Bagong password';

  @override
  String get confirmNewPassword => 'Kumpirmahin ang bagong password';

  @override
  String get currentPasswordRequired =>
      'Ilagay ang iyong kasalukuyang password.';

  @override
  String get passwordsDontMatch => 'Hindi magkatugma ang mga password.';

  @override
  String get passwordSameAsCurrent =>
      'Gumamit ng password na iba sa kasalukuyan.';

  @override
  String get passwordChanged => 'Napalitan na ang password.';

  @override
  String get twoFactorTitle => 'Two-factor authentication';

  @override
  String get twoFactorDescription =>
      'Kapag nag-log in ka, magpapadala kami ng code sa iyong email na ilalagay mo.';

  @override
  String get accessLogs => 'Mga access log';

  @override
  String get accessLogsEmpty => 'Wala pang aktibidad.';

  @override
  String get accessActionLogIn => 'Pag-log in';

  @override
  String get accessActionOtpRequest => 'Nagpadala ng verification code';

  @override
  String get accessActionLogOut => 'Pag-log out';

  @override
  String get accessActionSync => 'Backup';

  @override
  String get accessStatusSuccess => 'Matagumpay';

  @override
  String get accessStatusFailed => 'Nabigo';

  @override
  String get accessLogTime => 'Oras';

  @override
  String get accessLogAction => 'Aksyon';

  @override
  String get accessLogDevice => 'Device';

  @override
  String get accessLogStatus => 'Status';

  @override
  String get activeSessions => 'Mga naka-sign in na device';

  @override
  String get sessionThisDevice => 'Ang device na ito';

  @override
  String sessionLastActive(String time) {
    return 'Huling aktibo noong $time';
  }

  @override
  String sessionLogOutTitle(String device) {
    return 'I-log out ang $device?';
  }

  @override
  String get sessionLogOutBody =>
      'Kailangang mag-log in muli ng device na iyon.';

  @override
  String get sessionLoggedOut => 'Na-log out ang device.';

  @override
  String get sessionsEmpty => 'Walang ibang device na naka-sign in.';

  @override
  String get reminderDailyTitle => 'Mga Gastos';

  @override
  String get reminderDailyBody => 'Itala ang iyong mga gastos ngayong araw';

  @override
  String reminderPayBody(String account, String date) {
    return 'Bayaran ang iyong $account sa o bago ang $date';
  }

  @override
  String reminderPayLiabilityBody(String date) {
    return 'Bayaran ang iyong utang sa o bago ang $date';
  }

  @override
  String reminderGoalTitle(String goal) {
    return 'Kailangan ng pondo ng $goal';
  }

  @override
  String reminderGoalBody(String goal, String date) {
    return 'Pondohan ang iyong $goal sa o bago ang $date para manatili sa plano';
  }

  @override
  String get reminderTransferTitle => 'Paglilipat';

  @override
  String get reminderScheduledTransactionTitle => 'Nakaiskedyul na transaksyon';

  @override
  String privacyLastUpdated(String date) {
    return 'Huling na-update: $date';
  }

  @override
  String get privacyIntroTitle => 'Tungkol sa patakarang ito';

  @override
  String get privacyIntroBody =>
      'Ipinapaliwanag ng Patakaran sa Privacy na ito kung anong impormasyon ang kinokolekta ng Fundsy, saan ito itinatago, paano ito ginagamit (kasama ang mga AI feature ng Fundsy) at ang mga pagpipilian mo. Ginawa ang Fundsy ng SquadCore, isang independiyenteng development team sa Pilipinas. Hindi rehistradong negosyo ang SquadCore. Isang capstone project ang Fundsy, at saklaw ng patakarang ito ang ebalwasyon nito, kasama ang pangangalap ng data.\nPinangangasiwaan namin ang iyong personal na impormasyon alinsunod sa Data Privacy Act of 2012 (Republic Act No. 10173) ng Pilipinas at sa mga tuntunin sa pagpapatupad nito.';

  @override
  String get privacyCollectTitle => 'Impormasyong kinokolekta namin';

  @override
  String get privacyCollectBody =>
      'Impormasyong ibinibigay mo sa amin:\n• Ang iyong account: ang iyong pangalan, email address at password. Hindi kailanman itinatago ang password mo sa iyong phone, at itinatago lang ito ng Fundsy sa ginulong anyo na hindi na maibabalik sa iyong password.\n• Ang iyong pananalapi: ang iyong mga account (pangalan, uri, balanse, credit limit, mga detalye ng interes at loan), transaksyon (halaga, petsa at oras, paglalarawan, tala, kategorya), paglilipat, kategorya, badyet, layunin, nakaiskedyul na transaksyon at paalala.\n• Ang iyong mga kagustuhan: tema, wika, salapi at mga setting ng notification.\n• Ang ibinibigay mo sa mga AI feature: ang iyong mga mensahe sa chat, ang tekstong nabasa mula sa mga resibong ini-scan mo, at ang mga palagay at tantiyang inilalagay mo para sa pagsusuri ng panganib.\n\nImpormasyong nalilikha kapag ginagamit mo ang Fundsy:\n• Mga access log: mga pag-log in (kasama ang mga hindi nagtagumpay), paghingi ng verification code, pag-log out at backup (hindi hihigit sa isang tala kada oras sa bawat phone), kasama ang oras, kung nagtagumpay ito, at ang bersyon ng Fundsy at Android ng iyong phone. Hindi namin itinatago rito ang iyong IP address o lokasyon.\n• Mga naka-log in na phone: isang tala para sa bawat phone, kasama ang bersyon ng Fundsy at Android nito at kung kailan ito huling ginamit.\n• Ang paggamit mo ng AI: kung gaano na karami ang nagamit mo sa iyong araw-araw na limit sa chat, at ang iyong pinakabagong resulta ng pagsusuri ng panganib.\n• Mga notification na ipinadala sa iyo, na nasa phone mo lang.\n\nPara mapigilan ang pang-aabuso, binibilang ng Fundsy sa maikling panahon ang mga paulit-ulit na pagsubok (gaya ng pag-log in). Itinatago lang sa ginulong anyo ang internet address na ginagamit sa pagbilang, at binubura ang bilang kapag tapos na ang panahon.\nHindi namin kinokolekta ang iyong mga contact, eksaktong lokasyon, o mga litrato at iba pang file.';

  @override
  String get privacyUseTitle => 'Paano namin ginagamit ang iyong impormasyon';

  @override
  String get privacyUseBody =>
      'Ginagamit namin ang iyong impormasyon para:\n• suriin ang Fundsy bilang isang capstone project;\n• ipakita ang iyong mga balanse, badyet, layunin, ulat, kalendaryo at paalala;\n• i-backup ang iyong data at panatilihin itong pare-pareho sa bawat phone kung saan ka naka-log in;\n• patakbuhin ang mga AI feature na pinili mong gamitin: ang chat assistant, pag-scan ng resibo at pagsusuri ng panganib;\n• panatilihing ligtas ang iyong account: mga verification code, dalawang hakbang na pag-log in, mga access log, mga naka-log in na phone at limitasyon sa mga paulit-ulit na pagsubok;\n• mag-email sa iyo tungkol sa iyong account, gaya ng mga verification code. Hindi kami nagpapadala ng mga email na pang-marketing.\n\nHindi namin ibinebenta ang iyong impormasyon, ibinabahagi para sa advertising, o ginagamit para gumawa ng mga profile para sa advertising.';

  @override
  String get privacyStorageTitle => 'Saan itinatago ang iyong data';

  @override
  String get privacyStorageBody =>
      'Gumagana ang Fundsy kahit offline. Sine-save muna sa iyong phone ang lahat ng itinatala mo, at gumagana ang app kahit walang koneksyon sa internet.\nKapag online ka, bina-backup ang iyong mga pagbabago sa online service ng Fundsy sa background, para ligtas ang mga ito at matanggap ng iba mo pang phone. Naka-host ang online service ng Fundsy at ang database nito sa Render (render.com) sa Singapore. Ang online service lang ng Fundsy ang nakaka-access sa database. Ibig sabihin, inililipat at itinatago ang iyong data sa Singapore, sa labas ng Pilipinas, at pinoprotektahan ayon sa patakarang ito.\nSine-save sa iyong phone ang iyong mga kagustuhan at bina-backup sa parehong paraan. Nasa secure storage ng iyong phone ang mga susi na nagpapanatili sa iyong naka-log in.';

  @override
  String get privacyAiTitle => 'Mga AI feature';

  @override
  String get privacyAiBody =>
      'Dumadaan ang mga AI feature ng Fundsy sa sariling online service ng Fundsy, na nagpapadala ng mga kahilingan sa DeepSeek, isang AI company na nakabase sa China, kung saan pinoproseso ang iyong mga kahilingan. Hindi kailanman direktang ipinapadala ng app ang iyong data sa DeepSeek. Ang kailangan lang ng bawat feature ang ipinapadala nito:\n• Chat assistant: ang iyong usapan (hanggang sa huling 20 mensahe) at buod ng iyong naka-backup na data: ang iyong pangalan at salapi, ang iyong mga account kasama ang mga balanse at detalye (gaya ng credit limit, takdang petsa, mga tuntunin ng loan at rate ng interes), ang iyong Money bag, ang mga badyet ngayong buwan, ang iyong mga layunin, ang iyong kita at gastos sa huling 3 buwan, ang iyong 30 pinakabagong transaksyon (petsa, paglalarawan, halaga, account at kategorya) at ang iyong mga paparating na nakaiskedyul na transaksyon. Hindi ipinapadala ang iyong email address at mga tala. Hindi kasama ang mga pagbabagong hindi pa naka-backup.\n• Pag-scan ng resibo: ang tekstong nabasa mula sa resibo sa iyong phone, kasama ang mga pangalan at uri ng iyong mga bukas na account at mga nakikitang kategorya, para maimungkahi ng AI kung alin ang gagamitin. Hindi kailanman ipinapadala ang litrato.\n• Pagsusuri ng panganib: tumatakbo ang simulation sa sariling online service ng Fundsy, hindi sa DeepSeek. Ang mga resulta lang (mga score, tsansa at halaga) at ang mga pangalan ng mga kaugnay na account, layunin at kategorya ang natatanggap ng DeepSeek, para isulat ang mga paliwanag at rekomendasyon. Hindi ipinapadala ang iyong pangalan at email address.\nMay kasamang random na Fundsy user ID ang mga kahilingan sa DeepSeek, hindi kailanman ang iyong email address.\nHindi itinatago ng Fundsy ang iyong mga mensahe sa chat o ang mga sagot ng AI: ang itinatago lang nito ay kung gaano na karami ang nagamit mo sa iyong araw-araw na limit sa chat, sa loob ng 24 na oras. Itinatago nang 30 araw ang mga resulta ng pagsusuri ng panganib para makita mo ang pinakabago. Hindi itinatago ang mga mungkahi mula sa resibo.\nPinangangasiwaan ng DeepSeek ang mga kahilingang ito ayon sa sarili nitong mga tuntunin at patakaran sa privacy. Sa petsang Disyembre 2026, wala silang ibinibigay na tiyak na panahon kung gaano katagal itinatago ang mga kahilingan, at pinapayagan ng mga ito ang DeepSeek na gamitin ang mga kahilingan para pahusayin ang mga serbisyo nito, pagkatapos alisin ang anumang makakatukoy sa isang tao. Kung ayaw mo nito, huwag gamitin ang mga AI feature: gumagana ang ibang bahagi ng Fundsy kahit wala ang mga ito, at puwedeng i-type ang mga resibo.\nPuwedeng magkamali ang mga sagot ng AI. Mga mungkahi ang mga ito, hindi payong pinansyal, at hindi kailanman binabago ng Fundsy ang iyong mga transaksyon o plano batay sa sagot ng AI: ikaw muna ang laging nagkukumpirma.';

  @override
  String get privacyOnDeviceTitle => 'Pagproseso sa iyong device';

  @override
  String get privacyOnDeviceBody =>
      '• Pag-scan ng resibo: binabasa ang teksto mula sa litrato sa iyong phone gamit ang Google ML Kit. Nananatili sa iyong phone ang litrato.\n• Pag-import ng statement: binabasa sa iyong phone ang mga CSV at PDF file. Ang mga transaksyong kinumpirma mo lang ang sine-save (at bina-backup gaya ng ibang transaksyon); hindi ipinapadala kahit saan ang mismong file.\n• Voice typing (paghahanap at chat): ginagawang teksto ang iyong pagsasalita ng speech recognition service ng iyong phone (halimbawa, ang sa Google sa Android), na maaaring magproseso ng audio ayon sa sarili nitong patakaran sa privacy. Ang teksto lang ang natatanggap ng Fundsy.\n• Kinukuwenta at iniiskedyul sa iyong phone ang mga paalala at kinitang interes.\n• Ang phone mo ang bahala sa pag-unlock gamit ang fingerprint o mukha. Hindi kailanman natatanggap ng Fundsy ang iyong fingerprint o mukha.';

  @override
  String get privacySharingTitle => 'Pagbabahagi ng iyong impormasyon';

  @override
  String get privacySharingBody =>
      'Ibinabahagi lang namin ang iyong impormasyon:\n• sa mga service provider na nagpapatakbo ng Fundsy para sa amin: Render (hosting at database), Google (Gmail, na nagpapadala ng iyong mga verification code kaya natatanggap nito ang iyong email address) at DeepSeek (ang mga AI feature na inilarawan sa itaas). Ang kailangan lang para gawin ito ang natatanggap ng bawat isa;\n• kapag iniaatas ng batas, gaya ng may-bisang utos ng hukuman;\n• kapag may pahintulot mo.\nHindi namin ibinebenta ang iyong impormasyon.';

  @override
  String get privacyRetentionTitle =>
      'Gaano katagal namin itinatago ang iyong data';

  @override
  String get privacyRetentionBody =>
      'Itinatago namin ang lahat ng data hangga\'t kinakailangan habang sinusuri ang proyekto (pangangalap ng data). Pagkatapos ng proyekto, permanenteng buburahin ang lahat ng data sa online service ng Fundsy. Mananatili ang kopya sa iyong phone hanggang burahin mo ito sa pamamagitan ng pag-log out, pagbura ng iyong account o pag-uninstall ng Fundsy.\n\nHabang isinasagawa ang proyekto, may data na mas maagang binubura:\n• Sa iyong phone: nananatili ang iyong data hanggang burahin mo ito, mag-log out ka o burahin mo ang iyong account. Kapag nag-log out ka, bina-backup ang anumang hindi pa naka-save na pagbabago, at saka binubura ang data ng Fundsy sa phone na iyon.\n• Ang iyong account at data sa pananalapi sa online backup ng Fundsy: itinatago hanggang matapos ang proyekto o burahin mo ang iyong account, alinman ang mauna. Kapag binura mo ang iyong account, agad na mabubura ang mga ito, kasama ang iyong mga kagustuhan, access log, naka-log in na phone at resulta ng pagsusuri ng panganib.\n• Mga access log: 90 araw.\n• Mga resulta ng pagsusuri ng panganib: 30 araw.\n• Limit sa chat: 24 na oras. Hindi itinatago ang mga mensahe sa chat.\n• Mga verification code: hindi na gumagana pagkalipas ng ilang minuto at binubura pagkatapos ng 1 araw.\n• Mga naka-log in na phone: inaalis kapag nag-log out ka, o 30 araw pagkatapos huling gamitin ang phone.\n• Mga pag-sign up na hindi kailanman na-verify ang email address: binubura pagkatapos ng 7 araw.\n• Mga bilang ng paulit-ulit na pagsubok: binubura kapag tapos na ang kanilang panahon.';

  @override
  String get privacySecurityTitle =>
      'Paano namin pinoprotektahan ang iyong data';

  @override
  String get privacySecurityBody =>
      '• Dumadaan ang data sa pagitan ng app at ng online service ng Fundsy sa naka-encrypt na koneksyon (HTTPS).\n• Itinatago lang sa ginulong anyo ang mga password, verification code at ang mga susi na nagpapanatili sa iyong naka-log in.\n• May sariling pag-log in ang bawat phone, na natatapos pagkatapos ng 30 araw na hindi ginagamit. Puwede mong i-log out ang anumang phone mula sa Seguridad.\n• Nakahiwalay ang iyong data sa data ng ibang user: ang sa iyo lang ang binabasa at binabago ng Fundsy.\n• Ang online service lang ng Fundsy ang nakaka-access sa database. Ine-encrypt ng Render ang nakaimbak na data.\n• May limitasyon ang mga paulit-ulit na pagsubok (pag-log in, mga code, mga kahilingan sa AI).\n• Pinoprotektahan ng sariling seguridad ng iyong phone ang data na nasa phone mo, kaya gumamit ng screen lock. Puwede mo ring i-on ang dalawang hakbang na pag-log in gamit ang code na ipinapadala sa email, i-lock ang Fundsy gamit ang iyong fingerprint, mukha o PIN ng phone, tingnan ang iyong mga access log, at i-log out ang mga phone na hindi mo kilala.';

  @override
  String get privacyRightsTitle => 'Ang iyong mga karapatan';

  @override
  String get privacyRightsBody =>
      'Sa ilalim ng Data Privacy Act, may karapatan kang:\n• malaman kung paano ginagamit ang iyong data (ang patakarang ito);\n• ma-access ang iyong data: nasa app ang lahat ng itinala mo, at puwede kang humingi sa amin ng kopya sa karaniwang format sa pamamagitan ng pagsulat sa noreply.fundsy@gmail.com;\n• itama ang iyong data: i-edit ang iyong mga transaksyon, account at iba pang tala, at ang iyong pangalan sa Account;\n• tumutol at bawiin ang iyong pahintulot: puwede mong itigil ang paggamit ng mga AI feature anumang oras, o burahin ang iyong account;\n• ipabura ang iyong data: binubura ito ng “Burahin ang account” sa Account mula sa iyong phone at sa online backup ng Fundsy;\n• magsampa ng reklamo sa National Privacy Commission (privacy.gov.ph).';

  @override
  String get privacyPermissionsTitle => 'Mga pahintulot sa device';

  @override
  String get privacyPermissionsBody =>
      'Humihingi lang ng pahintulot ang Fundsy kapag ginamit mo ang feature na nangangailangan nito, at gumagana ito kahit wala ang pahintulot:\n• Camera at mga litrato: para mag-scan ng mga resibo.\n• Mikropono at speech recognition: para sa voice typing sa paghahanap at sa chat.\n• Mga file: ang statement file lang na pinili mong i-import.\n• Mga notification: para sa mga paalala. Puwede mong i-off ang mga ito sa Mga Kagustuhan.\n• Pag-unlock gamit ang fingerprint o mukha: para sa lock ng app, kung i-on mo ito sa Seguridad.\n• Internet: para i-backup ang iyong data at gamitin ang mga AI feature.';

  @override
  String get privacyChildrenTitle => 'Mga bata';

  @override
  String get privacyChildrenBody =>
      'Hindi para sa sinumang wala pang 18 taong gulang ang Fundsy, at hindi namin sinasadyang kolektahin ang kanilang impormasyon. Kung sa tingin mo ay may account ang isang taong wala pang 18, sumulat sa amin at buburahin namin ito.';

  @override
  String get privacyChangesTitle => 'Mga pagbabago sa patakarang ito';

  @override
  String get privacyChangesBody =>
      'Kapag binago namin ang patakarang ito, ia-update namin ang petsa sa itaas at sasabihin namin sa iyo sa app bago magkabisa ang mga pagbabago.';

  @override
  String get privacyContactTitle => 'Makipag-ugnayan sa amin';

  @override
  String get privacyContactBody =>
      'Para sa mga tanong tungkol sa iyong privacy o para gamitin ang iyong mga karapatan, sumulat sa amin sa noreply.fundsy@gmail.com.';

  @override
  String get errorCheckEntries =>
      'May mga detalyeng hindi tama. Pakisuri at subukang muli.';

  @override
  String get errorAccountTypeLocked => 'Hindi mapapalitan ang uri ng account.';

  @override
  String errorAccountHasTransactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ginagamit ang account na ito sa $count transaksyon.',
    );
    return '$_temp0';
  }

  @override
  String errorAccountHasSchedules(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Ginagamit ang account na ito sa $count nakaiskedyul na transaksyon.',
    );
    return '$_temp0';
  }

  @override
  String get errorCategoryTypeLocked =>
      'Hindi mapapalitan ang uri ng kategorya.';

  @override
  String errorCategoryInTransactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ginagamit ang kategoryang ito sa $count transaksyon.',
    );
    return '$_temp0';
  }

  @override
  String errorCategoryInSchedules(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Ginagamit ang kategoryang ito sa $count nakaiskedyul na transaksyon.',
    );
    return '$_temp0';
  }

  @override
  String errorCategoryInEarnedInterest(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Ginagamit ang kategoryang ito sa kinitang interes ng $count account.',
    );
    return '$_temp0';
  }

  @override
  String get errorMoneyBagShort => 'Kulang ang pera sa money bag.';

  @override
  String get errorBudgetShort =>
      'Kulang ang pondo ng budget na ito para ilipat.';

  @override
  String get errorGoalShort => 'Kulang ang pondo ng layuning ito para ilipat.';

  @override
  String get errorOnlyExpenseBudgets =>
      'Mga kategorya ng gastos lang ang puwedeng i-budget.';

  @override
  String errorAccountClosedForSchedules(String account) {
    return 'Sarado ang $account. Buksan itong muli para makapag-iskedyul ng transaksyon.';
  }

  @override
  String get errorScheduleNeedsIncomeCategory =>
      'Kailangan nito ng kategorya ng kita.';

  @override
  String get errorScheduleNeedsExpenseCategory =>
      'Kailangan nito ng kategorya ng gastos.';

  @override
  String get errorTransferLegEdit =>
      'Bahagi ito ng isang paglilipat. I-edit na lang ang paglilipat.';

  @override
  String get errorTransferLegDelete =>
      'Bahagi ito ng isang paglilipat. Burahin na lang ang paglilipat.';

  @override
  String get errorTransactionKindLocked =>
      'Hindi mapapalitan ang uri ng transaksyong ito.';

  @override
  String get errorTransferWithinBudgetHasNoCategory =>
      'Nananatili ang paglilipat na ito sa iisang panig ng budget, kaya wala itong kategorya.';

  @override
  String get errorTransferAcrossBudgetNeedsCategory =>
      'Naglilipat ng pera palabas o papasok sa budget ang paglilipat na ito, kaya kailangan nito ng kategorya.';

  @override
  String get errorLeavingBudgetNeedsExpense =>
      'Kailangan ng kategorya ng gastos ang perang lumalabas sa budget.';

  @override
  String get errorEnteringBudgetNeedsIncome =>
      'Kailangan ng kategorya ng kita ang perang pumapasok sa budget.';

  @override
  String errorAccountClosedForTransactions(String account) {
    return 'Sarado ang $account. Buksan itong muli para makapagtala ng transaksyon.';
  }

  @override
  String get errorAccountNotFound => 'Wala na ang account na ito.';

  @override
  String get errorCategoryNotFound => 'Wala na ang kategoryang ito.';

  @override
  String get errorTransactionNotFound =>
      'Wala na ang transaksyong ito o ang isa sa mga account nito.';

  @override
  String get errorRecordNotFound => 'Wala na ang item na ito.';

  @override
  String get errorBudgetOrGoalNotFound => 'Wala na ang budget o layuning ito.';

  @override
  String get accountTypeCash => 'Cash';

  @override
  String get accountTypeCredit => 'Credit';

  @override
  String get accountTypeAsset => 'Ari-arian';

  @override
  String get accountTypeLiability => 'Utang';

  @override
  String get accountTypeLoan => 'Loan';

  @override
  String get categoryTypeIncome => 'Kita';

  @override
  String get categoryTypeExpense => 'Gastos';

  @override
  String get goalTypeVariable => 'Nababago';

  @override
  String get goalTypeFixed => 'Nakapirmi';

  @override
  String get frequencyDaily => 'Araw-araw';

  @override
  String get frequencyWeekly => 'Lingguhan';

  @override
  String get frequencyBiWeekly => 'Kada dalawang linggo';

  @override
  String get frequencySemiMonthly => 'Dalawang beses kada buwan';

  @override
  String get frequencyMonthly => 'Buwanan';

  @override
  String get frequencyQuarterly => 'Kada tatlong buwan';

  @override
  String get frequencySemiAnnually => 'Kada anim na buwan';

  @override
  String get frequencyAnnually => 'Taunan';

  @override
  String get reportPeriodWeekShort => 'L';

  @override
  String get reportPeriodMonthShort => 'B';

  @override
  String get reportPeriodYearShort => 'T';

  @override
  String get reportPeriodWeek => '1 linggo';

  @override
  String get reportPeriodMonth => '1 buwan';

  @override
  String get reportPeriodYear => '1 taon';

  @override
  String get searchKindAccounts => 'Mga Account';

  @override
  String get searchKindCategories => 'Mga Kategorya';

  @override
  String get searchKindGoals => 'Mga Layunin';

  @override
  String get searchKindTransactions => 'Mga Transaksyon';

  @override
  String get transactionTypeInflow => 'Pumasok';

  @override
  String get transactionTypeOutflow => 'Lumabas';

  @override
  String get transactionTypeTransfer => 'Paglilipat';

  @override
  String get transactionTypeIncome => 'Kita';

  @override
  String get transactionTypeExpense => 'Gastos';

  @override
  String get transactionSortNewestFirst => 'Pinakabago muna';

  @override
  String get transactionSortOldestFirst => 'Pinakaluma muna';

  @override
  String get transactionSortHighestAmount => 'Pinakamalaking halaga';

  @override
  String get transactionSortLowestAmount => 'Pinakamaliit na halaga';

  @override
  String get transactionPeriodUpcoming => 'Paparating';

  @override
  String get transactionPeriodToday => 'Ngayong araw';

  @override
  String get transactionPeriodYesterday => 'Kahapon';

  @override
  String get transactionPeriodThisWeek => 'Ngayong linggo';

  @override
  String get transactionPeriodLastWeek => 'Noong nakaraang linggo';

  @override
  String get transactionPeriodThisMonth => 'Ngayong buwan';

  @override
  String get transactionPeriodLastMonth => 'Noong nakaraang buwan';

  @override
  String get transactionPeriodLongAgo => 'Matagal na';

  @override
  String get comingSoon => 'Paparating na ang screen na ito.';

  @override
  String get previousMonth => 'Nakaraang buwan';

  @override
  String get nextMonth => 'Susunod na buwan';

  @override
  String get showPassword => 'Ipakita ang password';

  @override
  String get hidePassword => 'Itago ang password';

  @override
  String get navHome => 'Home';

  @override
  String get navAccounts => 'Mga Account';

  @override
  String get navPlan => 'Plano';

  @override
  String get navTransactions => 'Mga Transaksyon';

  @override
  String get addTransaction => 'Magdagdag ng transaksyon';

  @override
  String get search => 'Maghanap';

  @override
  String get notifications => 'Mga Notification';

  @override
  String notificationsNew(String count) {
    return 'Mga Notification, $count bago';
  }

  @override
  String get riskAnalysis => 'Pagsusuri ng Panganib';

  @override
  String get chat => 'Chat';

  @override
  String get pickADate => 'Pumili ng petsa';

  @override
  String get clearDate => 'I-clear ang petsa';

  @override
  String get startingBalance => 'Panimulang balanse';

  @override
  String get unknownAccount => 'Hindi kilalang account';

  @override
  String dateRangeFrom(String date) {
    return 'Mula $date';
  }

  @override
  String dateRangeUntil(String date) {
    return 'Hanggang $date';
  }

  @override
  String get validationPreferredNameRequired =>
      'Kailangan ang gustong pangalan.';

  @override
  String get validationNameTooShort =>
      'Dapat hindi bababa sa 2 character ang pangalan.';

  @override
  String get validationEmailRequired => 'Kailangan ang email address.';

  @override
  String get validationEmailInvalid => 'Maglagay ng wastong email address.';

  @override
  String get validationPasswordRequired => 'Kailangan ang password.';

  @override
  String validationPasswordNeeds(String missing) {
    return 'Kailangan ng password ang: $missing.';
  }

  @override
  String get validationConfirmPassword => 'Pakikumpirma ang iyong password.';

  @override
  String get validationPasswordsDontMatch =>
      'Hindi magkatugma ang mga password.';

  @override
  String passwordRuleLength(String count) {
    return 'Hindi bababa sa $count character';
  }

  @override
  String get passwordRuleLowercase => 'Isang maliit na titik';

  @override
  String get passwordRuleUppercase => 'Isang malaking titik';

  @override
  String get passwordRuleNumber => 'Isang numero';

  @override
  String get passwordRuleSpecial => 'Isang espesyal na character';

  @override
  String get logInFailed => 'Hindi maka-log in. Pakisubukang muli.';

  @override
  String get welcomeBack => 'Maligayang pagbabalik';

  @override
  String get logInSubtitle =>
      'Mag-log in para ipagpatuloy ang pamamahala ng iyong pananalapi.';

  @override
  String get emailHint => 'ikaw@example.com';

  @override
  String get passwordLabel => 'Password';

  @override
  String get enterPasswordHint => 'Ilagay ang iyong password';

  @override
  String get logIn => 'Mag-log in';

  @override
  String get noAccountPrompt => 'Wala ka pang account?';

  @override
  String get signUp => 'Mag-sign up';

  @override
  String get signUpStepNameTitle => 'Ano ang itatawag namin sa iyo?';

  @override
  String get signUpStepNameSubtitle =>
      'Ilagay ang pangalang gusto mong gamitin namin.';

  @override
  String get signUpStepEmailTitle => 'Ano ang iyong email?';

  @override
  String get signUpStepEmailSubtitle =>
      'Gagamitin mo ito sa pag-log in sa Fundsy.';

  @override
  String get signUpStepPasswordTitle => 'Gumawa ng password';

  @override
  String get signUpStepPasswordSubtitle =>
      'Gawin itong matibay para ligtas ang iyong pananalapi.';

  @override
  String get signUpStepConfirmTitle => 'Kumpirmahin ang iyong password';

  @override
  String get signUpStepConfirmSubtitle =>
      'I-type muli ang iyong password para matiyak na tugma ito.';

  @override
  String signUpPrivacyAgreement(String policy) {
    return 'Sa pag-sign up sa Fundsy, sumasang-ayon ka sa $policy ng app.';
  }

  @override
  String get signUpFailed => 'Hindi maka-sign up. Pakisubukang muli.';

  @override
  String get back => 'Bumalik';

  @override
  String get next => 'Susunod';

  @override
  String get preferredName => 'Gustong pangalan';

  @override
  String get preferredNameHint => 'hal. Alex';

  @override
  String get createPasswordHint => 'Gumawa ng password';

  @override
  String get confirmPassword => 'Kumpirmahin ang password';

  @override
  String get reenterPasswordHint => 'Ilagay muli ang iyong password';

  @override
  String stepOf(String current, String total) {
    return 'Hakbang $current sa $total';
  }

  @override
  String get onboardingTitle => 'Kontrolado ang iyong pera.';

  @override
  String get onboardingSubtitle =>
      'Mag-budget, magplano, at maunahan ang mga panganib.';

  @override
  String get getStarted => 'Magsimula';

  @override
  String get haveAccountPrompt => 'May account ka na?';

  @override
  String ordinal(String n) {
    return 'ika-$n';
  }

  @override
  String get commonAdd => 'Idagdag';

  @override
  String get commonName => 'Pangalan';

  @override
  String get commonIcon => 'Icon';

  @override
  String get commonCustom => 'Custom';

  @override
  String get chooseAnIcon => 'Pumili ng icon';

  @override
  String get validationEnterAmount => 'Maglagay ng halaga.';

  @override
  String get validationValidAmount => 'Maglagay ng wastong halaga.';

  @override
  String get validationPositiveAmount => 'Maglagay ng positibong halaga.';

  @override
  String get validationGreaterThanZero => 'Dapat mas malaki sa zero.';

  @override
  String get validationEnterRate => 'Maglagay ng rate, hal. 2.5.';

  @override
  String get validationPercentRange => 'Dapat nasa pagitan ng 0 at 100.';

  @override
  String get validationChooseDay => 'Pumili ng araw.';

  @override
  String get semiMonthlyFirstAndFifteenth => 'Ika-1 at ika-15 na araw ng buwan';

  @override
  String get semiMonthlyFifteenthAndLast => 'Ika-15 at huling araw ng buwan';

  @override
  String get paymentDays => 'Mga araw ng bayad';

  @override
  String get firstDay => 'Unang araw';

  @override
  String get secondDay => 'Ikalawang araw';

  @override
  String get lastDay => 'Huling araw';

  @override
  String get stepOneOfTwo => 'Hakbang 1 sa 2';

  @override
  String get stepTwoOfTwo => 'Hakbang 2 sa 2';

  @override
  String get reminderBeforeDue =>
      'Makatanggap ng notification bago ang takdang petsa.';

  @override
  String get accountOptionCashTitle => 'Cash o Bank Account';

  @override
  String get accountOptionCashDescription =>
      'Ang iyong pisikal na pera, digital wallet, o bank account.';

  @override
  String get accountOptionCreditDescription => 'Ang iyong credit card.';

  @override
  String get accountOptionLiabilityDescription => 'Mga bagay na inutang mo.';

  @override
  String get accountOptionLoanDescription => 'Ang iyong mga loan sa bangko.';

  @override
  String get includeOnBudget => 'Isama sa budget';

  @override
  String get includeOnBudgetOnDescription =>
      'Mapupunta sa money bag ang kita rito, at bibilangin sa mga budget ang gastos nito.';

  @override
  String get includeOnBudgetOffDescription =>
      'Kasama lang sa iyong net worth, hindi sa budget.';

  @override
  String get includeOnBudgetLocked =>
      'Pinili noong idinagdag ang account. Hindi na ito mapapalitan.';

  @override
  String get dayCountActual360 =>
      'Kinukuwenta ang interes batay sa 360 araw na taon.';

  @override
  String get dayCountActual365 =>
      'Kinukuwenta ang interes batay sa 365 araw na taon.';

  @override
  String get dayCountActualActual =>
      'Kinukuwenta ang interes batay sa aktuwal na bilang ng araw sa taon.';

  @override
  String get editAccount => 'I-edit ang account';

  @override
  String get newAccount => 'Bagong account';

  @override
  String get accountTypeQuestion => 'Anong uri ng account ito?';

  @override
  String get accountDetails => 'Mga detalye ng account';

  @override
  String accountTypeDetails(String type) {
    return 'Mga detalye ng $type';
  }

  @override
  String get accountNameHintCash => 'hal. Wallet';

  @override
  String get accountNameHintCredit => 'hal. BDO Credit Card';

  @override
  String get accountNameHintAsset => 'hal. Retirement Fund';

  @override
  String get accountNameHintLiability => 'hal. Utang kay Nanay';

  @override
  String get accountNameHintLoan => 'hal. Car Loan';

  @override
  String get accountNameRequired => 'Ilagay ang pangalan ng account.';

  @override
  String get startingBalanceBorrowed => 'Panimulang balanse (halagang hiniram)';

  @override
  String get startingBalanceOwedHint => 'Halagang inutang mo, hal. 5,000.00';

  @override
  String get amountHint => 'hal. 5,000.00';

  @override
  String get earnsInterest => 'Kumikita ng interes';

  @override
  String get earnsInterestOnDescription =>
      'Awtomatikong naitatala ang interes sa bawat payout. I-off para ihinto ito; mananatili ang mga detalye ng interes.';

  @override
  String get earnsInterestOffDescription =>
      'I-on para sa mga savings o checking account na nagbibigay ng interes. Awtomatiko itong naitatala sa bawat payout.';

  @override
  String get interestRateLabel => 'Interest rate (% kada taon)';

  @override
  String get withholdingTaxLabel => 'Withholding tax (%)';

  @override
  String get withholdingTaxHint => 'hal. 20';

  @override
  String get requiredDailyBalance =>
      'Kailangang balanse araw-araw para kumita ng interes';

  @override
  String get requiredDailyBalanceHint => 'hal. 10,000.00 (0 kung wala)';

  @override
  String get dayCountConvention => 'Day count convention';

  @override
  String get payoutCycle => 'Cycle ng payout';

  @override
  String get payoutCycleHint => 'Gaano kadalas ibinibigay ang interes';

  @override
  String get payoutCycleRequired => 'Pumili ng cycle ng payout.';

  @override
  String get interestStartsOn => 'Nagsisimula ang interes sa';

  @override
  String get interestStartsOnHint =>
      'Binibilang ang mga payout period mula sa petsang ito';

  @override
  String get interestStartRequired => 'Piliin ang petsa ng simula ng interes.';

  @override
  String get creditLimit => 'Credit limit';

  @override
  String get statementDay => 'Araw ng statement';

  @override
  String dayOfMonth(String day) {
    return '$day na araw ng buwan';
  }

  @override
  String get statementDayHint => 'Araw na ginagawa ang iyong statement';

  @override
  String get statementDayRequired => 'Piliin ang araw ng statement.';

  @override
  String get paymentGracePeriod => 'Palugit sa pagbabayad';

  @override
  String graceDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count araw pagkatapos ng statement',
    );
    return '$_temp0';
  }

  @override
  String get gracePeriodHint => 'Mga araw bago ang takdang bayad';

  @override
  String get gracePeriodRequired => 'Piliin ang palugit.';

  @override
  String get reminderCreditDue =>
      'Makatanggap ng notification bago ang takdang bayad ng iyong credit card.';

  @override
  String get dueDateOptional => 'Takdang petsa (opsyonal)';

  @override
  String get dueDateHint => 'Kung kailan ito dapat bayaran';

  @override
  String get loanStartDate => 'Petsa ng simula ng loan';

  @override
  String get loanStartDateHint => 'Kung kailan inilabas ang loan';

  @override
  String get loanStartRequired => 'Piliin ang petsa ng simula ng loan.';

  @override
  String get contractualRate => 'Taunang contractual rate (%)';

  @override
  String get contractualRateHint => 'hal. 12';

  @override
  String get loanTermMonths => 'Termino ng loan (buwan)';

  @override
  String get loanTermRequired => 'Ilagay ang termino ng loan sa buwan.';

  @override
  String get loanTermMin => 'Dapat hindi bababa sa isang buwan.';

  @override
  String get paymentCycle => 'Cycle ng bayad';

  @override
  String get paymentCycleHint => 'Gaano kadalas kang nagbabayad';

  @override
  String get paymentCycleRequired => 'Pumili ng cycle ng bayad.';

  @override
  String get reminderEachPayment =>
      'Makatanggap ng notification bago ang bawat takdang bayad.';

  @override
  String transferDescription(String source, String destination) {
    return 'Paglilipat mula $source papunta sa $destination';
  }

  @override
  String get accountFallback => 'account';

  @override
  String get accountsAndCategoriesLoadFailed =>
      'Hindi ma-load ang iyong mga account at kategorya.';

  @override
  String get editScheduledTransaction =>
      'I-edit ang nakaiskedyul na transaksyon';

  @override
  String get editTransaction => 'I-edit ang transaksyon';

  @override
  String get newScheduledTransaction => 'Bagong nakaiskedyul na transaksyon';

  @override
  String get newTransaction => 'Bagong transaksyon';

  @override
  String get schedule => 'I-iskedyul';

  @override
  String get dateLabel => 'Petsa';

  @override
  String get timeLabel => 'Oras';

  @override
  String get amountLabel => 'Halaga';

  @override
  String get noteOptional => 'Tala (opsyonal)';

  @override
  String get noteHint => 'Magdagdag ng iba pang detalye';

  @override
  String get reminderBeforePosts =>
      'Makatanggap ng notification bago ito maitala.';

  @override
  String get postingDays => 'Mga araw ng pagtatala';

  @override
  String get endsOnOptional => 'Matatapos sa (opsyonal)';

  @override
  String get endsOnHint => 'Umuulit hanggang ihinto mo';

  @override
  String get endsOnAfterStart => 'Pumili ng petsa sa o pagkatapos ng una.';

  @override
  String get accountLabel => 'Account';

  @override
  String get addInflowAccountFirst =>
      'Magdagdag muna ng cash o asset na account.';

  @override
  String get addOutflowAccountFirst =>
      'Magdagdag muna ng cash, credit o asset na account.';

  @override
  String get descriptionLabel => 'Paglalarawan';

  @override
  String get fromLabel => 'Mula';

  @override
  String get toLabel => 'Papunta';

  @override
  String get addAccountFirst => 'Magdagdag muna ng account.';

  @override
  String get addAnotherAccount =>
      'Magdagdag ng isa pang account na paglilipatan.';

  @override
  String get leavingBudgetNeedsCategory =>
      'Kailangang may kategorya ang perang lumalabas sa iyong budget.';

  @override
  String get enteringBudgetNeedsCategory =>
      'Kailangang may kategorya ang perang pumapasok sa iyong budget.';

  @override
  String repeatsCycle(String cycle) {
    return 'Umuulit $cycle';
  }

  @override
  String get repeat => 'Ulitin';

  @override
  String scheduledOnce(String date) {
    return 'Nakaiskedyul: awtomatiko itong maitatala sa $date.';
  }

  @override
  String scheduledRepeats(String cycle, String date) {
    return 'Umuulit $cycle, simula $date. Awtomatikong naitatala ang bawat isa.';
  }

  @override
  String get doesntRepeat => 'Hindi umuulit';

  @override
  String get recordedOnce =>
      'Isang beses lang maitatala, sa petsang pinili mo.';

  @override
  String get startingBalanceNoteInflow =>
      'Panimulang balanse (perang mayroon ka). Hindi mapapalitan ang account at direksyon nito.';

  @override
  String get startingBalanceNoteOutflow =>
      'Panimulang balanse (perang inutang mo). Hindi mapapalitan ang account at direksyon nito.';

  @override
  String get addAccount => 'Magdagdag ng account';

  @override
  String get pickAnAccount => 'Pumili ng account.';

  @override
  String closedSuffix(String name) {
    return '$name · Sarado';
  }

  @override
  String hiddenSuffix(String name) {
    return '$name · Nakatago';
  }

  @override
  String get selectHint => 'Pumili';

  @override
  String get categoryLabel => 'Kategorya';

  @override
  String get addIncomeCategoryFirst => 'Magdagdag muna ng kategorya ng kita.';

  @override
  String get addExpenseCategoryFirst =>
      'Magdagdag muna ng kategorya ng gastos.';

  @override
  String get addCategory => 'Magdagdag ng kategorya';

  @override
  String get pickACategory => 'Pumili ng kategorya.';

  @override
  String get pickIncomeCategory => 'Pumili ng kategorya ng kita.';

  @override
  String get pickExpenseCategory => 'Pumili ng kategorya ng gastos.';

  @override
  String get kindAsset => 'Ari-arian';

  @override
  String get kindBankAccount => 'Bank Account';

  @override
  String get kindCashOnHand => 'Cash na hawak';

  @override
  String get kindEWallet => 'E-Wallet';

  @override
  String get kindCreditCard => 'Credit card';

  @override
  String get kindLiability => 'Utang';

  @override
  String get kindLoan => 'Loan';

  @override
  String get outstandingBalance => 'Natitirang balanse';

  @override
  String get currentBalance => 'Kasalukuyang balanse';

  @override
  String percentUsed(String percent) {
    return '$percent% nagamit';
  }

  @override
  String amountRemaining(String amount) {
    return '$amount natitira';
  }

  @override
  String get netWorth => 'Net Worth';

  @override
  String get assets => 'Mga Ari-arian';

  @override
  String get liabilities => 'Mga Pananagutan';

  @override
  String get netWorthLoadFailed => 'Hindi ma-load ang iyong net worth.';

  @override
  String get accountsLoadFailed => 'Hindi ma-load ang iyong mga account.';

  @override
  String get noAccountsYet => 'Wala pang account';

  @override
  String get noAccountsMessage =>
      'I-tap ang “Magdagdag ng account” para idagdag ang iyong pera, card, ari-arian o utang.';

  @override
  String get onBudget => 'Kasama sa budget';

  @override
  String get excludedOnBudget => 'Hindi kasama sa budget';

  @override
  String get closedSection => 'Sarado';

  @override
  String get closeAccount => 'Isara ang account';

  @override
  String get reopenAccount => 'Buksan muli ang account';

  @override
  String get closeAccountBody =>
      'Hindi na lalabas sa mga form ang mga saradong account. Mananatili ang kanilang mga transaksyon, at puwede mong buksan muli ang account sa ibang pagkakataon.';

  @override
  String get reopenAccountBody => 'Lalabas muli sa mga form ang account.';

  @override
  String get close => 'Isara';

  @override
  String get reopen => 'Buksan muli';

  @override
  String get accountClosed => 'Naisara ang account.';

  @override
  String get accountReopened => 'Nabuksan muli ang account.';

  @override
  String get deleteAccountRecordTitle => 'Burahin ang account';

  @override
  String get deleteAccountRecordBody =>
      'Sigurado ka bang buburahin ang account na ito? Hindi na ito maibabalik.';

  @override
  String get accountDeleted => 'Nabura ang account.';

  @override
  String get cantDeleteAccount => 'Hindi mabura ang account';

  @override
  String cantDeleteAccountBody(String reason) {
    return '$reason Puwede mong isara na lang ang account para maitago ito sa mga form.';
  }

  @override
  String get tabTransactions => 'Mga Transaksyon';

  @override
  String get tabAmortization => 'Amortisasyon';

  @override
  String get importLabel => 'I-import';

  @override
  String get importTooltip => 'Mag-import ng bank statement (CSV o PDF)';

  @override
  String get moreActions => 'Iba pang aksyon';

  @override
  String get more => 'Iba pa';

  @override
  String get sortTransactions => 'Ayusin ang mga transaksyon';

  @override
  String get ascending => 'Pataas';

  @override
  String get descending => 'Pababa';

  @override
  String get sort => 'Ayusin';

  @override
  String get transactionsLoadFailed => 'Hindi ma-load ang mga transaksyon.';

  @override
  String get noTransactionsYet => 'Wala pang transaksyon';

  @override
  String get accountTransactionsEmpty =>
      'Lalabas dito ang mga transaksyong naitala sa account na ito.';

  @override
  String get transactionWord => 'Transaksyon';

  @override
  String get scheduleLoadFailed => 'Hindi ma-load ang iskedyul.';

  @override
  String get noPaymentSchedule => 'Walang iskedyul ng bayad';

  @override
  String get payments => 'Mga Bayad';

  @override
  String paymentsProgress(String paid, String total, String amount) {
    return '$paid sa $total na bayad ang nagawa · $amount ang nabayaran';
  }

  @override
  String paymentNumber(String number) {
    return 'Bayad $number';
  }

  @override
  String paymentNumberPaid(String number) {
    return 'Bayad $number · Bayad na';
  }

  @override
  String get goalVariableDescription =>
      'Pabago-bago at hindi pare-pareho ang halaga ng kontribusyon.';

  @override
  String get goalFixedDescription =>
      'Pare-pareho ang halaga ng kontribusyon at may regular na iskedyul.';

  @override
  String get editGoal => 'I-edit ang layunin';

  @override
  String get newGoal => 'Bagong layunin';

  @override
  String get goalTypeQuestion => 'Anong uri ng layunin ito?';

  @override
  String goalTypeGoal(String type) {
    return '$type na layunin';
  }

  @override
  String get goalDetails => 'Mga detalye ng layunin';

  @override
  String goalTypeGoalDetails(String type) {
    return 'Mga detalye ng $type na layunin';
  }

  @override
  String get goalNameHint => 'hal. Emergency Fund';

  @override
  String get goalNameRequired => 'Ilagay ang pangalan ng layunin.';

  @override
  String get targetAmount => 'Target na halaga';

  @override
  String get targetAmountRequired => 'Ilagay ang target na halaga.';

  @override
  String get startDate => 'Petsa ng simula';

  @override
  String get startDateHint => 'Kung kailan magsisimula ang mga kontribusyon';

  @override
  String get startDateRequired =>
      'Piliin kung kailan magsisimula ang mga kontribusyon.';

  @override
  String get goalTermMonths => 'Termino ng layunin (buwan)';

  @override
  String get goalTermRequired => 'Ilagay ang termino ng layunin sa buwan.';

  @override
  String get contributionPeriod => 'Panahon ng kontribusyon';

  @override
  String get contributionPeriodHint => 'Gaano kadalas kang nag-aambag';

  @override
  String get contributionPeriodRequired => 'Pumili ng panahon ng kontribusyon.';

  @override
  String get contributionDays => 'Mga araw ng kontribusyon';

  @override
  String get reminderEachContribution =>
      'Makatanggap ng notification bago ang bawat takdang kontribusyon.';

  @override
  String get goalLabel => 'Layunin';

  @override
  String get errorGoalNotFound => 'Wala na ang layuning ito.';

  @override
  String get goalNoFunds => 'Walang pondong maililipat ang layuning ito.';

  @override
  String get fundsMoved => 'Nailipat ang pondo.';

  @override
  String get goalMarkedAchieved => 'Minarkahang naabot ang layunin.';

  @override
  String get goalMarkedNotAchieved =>
      'Minarkahang hindi pa naabot ang layunin.';

  @override
  String get deleteGoal => 'Burahin ang layunin';

  @override
  String deleteGoalWithFunds(String name, String amount) {
    return 'Burahin ang “$name”? Babalik sa money bag ang $amount na pondo nito.';
  }

  @override
  String deleteGoalBody(String name) {
    return 'Burahin ang “$name”?';
  }

  @override
  String get goalDeleted => 'Nabura ang layunin.';

  @override
  String get achieved => 'Naabot na';

  @override
  String get totalFunded => 'Kabuuang napondohan';

  @override
  String get leftToReachGoal => 'Kulang pa para maabot ang layunin';

  @override
  String get moveFunds => 'Ilipat ang pondo';

  @override
  String get markAchieved => 'Markahang naabot';

  @override
  String get markAsNotAchieved => 'Markahang hindi pa naabot';

  @override
  String get markAsAchieved => 'Markahang naabot';

  @override
  String get contributionSchedule => 'Iskedyul ng kontribusyon';

  @override
  String contributionProgress(
    String funded,
    String total,
    String amount,
    String period,
  ) {
    return '$funded sa $total na kontribusyon ang napondohan · $amount bawat $period na yugto';
  }

  @override
  String contributionNumber(String number) {
    return 'Kontribusyon $number';
  }

  @override
  String contributionNumberFunded(String number) {
    return 'Kontribusyon $number · Napondohan';
  }

  @override
  String timeMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minuto',
    );
    return '$_temp0';
  }

  @override
  String timeHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count oras',
    );
    return '$_temp0';
  }

  @override
  String timeDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count araw',
    );
    return '$_temp0';
  }

  @override
  String timeWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count linggo',
    );
    return '$_temp0';
  }

  @override
  String timeMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count buwan',
    );
    return '$_temp0';
  }

  @override
  String timeYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count taon',
    );
    return '$_temp0';
  }

  @override
  String timeLeft(String time) {
    return '$time na lang';
  }

  @override
  String get dueNow => 'Takdang petsa na';

  @override
  String get scheduledTransaction => 'Nakaiskedyul na transaksyon';

  @override
  String get scheduledFinishedOrMissing =>
      'Tapos na o wala na ang nakaiskedyul na transaksyong ito.';

  @override
  String get scheduledMissing =>
      'Wala na ang nakaiskedyul na transaksyong ito.';

  @override
  String get deleteScheduledTransaction =>
      'Burahin ang nakaiskedyul na transaksyon';

  @override
  String get deleteScheduledBody =>
      'Hindi na ito maitatala muli. Mananatili ang mga transaksyong naitala na nito.';

  @override
  String editEarnedInterestOn(String account) {
    return 'I-edit ang kinitang interes sa $account';
  }

  @override
  String get earnedInterest => 'Kinitang interes';

  @override
  String get oneTime => 'Isang beses';

  @override
  String paidCycle(String cycle) {
    return 'Ibinibigay $cycle';
  }

  @override
  String get paidFrom => 'Binayaran mula sa';

  @override
  String get paidTo => 'Binayaran sa';

  @override
  String get dueDate => 'Takdang petsa';

  @override
  String get postsAt => 'Maitatala sa';

  @override
  String get firstDate => 'Unang petsa';

  @override
  String get ends => 'Matatapos';

  @override
  String get never => 'Hindi kailanman';

  @override
  String get paidBy => 'Binayaran ng';

  @override
  String get interest => 'Interes';

  @override
  String get period => 'Panahon';

  @override
  String get rate => 'Rate';

  @override
  String ratePerYear(String rate) {
    return '$rate% kada taon';
  }

  @override
  String get dayCount => 'Day count';

  @override
  String get grossInterest => 'Gross na interes';

  @override
  String get estimatedFromBalance => 'Tinantiya mula sa kasalukuyang balanse';

  @override
  String get withholdingTax => 'Withholding tax';

  @override
  String get interestStatement => 'STATEMENT NG INTERES';

  @override
  String get scheduledTransactionCaps => 'NAKAISKEDYUL NA TRANSAKSYON';

  @override
  String get descriptionCaps => 'PAGLALARAWAN';

  @override
  String get amountCaps => 'HALAGA';

  @override
  String get netInterest => 'Net na interes';

  @override
  String get total => 'Kabuuan';

  @override
  String inTime(String time) {
    return 'sa loob ng $time';
  }

  @override
  String get shortly => 'maya-maya';

  @override
  String creditedAutomatically(String when) {
    return 'Awtomatikong maikre-credit $when. Kinukuwenta ang huling halaga sa takdang petsa.';
  }

  @override
  String recordedAutomatically(String when) {
    return 'Awtomatikong maitatala $when.';
  }

  @override
  String get transaction => 'Transaksyon';

  @override
  String get deleteTransfer => 'Burahin ang paglilipat';

  @override
  String get deleteTransaction => 'Burahin ang transaksyon';

  @override
  String get deleteTransferBody =>
      'Buburahin ang magkabilang panig ng paglilipat na ito at maa-update ang balanse ng dalawang account. Hindi na ito maibabalik.';

  @override
  String get deleteTransactionBody =>
      'Sigurado ka bang buburahin ang transaksyong ito? Hindi na ito maibabalik.';

  @override
  String get transferDeleted => 'Nabura ang paglilipat.';

  @override
  String get transactionDeleted => 'Nabura ang transaksyon.';

  @override
  String get editTransfer => 'I-edit ang paglilipat';

  @override
  String get recordedBy => 'Itinala ng';

  @override
  String get note => 'Tala';

  @override
  String reference(String id) {
    return 'Ref. $id';
  }

  @override
  String get scheduledTransactions => 'Mga naka-iskedyul na transaksyon';

  @override
  String estimatedCycle(String cycle) {
    return '$cycle · Tantiya';
  }

  @override
  String get scheduledLoadFailed =>
      'Hindi ma-load ang iyong mga naka-iskedyul na transaksyon.';

  @override
  String get nothingScheduled => 'Walang naka-iskedyul';

  @override
  String get nothingScheduledBody =>
      'Pumili ng petsa sa hinaharap o ng pag-uulit kapag nagdagdag ka ng transaksyon, at lalabas ito rito.';

  @override
  String get budget => 'Badyet';

  @override
  String get budgetCategoryMissing => 'Wala na ang kategorya ng badyet na ito.';

  @override
  String get budgetNoFundsToMove =>
      'Walang pondong maililipat ang badyet na ito ngayong buwan.';

  @override
  String get hideCategoryTitle => 'Itago ang kategorya?';

  @override
  String get hideCategoryBody =>
      'Hindi na ito lalabas kapag pumipili ng kategorya, pero mananatili ang mga transaksyon at badyet nito. Para ibalik ito, i-tap ang icon ng mata sa pahina ng Mga Kategorya.';

  @override
  String get hide => 'Itago';

  @override
  String get categoryHiddenSnack =>
      'Naitago ang kategorya. Ipakita itong muli gamit ang icon ng mata sa Mga Kategorya.';

  @override
  String get categoryDeleted => 'Nabura ang kategorya.';

  @override
  String budgetMonthSubtitle(String month) {
    return 'Badyet · $month';
  }

  @override
  String get fundedThisMonth => 'Napondohan ngayong buwan';

  @override
  String get spent => 'Nagastos';

  @override
  String get hideCategory => 'Itago ang kategorya';

  @override
  String get editCategory => 'I-edit ang kategorya';

  @override
  String get deleteCategory => 'Burahin ang kategorya';

  @override
  String get transactions => 'Mga Transaksyon';

  @override
  String get noTransactions => 'Walang transaksyon';

  @override
  String nothingSpentIn(String month) {
    return 'Walang nagastos sa kategoryang ito noong $month.';
  }

  @override
  String get releaseToMoneyBag => 'Ibalik sa money bag';

  @override
  String get moneyBag => 'Money bag';

  @override
  String onlyInMoneyBag(String amount) {
    return '$amount lang ang laman ng money bag.';
  }

  @override
  String onlyCanBeMoved(String amount) {
    return '$amount lang ang maaaring ilipat.';
  }

  @override
  String get fundBudgetOrGoal => 'Pondohan ang badyet o layunin';

  @override
  String moneyBagAvailable(String amount, String month) {
    return '$amount sa money bag · pinopondohan ang mga badyet para sa $month';
  }

  @override
  String availableToMove(String amount) {
    return '$amount ang maaaring ilipat';
  }

  @override
  String get moveTo => 'Ilipat sa';

  @override
  String get chooseDestination => 'Piliin kung saan mapupunta ang pera.';

  @override
  String get noBudgetsOrGoals => 'Wala pang badyet o layunin';

  @override
  String get chooseBudgetOrGoal => 'Pumili ng badyet o layunin';

  @override
  String get fund => 'Pondohan';

  @override
  String get move => 'Ilipat';

  @override
  String get noMatchingTransactions => 'Walang tugmang transaksyon';

  @override
  String get noMatchingTransactionsBody =>
      'Subukang baguhin o i-clear ang iyong mga filter.';

  @override
  String get clearFilters => 'I-clear ang mga filter';

  @override
  String get filterTransactions => 'I-filter ang mga transaksyon';

  @override
  String get filter => 'Filter';

  @override
  String filterCount(String count) {
    return 'Filter ($count)';
  }

  @override
  String get removeFilter => 'Alisin ang filter';

  @override
  String get clearAll => 'I-clear lahat';

  @override
  String get yourTransactionsLoadFailed =>
      'Hindi ma-load ang iyong mga transaksyon.';

  @override
  String get typeLabel => 'Uri';

  @override
  String get allTypes => 'Lahat ng uri';

  @override
  String get allAccounts => 'Lahat ng account';

  @override
  String accountClosedSuffix(String name) {
    return '$name · Sarado';
  }

  @override
  String get allCategories => 'Lahat ng kategorya';

  @override
  String get dateRange => 'Saklaw ng petsa';

  @override
  String get anyDate => 'Kahit anong petsa';

  @override
  String get clearDates => 'I-clear ang mga petsa';

  @override
  String get reset => 'I-reset';

  @override
  String get apply => 'Ilapat';

  @override
  String budgetFundingLine(String funded, String sign, String carry) {
    return '$funded napondohan $sign $carry mula noong nakaraang buwan';
  }

  @override
  String get overspent => 'Lumampas';

  @override
  String get left => 'Natitira';

  @override
  String get overdraft => 'Overdraft';

  @override
  String get rolledOver => 'Inilipat mula noong nakaraan';

  @override
  String targetAmountLine(String amount) {
    return '$amount target na halaga';
  }

  @override
  String achievedSuffix(String text) {
    return '$text · Naabot';
  }

  @override
  String get moneyBagTitle => 'Money Bag';

  @override
  String get loadFailedTryAgain => 'Hindi ma-load. Subukang muli';

  @override
  String get fundsAssigned => 'Naitalaga ang pondo.';

  @override
  String get budgets => 'Mga Badyet';

  @override
  String get goals => 'Mga Layunin';

  @override
  String get budgetsLoadFailed => 'Hindi ma-load ang iyong mga badyet.';

  @override
  String get noBudgetsYet => 'Wala pang badyet';

  @override
  String get noBudgetsYetBody =>
      'I-tap ang “Magdagdag ng badyet” para maglaan ng pera sa isang kategorya ng gastos. Madadala ang badyet sa mga susunod na buwan.';

  @override
  String get addGoal => 'Magdagdag ng layunin';

  @override
  String get goalsLoadFailed => 'Hindi ma-load ang iyong mga layunin.';

  @override
  String get noGoalsYet => 'Wala pang layunin';

  @override
  String get noGoalsYetBody =>
      'I-tap ang “Magdagdag ng layunin” para magsimulang mag-ipon para sa isang bagay.';

  @override
  String get noTransactionsYetBody =>
      'I-tap ang + para itala ang perang pumapasok, lumalabas, o inililipat sa pagitan ng iyong mga account.';

  @override
  String get fundedLabel => 'Napondohan';

  @override
  String get income => 'Kita';

  @override
  String get expense => 'Gastos';

  @override
  String get noIncomeOrExpenses => 'Wala pang kita o gastos.';

  @override
  String get incomeExpenseLoadFailed =>
      'Hindi ma-load ang iyong mga kita at gastos.';

  @override
  String get incomesVsExpenses => 'Kita vs Gastos';

  @override
  String noSpendingPeriod(String period) {
    return 'Walang gastos $period.';
  }

  @override
  String noSpendingPeriodYet(String period) {
    return 'Wala pang gastos $period.';
  }

  @override
  String get periodThisWeek => 'ngayong linggo';

  @override
  String get periodThisMonth => 'ngayong buwan';

  @override
  String get periodThisYear => 'ngayong taon';

  @override
  String get spendingLoadFailed => 'Hindi ma-load ang iyong mga gastos.';

  @override
  String get mostSpentCategories => 'Mga Kategoryang Pinakamalaki ang Gastos';

  @override
  String get budgetSeries => 'Badyet';

  @override
  String get actual => 'Aktwal';

  @override
  String get addExpenseCategoryToCompare =>
      'Magdagdag ng kategorya ng gastos para maihambing ang mga badyet sa paggastos.';

  @override
  String get nothingFundedOrSpent =>
      'Walang napondohan o nagastos ngayong buwan.';

  @override
  String get budgetsVsActuals => 'Badyet vs Aktwal';

  @override
  String get categories => 'Mga Kategorya';

  @override
  String shareOfSpending(String percent) {
    return '$percent ng gastos';
  }

  @override
  String totalSpentAmount(String amount) {
    return 'Kabuuang nagastos $amount';
  }

  @override
  String get noSpending => 'Walang gastos';

  @override
  String get totalSpent => 'Kabuuang nagastos';

  @override
  String deleteCategoryNamed(String name) {
    return 'Burahin ang “$name”?';
  }

  @override
  String deleteCategoryNamedFunds(String name) {
    return 'Burahin ang “$name”? Babalik sa money bag ang anumang pondo sa badyet nito.';
  }

  @override
  String transactionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transaksyon',
    );
    return '$_temp0';
  }

  @override
  String get newCategory => 'Bagong kategorya';

  @override
  String get categoryNameHint => 'hal. Grocery';

  @override
  String get enterCategoryName => 'Maglagay ng pangalan ng kategorya.';

  @override
  String get chooseAnIconError => 'Pumili ng icon.';

  @override
  String get categoryMissing => 'Wala na ang kategoryang ito.';

  @override
  String noCategoriesOfType(String type) {
    return 'Walang kategoryang $type';
  }

  @override
  String get tapPlusToAdd => 'I-tap ang + para magdagdag.';

  @override
  String get showCategory => 'Ipakita ang kategorya';

  @override
  String get deleteCategoryConfirm =>
      'Sigurado ka bang gusto mong burahin ang kategoryang ito?';

  @override
  String get cannotDeleteCategory => 'Hindi mabura ang kategorya';

  @override
  String get chooseIcon => 'Pumili ng icon';

  @override
  String get voiceUnavailable =>
      'Hindi magamit ang voice search. Payagan ang Fundsy na gamitin ang mikropono at subukang muli.';

  @override
  String get voiceStopped => 'Huminto ang voice search. Subukang muli.';

  @override
  String get voiceNoMatch =>
      'Hindi ko iyon narinig nang maayos. I-tap ang mikropono at subukang muli.';

  @override
  String get voiceAllowMic =>
      'Payagan ang Fundsy na gamitin ang mikropono para makapaghanap gamit ang boses.';

  @override
  String get voiceNeedsConnection =>
      'Kailangan ng internet para sa voice search.';

  @override
  String get listeningEllipsis => 'Nakikinig…';

  @override
  String get searchFundsy => 'Maghanap sa Fundsy';

  @override
  String get stopListening => 'Huminto sa pakikinig';

  @override
  String get searchByVoice => 'Maghanap gamit ang boses';

  @override
  String get searchLoadFailed =>
      'Hindi ma-load ang iyong data para sa paghahanap.';

  @override
  String get searchListeningHint =>
      'Nakikinig… magsabi ng pangalan, paglalarawan, halaga o petsa.';

  @override
  String get searchIdleHint =>
      'Maghanap ng mga account, kategorya, layunin at transaksyon ayon sa pangalan, paglalarawan, tala, halaga o petsa.';

  @override
  String get noMatchesYet => 'Wala pang tugma.';

  @override
  String noResultsFor(String query) {
    return 'Walang resulta para sa “$query”.';
  }

  @override
  String allCount(String count) {
    return 'Lahat ($count)';
  }

  @override
  String labelCount(String label, String count) {
    return '$label ($count)';
  }

  @override
  String get hidden => 'Nakatago';

  @override
  String get listening => 'Nakikinig';

  @override
  String get calendar => 'Kalendaryo';

  @override
  String get inflowThisMonth => 'Pumasok ngayong buwan';

  @override
  String get outflowThisMonth => 'Lumabas ngayong buwan';

  @override
  String inAmount(String amount) {
    return 'Pasok: $amount';
  }

  @override
  String outAmount(String amount) {
    return 'Labas: $amount';
  }

  @override
  String get tapDayForAmounts =>
      'I-tap ang isang araw para sa eksaktong halaga.';

  @override
  String get monthLoadFailed => 'Hindi ma-load ang buwang ito.';

  @override
  String get upcomingLoadFailed =>
      'Hindi ma-load ang iyong mga paparating na transaksyon.';

  @override
  String get upcoming => 'Paparating';

  @override
  String get seeAll => 'Tingnan lahat';

  @override
  String get onDueDate => 'Sa mismong takdang petsa';

  @override
  String daysBeforeDue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days araw bago ang takdang petsa',
    );
    return '$_temp0';
  }

  @override
  String get reminderDefaultDescription =>
      'Makatanggap ng abiso bago ang takdang petsa.';

  @override
  String get setAReminder => 'Magtakda ng paalala';

  @override
  String get remindMe => 'Paalalahanan ako';

  @override
  String get noNotificationsYet =>
      'Wala pang abiso. Lalabas dito ang mga paalalang itinakda mo kapag naipadala na ang mga ito.';

  @override
  String get notificationsLoadFailed => 'Hindi ma-load ang iyong mga abiso.';

  @override
  String get read => 'Nabasa na';

  @override
  String get unread => 'Hindi pa nababasa';

  @override
  String yesterdayAt(String time) {
    return 'Kahapon · $time';
  }

  @override
  String get scanReceipt => 'I-scan ang resibo';

  @override
  String get scanReceiptHint =>
      'Ipasok ang buong resibo sa frame, sa maliwanag na lugar.';

  @override
  String get capturePhoto => 'Kumuha ng litrato';

  @override
  String get openGallery => 'Pumili mula sa gallery';

  @override
  String get flashOff =>
      'Flash: nakapatay. I-tap para mag-flash sa pagkuha ng litrato';

  @override
  String get flashOn =>
      'Flash: bubukas sa pagkuha ng litrato. I-tap para panatilihing bukas ang ilaw';

  @override
  String get flashTorch => 'Flash: laging bukas ang ilaw. I-tap para patayin';

  @override
  String get flashUnavailable => 'Walang flash ang camera ng teleponong ito.';

  @override
  String get readingReceipt => 'Binabasa ang iyong resibo…';

  @override
  String get receiptTextTitle => 'Tekstong nakita sa resibo';

  @override
  String get receiptTextHint =>
      'Ito ang nabasa ng Fundsy mula sa iyong litrato. I-tap ang Kumpirmahin para punan ang transaksyon gamit ito.';

  @override
  String get receiptTextConfirm => 'Kumpirmahin';

  @override
  String get receiptScanned =>
      'Suriin ang mga detalye mula sa iyong resibo bago i-save.';

  @override
  String get errorReceiptNoText =>
      'Walang nakitang teksto. Subukang muli nang kita ang buong resibo at maliwanag.';

  @override
  String get errorReceiptUnreadable =>
      'Hindi mabasa ang mga detalye ng resibo. Subukan ang mas malinaw na litrato.';

  @override
  String get errorReceiptAiUnavailable =>
      'Hindi magamit ang pag-scan ng resibo sa ngayon. Subukan ulit mamaya, o ilagay mo mismo ang mga detalye.';

  @override
  String get cameraPermissionDenied =>
      'Payagan ang Fundsy na gamitin ang camera para makapag-scan ng resibo, o pumili ng litrato mula sa iyong gallery.';

  @override
  String get cameraUnavailable =>
      'Hindi available ang camera. Maaari ka pa ring pumili ng litrato mula sa iyong gallery.';

  @override
  String get galleryUnavailable => 'Hindi mabuksan ang iyong gallery.';

  @override
  String get statementSheetTitle => 'Mag-import ng bank statement';

  @override
  String get statementSheetBody =>
      'I-upload ang iyong bank statement bilang CSV o PDF file. Dapat may ganitong mga heading ang talaan nito.';

  @override
  String get statementColumnDateTime => 'Petsa at oras';

  @override
  String get statementColumnTime => 'Oras';

  @override
  String get statementColumnDescription => 'Paglalarawan';

  @override
  String get statementColumnDebit => 'Debit';

  @override
  String get statementColumnCredit => 'Credit';

  @override
  String get statementColumnCategory => 'Kategorya';

  @override
  String get statementColumnDateTimeHint =>
      'Kailangan, hal. 2026-12-11 13:45 o Dec 11, 2026';

  @override
  String get statementColumnDescriptionHint => 'Kailangan';

  @override
  String get statementColumnDebitHint =>
      'Perang lumabas. Kailangan kapag walang laman ang Credit';

  @override
  String get statementColumnCreditHint =>
      'Perang pumasok. Kailangan kapag walang laman ang Debit';

  @override
  String get statementColumnCategoryHint =>
      'Opsyonal. Pangalan ng isa sa iyong mga kategorya';

  @override
  String get statementChooseFile => 'Pumili ng file';

  @override
  String get statementChooseAnother => 'Pumili ng ibang file';

  @override
  String get statementFileFailed => 'Hindi mabuksan ang file.';

  @override
  String get statementReviewTitle => 'Suriin ang statement';

  @override
  String get statementNothingTitle => 'Walang statement na susuriin';

  @override
  String get statementNothingBody => 'Pumili ng CSV file na ii-import.';

  @override
  String statementSummary(String passed, String failed) {
    return 'Pumasa: $passed · Hindi pumasa: $failed';
  }

  @override
  String get statementHeadings => 'Mga heading';

  @override
  String statementRow(String row) {
    return 'Hilera $row';
  }

  @override
  String statementRowWith(String row, String detail) {
    return 'Hilera $row · $detail';
  }

  @override
  String statementHeadingsFound(String columns) {
    return 'Nakita: $columns';
  }

  @override
  String get statementRecords => 'Mga transaksyon';

  @override
  String get statementFixHint =>
      'Ayusin sa iyong file ang mga hilerang hindi pumasa, saka piliin itong muli.';

  @override
  String statementConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'I-import ang $count transaksyon',
    );
    return '$_temp0';
  }

  @override
  String statementImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Na-import ang $count transaksyon.',
    );
    return '$_temp0';
  }

  @override
  String statementIssueMissingHeadings(String columns) {
    return 'Kulang na heading: $columns.';
  }

  @override
  String statementIssueDuplicateHeading(String heading) {
    return 'Higit sa isang beses lumabas ang “$heading”.';
  }

  @override
  String get statementIssueNoRecords =>
      'Walang transaksyon ang file sa ilalim ng mga heading.';

  @override
  String statementIssueTooManyRecords(String max) {
    return 'Mahigit $max ang transaksyon sa file. Hatiin ito sa mas maliliit na file.';
  }

  @override
  String get statementIssueDateTimeMissing => 'Walang laman ang petsa at oras.';

  @override
  String statementIssueDateTimeInvalid(String value) {
    return 'Hindi wastong petsa at oras ang “$value”. Gamitin ang YYYY-MM-DD HH:MM o Dec 11, 2026.';
  }

  @override
  String get statementIssueDateTimeInFuture =>
      'Nasa hinaharap ang petsa at oras.';

  @override
  String get statementIssueDescriptionMissing =>
      'Walang laman ang paglalarawan.';

  @override
  String statementIssueDescriptionTooLong(String max) {
    return 'Mas mahaba sa $max character ang paglalarawan.';
  }

  @override
  String get statementIssueAmountMissing =>
      'Parehong walang laman ang Debit at Credit. Punan ang isa sa mga ito.';

  @override
  String get statementIssueAmountInBoth =>
      'Parehong may halaga ang Debit at Credit. Isa lang ang punan.';

  @override
  String statementIssueAmountInvalid(String column, String value) {
    return 'Hindi wastong halaga ang $column na “$value”.';
  }

  @override
  String statementIssueAmountNotPositive(String column) {
    return 'Dapat mas malaki sa zero ang $column.';
  }

  @override
  String statementIssueExpenseCategoryUnknown(String name) {
    return 'Walang kategorya ng gastos na “$name” ang pangalan.';
  }

  @override
  String statementIssueIncomeCategoryUnknown(String name) {
    return 'Walang kategorya ng kita na “$name” ang pangalan.';
  }

  @override
  String get errorStatementUnsupportedFile => 'Mag-upload ng CSV o PDF file.';

  @override
  String get errorStatementTooLarge => 'Mas malaki sa 5 MB ang file.';

  @override
  String get errorStatementUnreadable =>
      'Hindi mabasa ang file na ito. Siguraduhing CSV file ito.';

  @override
  String get errorStatementNotReady =>
      'Ayusin muna ang mga row na hindi pumasa bago mag-import.';

  @override
  String get statementPasswordTitle => 'Kailangan ng password';

  @override
  String get statementPasswordBody =>
      'Protektado ang PDF na ito. Ilagay ang password na ibinigay ng iyong bangko.';

  @override
  String get statementPasswordLabel => 'Password ng PDF';

  @override
  String get statementPasswordOpen => 'Buksan';

  @override
  String get errorStatementDuplicate =>
      'Na-import na sa account na ito ang ilan sa mga transaksyong ito.';

  @override
  String get errorStatementPdfPasswordRequired =>
      'Protektado ng password ang PDF na ito.';

  @override
  String get errorStatementPdfPasswordWrong =>
      'Mali ang password. Subukang muli.';

  @override
  String get errorStatementPdfNoText =>
      'Walang nababasang teksto ang PDF na ito (baka larawan itong na-scan). I-download na lang ang iyong statement bilang CSV file.';

  @override
  String get errorStatementPdfNoTable =>
      'Walang nakitang talaan na may mga heading na Petsa at oras, Paglalarawan, Debit at Credit sa PDF na ito.';

  @override
  String get defaultCategoryEarnedInterest => 'Kinitang Interes';

  @override
  String get defaultCategoryCommission => 'Komisyon';

  @override
  String get defaultCategorySalary => 'Sahod';

  @override
  String get defaultCategoryFreelanceWork => 'Freelance na Trabaho';

  @override
  String get defaultCategoryOtherIncome => 'Iba Pang Kita';

  @override
  String get defaultCategoryBills => 'Bayarin';

  @override
  String get defaultCategoryClothing => 'Damit';

  @override
  String get defaultCategoryEducation => 'Edukasyon';

  @override
  String get defaultCategoryEntertainment => 'Libangan';

  @override
  String get defaultCategoryFood => 'Pagkain';

  @override
  String get defaultCategoryGroceries => 'Grocery';

  @override
  String get defaultCategoryTransportation => 'Transportasyon';

  @override
  String get defaultCategoryMiscellaneous => 'Iba’t Ibang Gastos';

  @override
  String get errorCategoryProtectedDelete =>
      'Kailangan ng Fundsy ang kategoryang ito para sa kinitang interes o sa mga na-import na statement, kaya hindi ito mabubura.';

  @override
  String get errorCategoryProtectedRename =>
      'Kailangan ng Fundsy ang kategoryang ito, kaya hindi mapapalitan ang pangalan nito. Puwede mo pa ring palitan ang icon at kulay nito.';

  @override
  String get categoryNameLocked =>
      'Dito pumapasok ang interes ng bawat account, kaya hindi mapapalitan ang pangalan nito. Puwede mo pa ring palitan ang icon at kulay nito.';

  @override
  String get errorBiometricNotEnrolled =>
      'Mag-set up muna ng fingerprint o face unlock sa settings ng iyong phone.';

  @override
  String get errorBiometricUnsupported =>
      'Hindi sinusuportahan ng phone na ito ang fingerprint o face unlock.';

  @override
  String get errorBiometricLockedOut =>
      'Masyadong maraming pagsubok. Subukang muli mamaya o gamitin ang PIN ng iyong phone.';

  @override
  String get securityAuthentication => 'Authentication';

  @override
  String get biometricTitle => 'Fingerprint o face unlock';

  @override
  String get biometricDescription =>
      'I-unlock ang Fundsy gamit ang fingerprint o mukha mo tuwing bubuksan ito.';

  @override
  String get biometricEnableReason =>
      'Kumpirmahin na ikaw ito para i-on ang fingerprint o face unlock.';

  @override
  String get biometricDisableReason =>
      'Kumpirmahin na ikaw ito para i-off ang fingerprint o face unlock.';

  @override
  String get appLockReason => 'I-unlock ang Fundsy';

  @override
  String get appLockTitle => 'Naka-lock ang Fundsy';

  @override
  String get appLockBody =>
      'Gamitin ang iyong fingerprint, mukha o PIN ng phone para magpatuloy.';

  @override
  String get appLockUnlock => 'I-unlock';

  @override
  String get greetingFallbackName => 'kaibigan';

  @override
  String get greetingMorning1 => 'Simulan natin ang araw nang pasok sa budget.';

  @override
  String get greetingMorning2 => 'Handa na ang pera mo para sa isang plano.';

  @override
  String get greetingMorning3 =>
      'Isang mabilis na silip para kontrolado ang gastos.';

  @override
  String get greetingMorning4 => 'Ang maliit na ipon ngayon ay lalaki bukas.';

  @override
  String get greetingMorning5 => 'Kape muna, saka ang budget.';

  @override
  String get greetingMorning6 =>
      'Bagong araw para sa matalinong paghawak ng pera.';

  @override
  String get greetingMorning7 =>
      'Itala ang gastos mo habang lumilipas ang araw.';

  @override
  String get greetingMorning8 =>
      'Bigyan ng trabaho ang bawat sentimo mo ngayon.';

  @override
  String get greetingAfternoon1 => 'Kumusta ang budget mo?';

  @override
  String get greetingAfternoon2 => 'Oras na para silipin ang gastos mo.';

  @override
  String get greetingAfternoon3 =>
      'Kalahati na ng araw: pasok pa rin ba sa plano?';

  @override
  String get greetingAfternoon4 => 'Naitala mo na ba ang tanghalian mo?';

  @override
  String get greetingAfternoon5 => 'Mas malapit ka na sa mga layunin mo.';

  @override
  String get greetingAfternoon6 =>
      'Mas mabuti ang planadong bili kaysa padalos-dalos.';

  @override
  String get greetingAfternoon7 => 'Panatilihing balanse ang money bag mo.';

  @override
  String get greetingAfternoon8 =>
      'Malayo ang mararating ng kaunting ipon ngayon.';

  @override
  String get greetingEvening1 => 'Balikan natin ang gastos mo ngayong araw.';

  @override
  String get greetingEvening2 =>
      'Itala ang anumang nakaligtaan mo ngayong araw.';

  @override
  String get greetingEvening3 =>
      'Tingnan kung kumusta ang mga budget mo ngayon.';

  @override
  String get greetingEvening4 => 'Bawat tala ay nagpapatalino sa forecast mo.';

  @override
  String get greetingEvening5 =>
      'Oras na para magpahinga at magplano para bukas.';

  @override
  String get greetingEvening6 =>
      'Magandang pagkakataon ang tahimik na gabi para silipin ang mga layunin mo.';

  @override
  String get greetingNight1 => 'Makakapaghintay hanggang umaga ang cart mo.';

  @override
  String get greetingNight2 => 'Ligtas at maayos ang budget mo.';

  @override
  String get greetingNight3 =>
      'Tapusin ang araw sa pagtatala ng mga gastos mo.';

  @override
  String get greetingNight4 =>
      'Pag-isipan muna nang magdamag ang malalaking bilhin.';

  @override
  String statementSummarySkipped(String passed, String failed, String skipped) {
    return 'Pumasa: $passed · Hindi pumasa: $failed · Nilaktawan: $skipped';
  }

  @override
  String statementRowSkipped(String row) {
    return 'Hilera $row · Na-import na, nilaktawan';
  }

  @override
  String get statementNothingNew =>
      'Nasa account na ito na ang lahat ng transaksyon sa file na ito.';

  @override
  String get errorInvalidCredentials => 'Mali ang email o password.';

  @override
  String get errorEmailNotVerified =>
      'I-verify muna ang iyong email bago mag-log in.';

  @override
  String get errorEmailTaken =>
      'May account na gamit ang email na ito. Mag-log in na lang.';

  @override
  String get errorInvalidEmail => 'Maglagay ng wastong email address.';

  @override
  String get errorInvalidName =>
      'Maglagay ng pangalang may 1 hanggang 50 character.';

  @override
  String get errorWeakPassword =>
      'Dapat 8 hanggang 72 character ang password, may maliit na titik, malaking titik, numero at simbolo.';

  @override
  String get errorIncorrectPassword => 'Mali ang kasalukuyan mong password.';

  @override
  String get errorInvalidCode => 'Mali o expired na ang code. Humingi ng bago.';

  @override
  String get errorTooManyRequests =>
      'Masyadong maraming subok. Subukan ulit mamaya.';

  @override
  String errorTooManyRequestsWait(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds segundo',
    );
    return 'Masyadong maraming subok. Subukan ulit pagkalipas ng $_temp0.';
  }

  @override
  String get errorSessionExpired => 'Na-log out ka. Mag-log in muli.';

  @override
  String get verifyEmailTitle => 'I-verify ang iyong email';

  @override
  String get twoFactorCodeTitle => 'Ilagay ang iyong sign-in code';

  @override
  String verifyCodeSubtitle(String email) {
    return 'Nagpadala kami ng 6 na digit na code sa $email. Mag-e-expire ito sa loob ng 5 minuto.';
  }

  @override
  String get verificationCodeLabel => 'Verification code';

  @override
  String get verificationCodeHint => '6 na digit na code';

  @override
  String get verificationCodeRequired => 'Ilagay ang 6 na digit na code.';

  @override
  String get verifyCodeAction => 'I-verify';

  @override
  String get resendCode => 'Ipadala ulit ang code';

  @override
  String resendCodeIn(int seconds) {
    return 'Ipadala ulit ang code sa loob ng ${seconds}s';
  }

  @override
  String get codeResent => 'Nagpadala kami ng bagong code.';

  @override
  String get twoFactorPasswordPrompt =>
      'Ilagay ang kasalukuyan mong password para baguhin ang two-factor authentication.';

  @override
  String get unknownDevice => 'Hindi kilalang device';

  @override
  String get chatAssistantName => 'Fundsy';

  @override
  String get chatAssistantTagline =>
      'Ang iyong kasama sa personal na pananalapi';

  @override
  String chatWelcomeTitle(String name) {
    return 'Hi $name, ako si Fundsy';
  }

  @override
  String get chatWelcomeBody =>
      'Ang sarili mong kasama sa iyong personal na pananalapi. Magtanong tungkol sa iyong gastos, budget, goal at account, o kahit ano tungkol sa pera.';

  @override
  String get chatSuggestionMonth => 'Kumusta ang pera ko ngayong buwan?';

  @override
  String get chatSuggestionSpending =>
      'Saan napupunta ang karamihan ng pera ko?';

  @override
  String get chatSuggestionGoals =>
      'Paano ko maaabot nang mas mabilis ang mga goal ko?';

  @override
  String get chatSuggestionWhoAreYou => 'Ano ang maitutulong mo sa akin?';

  @override
  String get chatInputHint => 'Mag-message kay Fundsy';

  @override
  String get chatSend => 'Ipadala';

  @override
  String get chatDictate => 'Magdikta ng mensahe';

  @override
  String get chatNewConversation => 'Bagong usapan';

  @override
  String get chatTyping => 'Nagta-type si Fundsy';

  @override
  String get chatOffline =>
      'Offline ka. Kumonekta sa internet para makausap si Fundsy.';

  @override
  String chatReplyFailed(String reason) {
    return 'Hindi nakasagot si Fundsy. $reason';
  }

  @override
  String get chatDisclaimer =>
      'Maaaring magkamali si Fundsy. Suriin ang mahahalagang halaga.';

  @override
  String get chatCopied => 'Nakopya ang mensahe';

  @override
  String get chatVoiceUnavailable =>
      'Hindi magamit ang voice typing. Payagan ang Fundsy na gamitin ang mikropono at subukang muli.';

  @override
  String get chatVoiceStopped => 'Huminto ang voice typing. Subukang muli.';

  @override
  String get chatVoiceAllowMic =>
      'Payagan ang Fundsy na gamitin ang mikropono para magdikta ng mensahe.';

  @override
  String get chatVoiceNeedsConnection =>
      'Kailangan ng internet para sa voice typing.';

  @override
  String get riskAnalysisRun => 'Simulan ang pagsusuri';

  @override
  String get riskAnalysisRunAgain => 'Patakbuhin muli';

  @override
  String get riskAnalysisRunning =>
      'Sinusubok ang libu-libong posibleng hinaharap…';

  @override
  String get riskAnalysisIntroTitle =>
      'Alamin kung ano ang maaaring mangyari sa iyong pananalapi';

  @override
  String get riskAnalysisIntroBody =>
      'Sinusubok ni Fundsy ang libu-libong posibleng hinaharap mula sa iyong mga transaksyon, budget, layunin at utang, saka binibigyan ng iskor ang bawat panganib batay sa posibilidad nito at sa magiging gastos mo.';

  @override
  String get riskAnalysisOffline =>
      'Offline ka. Kumonekta sa internet para makapagpatakbo ng pagsusuri ng panganib.';

  @override
  String get riskAnalysisSettings => 'Mga palagay';

  @override
  String get riskEvaluationTitle => 'Pagtatasa ng Panganib sa Pananalapi';

  @override
  String get riskEvaluationLow =>
      'Mas maliit ang posibilidad na makaranas ka ng panganib sa pananalapi';

  @override
  String get riskEvaluationModerate =>
      'Katamtaman ang panganib sa iyong pananalapi';

  @override
  String get riskEvaluationHigh =>
      'Malamang na makaranas ka ng panganib sa pananalapi';

  @override
  String get riskEvaluationCritical =>
      'Nasa malubhang panganib ang iyong pananalapi';

  @override
  String riskEvaluationScore(String score) {
    return 'Iskor ng panganib: $score sa 100';
  }

  @override
  String get riskNarrativeUnavailable =>
      'Hindi available ngayon ang paliwanag ni Fundsy. Napapanahon pa rin ang mga numero.';

  @override
  String get riskNetWorthTitle => 'Tanaw sa net worth';

  @override
  String riskNetWorthCaption(String month) {
    return 'Ang posibleng net worth mo sa $month, simula sa pinakamalamang.';
  }

  @override
  String get riskNetWorthNow => 'Ngayon';

  @override
  String get riskNetWorthMiddle => 'Gitnang resulta';

  @override
  String riskChartBelow(String amount) {
    return 'Mas mababa sa $amount';
  }

  @override
  String riskChartAbove(String amount) {
    return '$amount o higit pa';
  }

  @override
  String riskChartRange(String min, String max) {
    return '$min hanggang $max';
  }

  @override
  String riskChartChance(String percent) {
    return '$percent na tsansa';
  }

  @override
  String get riskRisksTitle => 'Mga panganib';

  @override
  String get riskRisksEmpty => 'Walang natagpuang malaking panganib';

  @override
  String get riskRisksEmptyBody =>
      'Wala sa mga sinubok na hinaharap ang nagpakita ng panganib na dapat bantayan.';

  @override
  String riskScoreFormula(String likelihood, String impact, String score) {
    return 'Posibilidad $likelihood × Epekto $impact = $score';
  }

  @override
  String riskChanceAndImpact(String percent, String amount) {
    return '$percent na tsansa · mga $amount ang nakataya';
  }

  @override
  String get riskLevelLow => 'Mababa';

  @override
  String get riskLevelModerate => 'Katamtaman';

  @override
  String get riskLevelHigh => 'Mataas';

  @override
  String get riskLevelCritical => 'Kritikal';

  @override
  String get riskKindCashShortfall => 'Kakulangan sa pera';

  @override
  String get riskKindUnpaidObligations => 'Hindi nabayarang bayarin';

  @override
  String get riskKindNetWorthDecline => 'Pagbaba ng net worth';

  @override
  String get riskKindLowEmergencyFund => 'Kulang na emergency fund';

  @override
  String get riskKindIncomeLoss => 'Pagkawala ng kita';

  @override
  String get riskKindDebtOverdue => 'Overdue na utang';

  @override
  String get riskKindDebtOffTrack => 'Naantalang bayad sa utang';

  @override
  String get riskKindGoalMissed => 'Hindi naabot na layunin';

  @override
  String get riskKindGoalOffTrack => 'Naantalang layunin';

  @override
  String get riskKindBudgetOverrun => 'Lampas sa budget';

  @override
  String get riskKindUnknown => 'Panganib';

  @override
  String get riskRecommendationsTitle => 'Mga rekomendasyon';

  @override
  String get riskPriorityHigh => 'Mataas na prayoridad';

  @override
  String get riskPriorityMedium => 'Katamtamang prayoridad';

  @override
  String get riskPriorityLow => 'Mababang prayoridad';

  @override
  String get riskActionOpenBudget => 'Buksan ang budget';

  @override
  String get riskActionOpenGoal => 'Buksan ang layunin';

  @override
  String get riskActionOpenAccount => 'Buksan ang account';

  @override
  String get riskActionOpenPlan => 'Buksan ang plano';

  @override
  String get riskActionOpenSchedules =>
      'Buksan ang mga nakaiskedyul na transaksyon';

  @override
  String riskFooter(String count, String months, String date) {
    return 'Batay sa $count na sinubok na hinaharap sa loob ng $months buwan · $date';
  }

  @override
  String get riskUsedEstimates =>
      'Batay sa iyong mga tantya, hindi sa kasaysayan ng iyong mga transaksyon.';

  @override
  String get riskSettingsHorizon => 'Saklaw ng panahon';

  @override
  String riskHorizonOption(String months) {
    return '$months buwan';
  }

  @override
  String get riskSettingsIncomeStability => 'Kita';

  @override
  String get riskSettingsIncomeLoss => 'Tsansang mawalan ng kita';

  @override
  String get riskSettingsEmergencies => 'Mga hindi inaasahang gastos';

  @override
  String get riskSettingsDebtStrategy =>
      'Saan mapupunta ang dagdag na bayad sa utang';

  @override
  String get riskSettingsExtraPayment => 'Dagdag na bayad sa utang bawat buwan';

  @override
  String get incomeStabilityStable => 'Matatag (sahod)';

  @override
  String get incomeStabilityVariable => 'Nag-iiba bawat buwan';

  @override
  String get incomeStabilityFreelance => 'Freelance o negosyo';

  @override
  String get incomeLossRiskNone => 'Wala';

  @override
  String get incomeLossRiskLow => 'Mababa';

  @override
  String get incomeLossRiskMedium => 'Katamtaman';

  @override
  String get incomeLossRiskHigh => 'Mataas';

  @override
  String get emergencyFrequencyNone => 'Wala';

  @override
  String get emergencyFrequencyRare => 'Bihira (mga bawat dalawang taon)';

  @override
  String get emergencyFrequencyOccasional =>
      'Paminsan-minsan (mga isang beses sa isang taon)';

  @override
  String get emergencyFrequencyFrequent =>
      'Madalas (mga dalawang beses sa isang taon)';

  @override
  String get debtStrategyAvalanche => 'Pinakamataas na interes muna';

  @override
  String get debtStrategySnowball => 'Pinakamaliit na balanse muna';

  @override
  String get riskEstimatesTitle =>
      'Ikuwento kay Fundsy ang karaniwang buwan mo';

  @override
  String get riskEstimatesBody =>
      'Kailangan ni Fundsy ng tatlong buong buwan ng transaksyon para matutunan ang iyong mga gawi. Habang wala pa, ilagay ang karaniwan mong buwanang kita at gastos.';

  @override
  String get riskEstimatesIncome => 'Buwanang kita';

  @override
  String get riskEstimatesExpenses => 'Buwanang gastos';

  @override
  String get errorRiskHistoryTooShort =>
      'Kailangan ng pagsusuri ng panganib ang hindi bababa sa tatlong buong buwan ng transaksyon, o ang iyong mga tantya.';

  @override
  String get errorNoInternet => 'Hindi ka nakakonekta sa internet.';

  @override
  String get errorServerUnavailable =>
      'Hindi makakonekta ang Fundsy ngayon. Pakisubukang muli mamaya.';

  @override
  String errorChatQuotaExceeded(String time) {
    return 'Naabot mo na ang chat limit ngayong araw. Makakausap mo ulit si Fundsy sa $time.';
  }

  @override
  String get chatLimitReachedTitle =>
      'Naabot na ang limit ng chat ngayong araw';

  @override
  String chatLimitReachedBody(String time) {
    return 'Makakausap mo ulit si Fundsy sa $time.';
  }

  @override
  String chatAllowanceLow(String percent) {
    return '$percent% na lang ang natitira sa chat limit mo ngayong araw';
  }

  @override
  String greetingTitleMorning(String name) {
    return 'Magandang umaga, $name';
  }

  @override
  String greetingTitleAfternoon(String name) {
    return 'Magandang hapon, $name';
  }

  @override
  String greetingTitleEvening(String name) {
    return 'Magandang gabi, $name';
  }

  @override
  String greetingTitleNight(String name) {
    return 'Kumusta, $name';
  }

  @override
  String get sessionExpiredTitle => 'Mag-log in muli';

  @override
  String get sessionExpiredBody =>
      'Para sa iyong seguridad, na-log out ka. Mag-log in para patuloy na ma-backup ang iyong data. Puwede mo ring gamitin ang Fundsy nang hindi nagla-log in: mananatili sa phone na ito ang iyong data.';

  @override
  String get sessionExpiredNotNow => 'Mamaya na';

  @override
  String get reauthTitle => 'Mag-log in ulit';

  @override
  String get reauthSubtitle =>
      'Mag-log in muli para patuloy na ma-backup ang iyong data.';

  @override
  String get switchAccountTitle => 'Mag-log in sa ibang account?';

  @override
  String switchAccountBody(String email) {
    return 'Aalisin sa phone na ito ang data ng $email. Mawawala ang mga pagbabagong hindi pa naba-backup.';
  }

  @override
  String get switchAccountConfirm => 'Burahin at mag-log in';

  @override
  String get chatSessionExpired =>
      'Mag-log in muli para patuloy na makausap si Fundsy.';

  @override
  String get riskSessionExpired =>
      'Mag-log in muli para makapagpatakbo ng risk analysis.';

  @override
  String get forgotPassword => 'Nakalimutan ang password?';

  @override
  String get forgotPasswordTitle => 'I-reset ang iyong password';

  @override
  String get forgotPasswordSubtitle =>
      'Ilagay ang email ng iyong account at padadalhan ka namin ng 6 na digit na code.';

  @override
  String get sendCode => 'Ipadala ang code';

  @override
  String get resetCodeTitle => 'Ilagay ang code';

  @override
  String resetCodeSubtitle(String email) {
    return 'Kung may Fundsy account ang $email, nagpadala kami roon ng 6 na digit na code. Mag-e-expire ito sa loob ng 5 minuto.';
  }

  @override
  String get newPasswordTitle => 'Gumawa ng bagong password';

  @override
  String get newPasswordSubtitle => 'Dapat iba ito sa luma mong password.';

  @override
  String get resetPasswordAction => 'I-reset ang password';

  @override
  String get passwordResetDone =>
      'Na-update ang password. Mag-log in gamit ang bago mong password.';

  @override
  String get errorSamePassword =>
      'Hindi puwedeng pareho ang bagong password sa luma mong password.';

  @override
  String get errorResetExpired =>
      'Nag-expire na ang pag-reset na ito. Humingi ng bagong code at subukan ulit.';

  @override
  String get iconPickerCustomIcons => 'Mga icon';

  @override
  String get iconPickerBanksAndWallets => 'Mga bangko at e-wallet';

  @override
  String brandInterestDescription(String bank, String rate, String cycle) {
    return 'Gagamitin namin ang karaniwang interes ng $bank sa savings: $rate% kada taon, ibinibigay $cycle.';
  }

  @override
  String brandInterestWithMinimum(
    String bank,
    String rate,
    String cycle,
    String amount,
  ) {
    return 'Gagamitin namin ang karaniwang interes ng $bank sa savings: $rate% kada taon, ibinibigay $cycle, kapag $amount o higit pa ang balanse.';
  }

  @override
  String brandNoInterest(String bank) {
    return 'Walang interes ang mga wallet ng $bank, kaya walang itatala.';
  }

  @override
  String get brandInterestUseOwn =>
      'Gamitin ang sarili kong detalye ng interes';

  @override
  String brandInterestUsePreset(String bank) {
    return 'Gamitin ang karaniwang interes ng $bank';
  }

  @override
  String get defaultCategoryBonus => 'Bonus at 13th Month';

  @override
  String get defaultCategoryBusinessIncome => 'Kita sa Negosyo';

  @override
  String get defaultCategoryInvestmentReturns => 'Kita sa Pamumuhunan';

  @override
  String get defaultCategoryRentalIncome => 'Kita sa Paupahan';

  @override
  String get defaultCategoryAllowance => 'Allowance';

  @override
  String get defaultCategoryRemittancesReceived => 'Natanggap na Padala';

  @override
  String get defaultCategoryPension => 'Pensiyon';

  @override
  String get defaultCategoryGiftsReceived => 'Natanggap na Regalo';

  @override
  String get defaultCategoryRefunds => 'Refund at Reimbursement';

  @override
  String get defaultCategoryFuel => 'Gasolina';

  @override
  String get defaultCategoryRentHousing => 'Upa at Pabahay';

  @override
  String get defaultCategoryElectricity => 'Kuryente';

  @override
  String get defaultCategoryWater => 'Tubig';

  @override
  String get defaultCategoryInternetPhone => 'Internet at Telepono';

  @override
  String get defaultCategoryMobileLoad => 'Load';

  @override
  String get defaultCategoryHealth => 'Kalusugan at Gamot';

  @override
  String get defaultCategoryInsurance => 'Insurance';

  @override
  String get defaultCategoryKids => 'Mga Anak at Pag-aalaga';

  @override
  String get defaultCategoryFamilySupport => 'Suporta sa Pamilya';

  @override
  String get defaultCategoryPersonalCare => 'Pansariling Pangangalaga';

  @override
  String get defaultCategorySubscriptions => 'Mga Subscription';

  @override
  String get defaultCategoryShopping => 'Pamimili';

  @override
  String get defaultCategoryTravel => 'Paglalakbay';

  @override
  String get defaultCategoryGiftsDonations => 'Regalo at Donasyon';

  @override
  String get defaultCategoryPets => 'Mga Alaga';

  @override
  String get defaultCategoryHomeMaintenance => 'Pagpapaayos ng Bahay';

  @override
  String get defaultCategoryGovernmentContributions =>
      'Kontribusyon sa Gobyerno';

  @override
  String get defaultCategoryTaxesFees => 'Buwis at Bayarin';

  @override
  String get defaultCategoryCreditCardPayments => 'Bayad sa Credit Card';

  @override
  String get defaultCategoryLoanPayments => 'Bayad sa Utang';

  @override
  String get defaultCategorySavings => 'Ipon at Pamumuhunan';

  @override
  String cannotDeleteHasTransactions(String name, String transactions) {
    return 'May $transactions ang “$name”, kaya hindi ito mabubura.';
  }

  @override
  String get cannotDeleteHideInstead =>
      'Puwede mo itong itago: mananatili ang mga transaksyon nito, at hindi na ito lalabas sa mga listahan mo. Maibabalik mo ito anumang oras sa pahina ng Mga Kategorya.';

  @override
  String get addBudget => 'Magdagdag ng badyet';

  @override
  String get newBudget => 'Bagong badyet';

  @override
  String budgetStartsIn(String month) {
    return 'Magsisimula ang badyet na ito sa $month at madadala sa mga susunod na buwan.';
  }

  @override
  String get budgetCategoryLabel => 'Kategorya ng gastos';

  @override
  String get budgetChooseCategory => 'Pumili ng kategorya';

  @override
  String get budgetCategoryRequired => 'Pumili ng kategorya ng gastos.';

  @override
  String get budgetNoCategoriesLeft =>
      'May badyet na ang bawat kategorya ng gastos.';

  @override
  String get allocateFunds => 'Maglaan ng pondo';

  @override
  String get leftInMoneyBag => 'Matitira sa Money bag';

  @override
  String get errorBudgetExists => 'May badyet na ang kategoryang ito.';

  @override
  String get deleteBudget => 'Burahin ang badyet';

  @override
  String get deleteBudgetTitle => 'Burahin ang badyet?';

  @override
  String deleteBudgetBody(String name, String month) {
    return 'Buburahin nito ang badyet na “$name” simula $month. Babalik sa Money bag ang pera nito.';
  }

  @override
  String get budgetDeletedPlainSnack => 'Nabura ang badyet.';

  @override
  String budgetDeletedSnack(String amount) {
    return 'Nabura ang badyet. Bumalik sa Money bag ang $amount.';
  }

  @override
  String errorBudgetHasTransactions(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'May $count transaksyon ito sa $month. Ilipat o burahin muna ang mga ito.',
    );
    return '$_temp0';
  }

  @override
  String get cannotDeleteBudget => 'Hindi mabura ang badyet';
}
