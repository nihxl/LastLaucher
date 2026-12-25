import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Finnish (`fi`).
class AppLocalizationsFi extends AppLocalizations {
  AppLocalizationsFi([String locale = 'fi']) : super(locale);

  @override
  String get appTitle => 'Last Launcher';

  @override
  String get appTagline => 'Viimeinen laukaisija, jonka koskaan tarvitset';

  @override
  String get settings => 'Asetukset';

  @override
  String get sectionAppearance => 'Ulkoasu';

  @override
  String get sectionHome => 'Aloitusnäyttö';

  @override
  String get sectionAppDrawer => 'Sovellusvalikko';

  @override
  String get sectionTasks => 'Tehtävät';

  @override
  String get sectionModules => 'Moduulit';

  @override
  String get sectionSupport => 'Tuki';

  @override
  String get sectionAbout => 'Tietoja';

  @override
  String get sectionSearch => 'Haku';

  @override
  String get sectionWork => 'Työprofiili';

  @override
  String get sectionAI => 'AI assistant';

  @override
  String get themeTitle => 'Teema';

  @override
  String get themeSystem => 'Järjestelmä';

  @override
  String get themeLight => 'Vaalea';

  @override
  String get themeDark => 'Tumma';

  @override
  String get themeExtra => 'Extra';

  @override
  String get hideStatusBar => 'Koko näyttö';

  @override
  String get hideStatusBarSubtitle => 'Piilota tilarivi ja navigointi';

  @override
  String get showHints => 'Näytä vinkit';

  @override
  String get showHintsSubtitle => 'Näytä käyttövinkit koko sovelluksessa';

  @override
  String get hidePinnedApps => 'Piilota kiinnitetyt sovellukset';

  @override
  String get hidePinnedAppsSubtitle => 'Piilota kiinnitetyt sovellukset sovellusvalikosta';

  @override
  String get includeHiddenInSearch => 'Sisällytä piilotetut hakuun';

  @override
  String get includeHiddenInSearchSubtitle => 'Anna haun löytää myös piilotetut sovellukset';

  @override
  String get matchOriginalName => 'Vastaa alkuperäistä nimeä';

  @override
  String get matchOriginalNameSubtitle => 'Löydä uudelleennimetyt sovellukset alkuperäisellä nimellä';

  @override
  String get hiddenApps => 'Piilotetut sovellukset';

  @override
  String get hiddenAppsNone => 'Ei mitään';

  @override
  String hiddenAppsCount(int count) {
    return '$count piilotettu';
  }

  @override
  String get noHiddenApps => 'Ei piilotettuja sovelluksia';

  @override
  String get leftOfHome => 'Vasen moduuli';

  @override
  String get rightOfHome => 'Oikea moduuli';

  @override
  String get panelNone => 'Ei mitään';

  @override
  String get lockLayout => 'Lukitse asettelu';

  @override
  String get lockLayoutSubtitle => 'Poista kiinnittäminen ja pitkä painallus käytöstä aloitusnäytöllä';

  @override
  String get doubleTapToSleep => 'Kaksoisnapautus sammuttaaksesi näytön';

  @override
  String get doubleTapToSleepSubtitle => 'Vaatii esteettömyyspalvelun käyttöönottoa järjestelmäasetuksissa';

  @override
  String get doubleTapToSleepDialogTitle => 'Turn on accessibility service';

  @override
  String get doubleTapToSleepDialog => 'This uses the AccessibilityService API to lock the screen when you double-tap. It does nothing else. You will be redirected to system settings to turn it on.';

  @override
  String get doubleTapToSleepPrivacy => 'We do not collect, store, or share any personal or sensitive user data through the AccessibilityService API.';

  @override
  String get setAsDefault => 'Aseta oletusaloitussovellukseksi';

  @override
  String get setAsDefaultSubtitle => 'Avaa järjestelmän valitsin';

  @override
  String get searchOnlyMode => 'Vain haku';

