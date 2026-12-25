import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get appTitle => 'Last Launcher';

  @override
  String get appTagline => 'De laatste launcher die je ooit nodig hebt';

  @override
  String get settings => 'Instellingen';

  @override
  String get sectionAppearance => 'Uiterlijk';

  @override
  String get sectionHome => 'Startscherm';

  @override
  String get sectionAppDrawer => 'App-lade';

  @override
  String get sectionTasks => 'Taken';

  @override
  String get sectionModules => 'Modules';

  @override
  String get sectionSupport => 'Ondersteuning';

  @override
  String get sectionAbout => 'Over';

  @override
  String get sectionSearch => 'Zoeken';

  @override
  String get sectionWork => 'Werkprofiel';

  @override
  String get sectionAI => 'AI assistant';

  @override
  String get themeTitle => 'Thema';

  @override
  String get themeSystem => 'Systeem';

  @override
  String get themeLight => 'Licht';

  @override
  String get themeDark => 'Donker';

  @override
  String get themeExtra => 'Extra';

  @override
  String get hideStatusBar => 'Volledig scherm';

  @override
  String get hideStatusBarSubtitle => 'Statusbalk en navigatie verbergen';

  @override
  String get showHints => 'Tips tonen';

  @override
  String get showHintsSubtitle => 'Toon gebruikstips in de hele app';

  @override
  String get hidePinnedApps => 'Vastgemaakte apps verbergen';

  @override
  String get hidePinnedAppsSubtitle => 'Verberg vastgemaakte apps in de app-lade';

  @override
  String get includeHiddenInSearch => 'Verborgen in zoekresultaten';

  @override
  String get includeHiddenInSearchSubtitle => 'Laat zoeken ook verborgen apps vinden';

  @override
  String get matchOriginalName => 'Originele naam matchen';

  @override
  String get matchOriginalNameSubtitle => 'Hernoemde apps vinden op hun originele naam';

  @override
  String get hiddenApps => 'Verborgen apps';

  @override
  String get hiddenAppsNone => 'Geen';

  @override
  String hiddenAppsCount(int count) {
    return '$count verborgen';
  }

  @override
  String get noHiddenApps => 'Geen verborgen apps';

  @override
  String get leftOfHome => 'Linkermodule';

  @override
  String get rightOfHome => 'Rechtermodule';

  @override
  String get panelNone => 'Geen';

  @override
  String get lockLayout => 'Lay-out vergrendelen';

  @override
  String get lockLayoutSubtitle => 'Vastmaken en lang indrukken op startscherm uitschakelen';

  @override
  String get doubleTapToSleep => 'Dubbeltikken om te slapen';

  @override
  String get doubleTapToSleepSubtitle => 'Vereist toegankelijkheidsservice ingeschakeld in systeeminstellingen';

  @override
  String get doubleTapToSleepDialogTitle => 'Turn on accessibility service';

  @override
  String get doubleTapToSleepDialog => 'This uses the AccessibilityService API to lock the screen when you double-tap. It does nothing else. You will be redirected to system settings to turn it on.';

  @override
  String get doubleTapToSleepPrivacy => 'We do not collect, store, or share any personal or sensitive user data through the AccessibilityService API.';

  @override
  String get setAsDefault => 'Instellen als standaard startscherm-app';

  @override
  String get setAsDefaultSubtitle => 'Open de systeemkiezer';

  @override
  String get searchOnlyMode => 'Alleen zoeken';

  @override
  String get searchOnlyModeSubtitle => 'Appnamen verbergen, zoeken om te starten';

  @override
  String get autoShowKeyboard => 'Toetsenbord tonen';

  @override
  String get autoShowKeyboardAppsSubtitle => 'Toetsenbord openen wanneer lade opent';

  @override
  String get autoShowKeyboardTasksSubtitle => 'Toetsenbord openen wanneer taken opent';

  @override
  String get autoLaunchOnMatch => 'Automatisch starten bij overeenkomst';

  @override
  String get autoLaunchOnMatchSubtitle => 'Starten wanneer één app overeenkomt';

  @override
  String get quickLaunchHints => 'Snelle start aanwijzingen';

  @override
  String get quickLaunchHintsSubtitle => 'Markeer kortste unieke tekens om te starten';

  @override
  String get extraChar => 'Extra teken';

  @override
  String get extraCharSubtitle => 'Een extra teken nodig voor automatisch starten';

  @override
  String get panelTasks => 'taken';

  @override
  String get panelAI => 'AI assistant';

  @override
  String get removeOnComplete => 'Verwijderen bij voltooiing';

  @override
  String get removeOnCompleteSubtitle => 'Taken verwijderen wanneer ze zijn afgerond';

  @override
  String get clearCompletedDaily => 'Voltooide dagelijks wissen';

  @override
  String get clearCompletedDailySubtitle => 'Voltooide taken aan het einde van de dag verwijderen';

  @override
  String get donate => 'Doneren';

  @override
  String get donateSubtitle => 'Ondersteun de ontwikkeling van Last Launcher';

  @override
  String get rateApp => 'Last Launcher beoordelen';

  @override
  String get rateAppSubtitle => 'Laat een recensie achter in de Play Store';

  @override
  String get sendFeedback => 'Feedback sturen';

  @override
  String get sendFeedbackSubtitle => 'Stuur de ontwikkelaar een e-mail';

  @override
  String get help => 'Help';

  @override
  String get helpSubtitle => 'Bekijk de projectpagina';

  @override
  String get version => 'Versie';

  @override
  String get license => 'Licentie';

  @override
  String get openSourceLicenses => 'Opensourcelicenties';

  @override
  String get aboutSubtitle => 'Versie en licenties';

  @override
  String get hintSwipeUp => 'Veeg omhoog voor apps';

  @override
  String hintSwipeRightFor(String module) {
    return 'Veeg rechts voor $module';
  }

  @override
  String hintSwipeLeftFor(String module) {
    return 'Veeg links voor $module';
  }

  @override
  String get hintLongPress => 'Lang drukken voor instellingen';

  @override
  String get noResults => 'Geen resultaten';

  @override
  String get emptyTaskList => 'Typ om een taak toe te voegen';

  @override
  String get returnToAddTask => 'Druk op enter om een taak toe te voegen';

  @override
  String get actionRename => 'Hernoemen';

  @override
  String get actionUnpin => 'Losmaken';

  @override
  String get actionPin => 'Vastmaken';

  @override
  String get actionPinFull => 'Vol';

  @override
  String get actionHide => 'Verbergen';

  @override
  String get actionUnhide => 'Zichtbaar maken';

  @override
  String get actionRemove => 'Verwijderen';

  @override
  String get actionClose => 'Sluiten';

  @override
  String get actionAppInfo => 'App-info';

  @override
  String get actionEnable => 'Inschakelen';

  @override
  String get renameDialogTitle => 'Hernoemen';

  @override
  String get renameDialogCancel => 'Annuleren';

  @override
  String get renameDialogSave => 'Opslaan';

  @override
  String get showWorkAppDot => 'Werkprofiel stip tonen';

  @override
  String get showWorkAppDotSubtitle => 'Toon een kleine stip voor werkprofielapps';

  @override
  String get showWorkAppDotOnHome => 'Werkstip op startscherm tonen';

  @override
  String get showWorkAppDotOnHomeSubtitle => 'Toon werkprofielstip bij vastgezette apps op het startscherm';

  @override
  String get hidePersonalWhenWorkActive => 'Toon geen niet-werk apps';

  @override
  String get hidePersonalWhenWorkActiveSubtitle => 'Niet-werk apps verschijnen weer wanneer het werkprofiel wordt gepauzeerd';

  @override
  String get homeScreenFull => 'Startscherm is vol';

  @override
  String get sectionObsidianSync => 'Obsidian-synchronisatie';

  @override
  String get obsidianSyncEnabled => 'Synchroniseer met Obsidian-kluis';

  @override
  String get obsidianSyncEnabledSubtitle => 'Lees/schrijf tasks.md in je lokale Obsidian-kluis';

  @override
  String get obsidianVaultFolder => 'Kluismap';

  @override
  String get obsidianVaultFolderNotSelected => 'Niet geselecteerd';

  @override
  String get syncToVault => 'Naar kluis pushen';

  @override
  String get syncFromVault => 'Uit kluis halen';

  @override
  String get syncSuccess => 'Gesynchroniseerd';

  @override
  String syncError(String error) {
    return 'Sync-fout: $error';
  }

  @override
  String get noFolderSelected => 'Geen kluismap geselecteerd';

  @override
  String get obsidianVaultFolderPermission => 'All files access';

  @override
  String get obsidianVaultFolderPermissionSubtitle => 'Grant access to read/write files outside the app';

  @override
  String get obsidianVaultFolderHint => '/storage/emulated/0/Documents/Obsidian';

  @override
  String get obsidianVaultFolderSave => 'Save';

  @override
  String get sectionBackup => 'Backup';

  @override
  String get backupSettings => 'Instellingen backuppen';

  @override
  String get backupSettingsSubtitle => 'Vaste apps, taken en instellingen in kluis opslaan';

  @override
  String get backupSuccess => 'Backup opgeslagen';

  @override
  String get backupFailed => 'Backup mislukt';

  @override
  String get restoreSettings => 'Instellingen herstellen';

  @override
  String get restoreSettingsSubtitle => 'Vaste apps, taken en instellingen uit kluis herstellen';

  @override
  String get restoreSettingsConfirm => 'Hiermee worden je huidige instellingen, vaste apps en taken vervangen. Doorgaan?';

  @override
  String get restoreSuccess => 'Instellingen hersteld';

  @override
  String get noBackupFound => 'Geen backup in kluis gevonden';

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
