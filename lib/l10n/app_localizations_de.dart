import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Last Launcher';

  @override
  String get appTagline => 'Der letzte Launcher, den du je brauchst';

  @override
  String get settings => 'Einstellungen';

  @override
  String get sectionAppearance => 'Darstellung';

  @override
  String get sectionHome => 'Startbildschirm';

  @override
  String get sectionAppDrawer => 'App-Schublade';

  @override
  String get sectionTasks => 'Aufgaben';

  @override
  String get sectionModules => 'Module';

  @override
  String get sectionSupport => 'Unterstützung';

  @override
  String get sectionAbout => 'Über';

  @override
  String get sectionSearch => 'Suche';

  @override
  String get sectionWork => 'Arbeitsprofil';

  @override
  String get sectionAI => 'AI assistant';

  @override
  String get themeTitle => 'Design';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get themeExtra => 'Extra';

  @override
  String get hideStatusBar => 'Vollbild';

  @override
  String get hideStatusBarSubtitle => 'Statusleiste und Navigation ausblenden';

  @override
  String get showHints => 'Tipps anzeigen';

  @override
  String get showHintsSubtitle => 'Nutzungstipps in der gesamten App anzeigen';

  @override
  String get hidePinnedApps => 'Angeheftete Apps ausblenden';

  @override
  String get hidePinnedAppsSubtitle => 'Angeheftete Apps aus der App-Schublade ausblenden';

  @override
  String get includeHiddenInSearch => 'Versteckte in Suche einbeziehen';

  @override
  String get includeHiddenInSearchSubtitle => 'Suche findet auch versteckte Apps';

  @override
  String get matchOriginalName => 'Originalnamen abgleichen';

  @override
  String get matchOriginalNameSubtitle => 'Umbenannte Apps am Originalnamen finden';

  @override
  String get hiddenApps => 'Versteckte Apps';

  @override
  String get hiddenAppsNone => 'Keine';

  @override
  String hiddenAppsCount(int count) {
    return '$count versteckt';
  }

  @override
  String get noHiddenApps => 'Keine versteckten Apps';

  @override
  String get leftOfHome => 'Linkes Modul';

  @override
  String get rightOfHome => 'Rechtes Modul';

  @override
  String get panelNone => 'Keiner';

  @override
  String get lockLayout => 'Layout sperren';

  @override
  String get lockLayoutSubtitle => 'Anheften und langes Drücken auf dem Startbildschirm deaktivieren';

  @override
  String get doubleTapToSleep => 'Doppeltippen zum Sperren';

  @override
  String get doubleTapToSleepSubtitle => 'Erfordert aktivierten Bedienungshilfe-Dienst in den Systemeinstellungen';

  @override
  String get doubleTapToSleepDialogTitle => 'Turn on accessibility service';

  @override
  String get doubleTapToSleepDialog => 'This uses the AccessibilityService API to lock the screen when you double-tap. It does nothing else. You will be redirected to system settings to turn it on.';

  @override
  String get doubleTapToSleepPrivacy => 'We do not collect, store, or share any personal or sensitive user data through the AccessibilityService API.';

  @override
  String get setAsDefault => 'Als Standard-Home-App festlegen';

  @override
  String get setAsDefaultSubtitle => 'System-Auswahl öffnen';

  @override
  String get searchOnlyMode => 'Nur Suche';

  @override
  String get searchOnlyModeSubtitle => 'App-Namen ausblenden, zum Starten suchen';

  @override
  String get autoShowKeyboard => 'Tastatur anzeigen';

  @override
  String get autoShowKeyboardAppsSubtitle => 'Tastatur öffnen, wenn die Schublade geöffnet wird';

  @override
  String get autoShowKeyboardTasksSubtitle => 'Tastatur öffnen, wenn Aufgaben geöffnet werden';

  @override
  String get autoLaunchOnMatch => 'Automatisch starten bei Treffer';

  @override
  String get autoLaunchOnMatchSubtitle => 'Starten, wenn eine App übereinstimmt';

  @override
  String get quickLaunchHints => 'Schnellstarthinweise';

  @override
  String get quickLaunchHintsSubtitle => 'Kürzeste eindeutige Zeichen zum Starten hervorheben';

  @override
  String get extraChar => 'Extra character';

  @override
  String get extraCharSubtitle => 'Require an extra character before auto-launch';

  @override
  String get panelTasks => 'Aufgaben';

  @override
  String get panelAI => 'AI assistant';

  @override
  String get removeOnComplete => 'Bei Erledigung entfernen';

  @override
  String get removeOnCompleteSubtitle => 'Aufgaben entfernen, wenn sie als erledigt markiert werden';

  @override
  String get clearCompletedDaily => 'Erledigte täglich löschen';

  @override
  String get clearCompletedDailySubtitle => 'Erledigte Aufgaben am Tagesende entfernen';

  @override
  String get donate => 'Spenden';

  @override
  String get donateSubtitle => 'Unterstütze die Entwicklung von Last Launcher';

  @override
  String get rateApp => 'Last Launcher bewerten';

  @override
  String get rateAppSubtitle => 'Hinterlasse eine Bewertung im Play Store';

  @override
  String get sendFeedback => 'Feedback senden';

  @override
  String get sendFeedbackSubtitle => 'Sende eine E-Mail an den Entwickler';

  @override
  String get help => 'Hilfe';

  @override
  String get helpSubtitle => 'Projektseite anzeigen';

  @override
  String get version => 'Version';

  @override
  String get license => 'Lizenz';

  @override
  String get openSourceLicenses => 'Open-Source-Lizenzen';

  @override
  String get aboutSubtitle => 'Version und Lizenzen';

  @override
  String get hintSwipeUp => 'Nach oben wischen für Apps';

  @override
  String hintSwipeRightFor(String module) {
    return 'Nach rechts wischen für $module';
  }

  @override
  String hintSwipeLeftFor(String module) {
    return 'Nach links wischen für $module';
  }

  @override
  String get hintLongPress => 'Lange drücken für Einstellungen';

  @override
  String get noResults => 'Keine Ergebnisse';

  @override
  String get emptyTaskList => 'Tippe, um eine Aufgabe hinzuzufügen';

  @override
  String get returnToAddTask => 'Eingabe drücken, um eine Aufgabe hinzuzufügen';

  @override
  String get actionRename => 'Umbenennen';

  @override
  String get actionUnpin => 'Lösen';

  @override
  String get actionPin => 'Anheften';

  @override
  String get actionPinFull => 'Voll';

  @override
  String get actionHide => 'Ausblenden';

  @override
  String get actionUnhide => 'Einblenden';

  @override
  String get actionRemove => 'Entfernen';

  @override
  String get actionClose => 'Schließen';

  @override
  String get actionAppInfo => 'App-Info';

  @override
  String get actionEnable => 'Aktivieren';

  @override
  String get renameDialogTitle => 'Umbenennen';

  @override
  String get renameDialogCancel => 'Abbrechen';

  @override
  String get renameDialogSave => 'Speichern';

  @override
  String get showWorkAppDot => 'Arbeitsprofil-Punkt anzeigen';

  @override
  String get showWorkAppDotSubtitle => 'Zeige einen kleinen Punkt vor Arbeitsprofil-Apps';

  @override
  String get showWorkAppDotOnHome => 'Punkt auf dem Startbildschirm anzeigen';

  @override
  String get showWorkAppDotOnHomeSubtitle => 'Arbeitsprofil-Punkt bei angehefteten Apps auf dem Startbildschirm anzeigen';

  @override
  String get hidePersonalWhenWorkActive => 'Private Apps ausblenden';

  @override
  String get hidePersonalWhenWorkActiveSubtitle => 'Private Apps werden wieder angezeigt, wenn das Arbeitsprofil pausiert wird';

  @override
  String get homeScreenFull => 'Startbildschirm ist voll';

  @override
  String get sectionObsidianSync => 'Obsidian-Synchronisation';

  @override
  String get obsidianSyncEnabled => 'Mit Obsidian-Tresor synchronisieren';

  @override
  String get obsidianSyncEnabledSubtitle => 'tasks.md in Ihrem lokalen Obsidian-Tresor lesen/schreiben';

  @override
  String get obsidianVaultFolder => 'Tresor-Ordner';

  @override
  String get obsidianVaultFolderNotSelected => 'Nicht ausgewählt';

  @override
  String get syncToVault => 'In Tresor hochladen';

  @override
  String get syncFromVault => 'Aus Tresor herunterladen';

  @override
  String get syncSuccess => 'Synchronisiert';

  @override
  String syncError(String error) {
    return 'Sync-Fehler: $error';
  }

  @override
  String get noFolderSelected => 'Kein Tresor-Ordner ausgewählt';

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
  String get backupSettings => 'Einstellungen sichern';

  @override
  String get backupSettingsSubtitle => 'Angeheftete Apps, Aufgaben und Einstellungen im Tresor speichern';

  @override
  String get backupSuccess => 'Backup gespeichert';

  @override
  String get backupFailed => 'Backup fehlgeschlagen';

  @override
  String get restoreSettings => 'Einstellungen wiederherstellen';

  @override
  String get restoreSettingsSubtitle => 'Angeheftete Apps, Aufgaben und Einstellungen aus dem Tresor wiederherstellen';

  @override
  String get restoreSettingsConfirm => 'Dies ersetzt Ihre aktuellen Einstellungen, angehefteten Apps und Aufgaben. Fortfahren?';

  @override
  String get restoreSuccess => 'Einstellungen wiederhergestellt';

  @override
  String get noBackupFound => 'Im Tresor wurde kein Backup gefunden';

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