  @override
  String get searchOnlyModeSubtitle => 'Piilota sovellusten nimet, käynnistä hakemalla';

  @override
  String get autoShowKeyboard => 'Näytä näppäimistö';

  @override
  String get autoShowKeyboardAppsSubtitle => 'Avaa näppäimistö, kun laatikko avautuu';

  @override
  String get autoShowKeyboardTasksSubtitle => 'Avaa näppäimistö, kun tehtävät avautuvat';

  @override
  String get autoLaunchOnMatch => 'Käynnistä automaattisesti';

  @override
  String get autoLaunchOnMatchSubtitle => 'Käynnistä, kun yksi sovellus täsmää';

  @override
  String get quickLaunchHints => 'Pikakäynnistysvinkit';

  @override
  String get quickLaunchHintsSubtitle => 'Korosta lyhyimmät ainutlaatuiset merkit käynnistystä varten';

  @override
  String get extraChar => 'Extra character';

  @override
  String get extraCharSubtitle => 'Require an extra character before auto-launch';

  @override
  String get panelTasks => 'tehtävät';

  @override
  String get panelAI => 'AI assistant';

  @override
  String get removeOnComplete => 'Poista valmistuttua';

  @override
  String get removeOnCompleteSubtitle => 'Poista tehtävät, kun ne merkitään valmiiksi';

  @override
  String get clearCompletedDaily => 'Tyhjennä valmiit päivittäin';

  @override
  String get clearCompletedDailySubtitle => 'Poista valmiit tehtävät päivän päätteeksi';

  @override
  String get donate => 'Lahjoita';

  @override
  String get donateSubtitle => 'Tue Last Launcherin kehitystä';

  @override
  String get rateApp => 'Arvostele Last Launcher';

  @override
  String get rateAppSubtitle => 'Jätä arvio Play Kauppaan';

  @override
  String get sendFeedback => 'Lähetä palautetta';

  @override
  String get sendFeedbackSubtitle => 'Lähetä sähköpostia kehittäjälle';

  @override
  String get help => 'Ohje';

  @override
  String get helpSubtitle => 'Avaa projektisivu';

  @override
  String get version => 'Versio';

  @override
  String get license => 'Lisenssi';

  @override
  String get openSourceLicenses => 'Avoimen lähdekoodin lisenssit';

  @override
  String get aboutSubtitle => 'Versio ja lisenssit';

  @override
  String get hintSwipeUp => 'Pyyhkäise ylös sovelluksiin';

  @override
  String hintSwipeRightFor(String module) {
    return 'Pyyhkäise oikealle: $module';
  }

  @override
  String hintSwipeLeftFor(String module) {
    return 'Pyyhkäise vasemmalle: $module';
  }

  @override
  String get hintLongPress => 'Paina pitkään asetuksiin';

  @override
  String get noResults => 'Ei tuloksia';

  @override
  String get emptyTaskList => 'Kirjoita lisätäksesi tehtävän';

  @override
  String get returnToAddTask => 'Paina Enter lisätäksesi tehtävän';

  @override
  String get actionRename => 'Nimeä uudelleen';

  @override
  String get actionUnpin => 'Irrota';

  @override
  String get actionPin => 'Kiinnitä';

  @override
  String get actionPinFull => 'Täynnä';

  @override
  String get actionHide => 'Piilota';

  @override
  String get actionUnhide => 'Näytä';

  @override
  String get actionRemove => 'Poista';

  @override
  String get actionClose => 'Sulje';

  @override
  String get actionAppInfo => 'Sovelluksen tiedot';

  @override
  String get actionEnable => 'Käytä';

  @override
  String get renameDialogTitle => 'Nimeä uudelleen';

  @override
  String get renameDialogCancel => 'Peruuta';

  @override
  String get renameDialogSave => 'Tallenna';

  @override
  String get showWorkAppDot => 'Näytä työprofiilin piste';

  @override
  String get showWorkAppDotSubtitle => 'Näytä pieni piste työprofiilin sovellusten edessä';

  @override
  String get showWorkAppDotOnHome => 'Näytä piste aloitusnäytöllä';

  @override
  String get showWorkAppDotOnHomeSubtitle => 'Näytä työprofiilin piste kiinnitetyissä aloitusnäytön sovelluksissa';

  @override
  String get hidePersonalWhenWorkActive => 'Älä näytä henkilökohtaisia sovelluksia';

  @override
  String get hidePersonalWhenWorkActiveSubtitle => 'Henkilökohtaiset sovellukset tulevat takaisin, kun työprofiili on tauolla';

  @override
  String get homeScreenFull => 'Aloitusnäyttö on täynnä';

  @override
  String get sectionObsidianSync => 'Obsidian-synkronointi';

  @override
  String get obsidianSyncEnabled => 'Synkronoi Obsidian-tresorin kanssa';

  @override
  String get obsidianSyncEnabledSubtitle => 'Lue/kirjoita tasks.md paikalliseen Obsidian-ttresoriisi';

  @override
  String get obsidianVaultFolder => 'Tresorin kansio';

  @override
  String get obsidianVaultFolderNotSelected => 'Ei valittu';

  @override
  String get syncToVault => 'Lähetä tresoriin';

  @override
  String get syncFromVault => 'Nouda tresorista';

  @override
  String get syncSuccess => 'Synkronoitu';

  @override
  String syncError(String error) {
    return 'Synkronointivirhe: $error';
  }

  @override
  String get noFolderSelected => 'Tresorikansiota ei ole valittu';

  @override
  String get obsidianVaultFolderPermission => 'All files access';

  @override
  String get obsidianVaultFolderPermissionSubtitle => 'Grant access to read/write files outside the app';

  @override
  String get obsidianVaultFolderHint => '/storage/emulated/0/Documents/Obsidian';

  @override
  String get obsidianVaultFolderSave => 'Save';

  @override
  String get sectionBackup => 'Varmuuskopio';

  @override
  String get backupSettings => 'Varmuuskopioi asetukset';

  @override
  String get backupSettingsSubtitle => 'Tallenna kiinnitetyt sovellukset, tehtävät ja asetukset varmuuskopioon';

  @override
  String get backupSuccess => 'Varmuuskopio tallennettu';

  @override
  String get backupFailed => 'Varmuuskopiointi epäonnistui';

  @override
  String get restoreSettings => 'Palauta asetukset';

  @override
  String get restoreSettingsSubtitle => 'Palauta kiinnitetyt sovellukset, tehtävät ja asetukset varmuuskopiosta';

  @override
  String get restoreSettingsConfirm => 'Tämä korvaa nykyiset asetukset, kiinnitetyt sovellukset ja tehtävät. Jatketaanko?';

  @override
  String get restoreSuccess => 'Asetukset palautettu';

  @override
  String get noBackupFound => 'Varmuuskopiota ei löytynyt varmuuskopiosta';

  @override
  String get aiAssistant => 'Assistant';

  @override
  String get aiNoKey => 'No AI API key configured';

  @override
  String get aiNoKeySubtitle => 'Enter your NVIDIA API key in settings to start chatting.';

  @override
  String get aiThinking => 'Thinking...';

  @override
  String get actionSend => 'Send';

  @override
  String get actionClear => 'Clear';

  @override
  String get aiApiKey => 'NVIDIA API key';

  @override
  String get aiApiKeySubtitle => 'Your build.nvidia.com API key (nvapi-...)';

  @override
  String get aiModel => 'Nemotron model';

  @override
  String get aiModelSubtitle => 'Model used for chat completions';

  @override
  String get aiYou => 'You';

  @override
  String get aiConversations => 'Conversations';

  @override
  String get aiNewConversation => 'New conversation';

  @override
  String get aiNoConversations => 'No conversations yet';
}
