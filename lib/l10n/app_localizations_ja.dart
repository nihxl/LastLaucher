import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'Last Launcher';

  @override
  String get appTagline => 'これが最後のランチャー';

  @override
  String get settings => '設定';

  @override
  String get sectionAppearance => '外観';

  @override
  String get sectionHome => 'ホーム';

  @override
  String get sectionAppDrawer => 'アプリドロワー';

  @override
  String get sectionTasks => 'タスク';

  @override
  String get sectionModules => 'モジュール';

  @override
  String get sectionSupport => 'サポート';

  @override
  String get sectionAbout => '概要';

  @override
  String get sectionSearch => '検索';

  @override
  String get sectionWork => '仕事用プロファイル';

  @override
  String get sectionAI => 'AI assistant';

  @override
  String get themeTitle => 'テーマ';

  @override
  String get themeSystem => 'システム';

  @override
  String get themeLight => 'ライト';

  @override
  String get themeDark => 'ダーク';

  @override
  String get themeExtra => 'Extra';

  @override
  String get hideStatusBar => 'フルスクリーン';

  @override
  String get hideStatusBarSubtitle => 'ステータスバーとナビゲーションを非表示';

  @override
  String get showHints => 'ヒントを表示';

  @override
  String get showHintsSubtitle => 'アプリ全体で使用ヒントを表示';

  @override
  String get hidePinnedApps => '固定したアプリを非表示';

  @override
  String get hidePinnedAppsSubtitle => '固定したアプリをアプリドロワーから隠す';

  @override
  String get includeHiddenInSearch => '非表示アプリも検索対象';

  @override
  String get includeHiddenInSearchSubtitle => '検索で非表示のアプリも一致させる';

  @override
  String get matchOriginalName => '元の名前と一致';

  @override
  String get matchOriginalNameSubtitle => '名前を変更したアプリを元の名前で検索できる';

  @override
  String get hiddenApps => '非表示のアプリ';

  @override
  String get hiddenAppsNone => 'なし';

  @override
  String hiddenAppsCount(int count) {
    return '$count件非表示';
  }

  @override
  String get noHiddenApps => '非表示のアプリはありません';

  @override
  String get leftOfHome => '左モジュール';

  @override
  String get rightOfHome => '右モジュール';

  @override
  String get panelNone => 'なし';

  @override
  String get lockLayout => 'レイアウトをロック';

  @override
  String get lockLayoutSubtitle => 'ピン留めとホーム画面の長押しを無効化';

  @override
  String get doubleTapToSleep => 'ダブルタップでスリープ';

  @override
  String get doubleTapToSleepSubtitle => 'システム設定でアクセシビリティサービスを有効にする必要があります';

  @override
  String get doubleTapToSleepDialogTitle => 'Turn on accessibility service';

  @override
  String get doubleTapToSleepDialog => 'This uses the AccessibilityService API to lock the screen when you double-tap. It does nothing else. You will be redirected to system settings to turn it on.';

  @override
  String get doubleTapToSleepPrivacy => 'We do not collect, store, or share any personal or sensitive user data through the AccessibilityService API.';

  @override
  String get setAsDefault => 'デフォルトホームアプリに設定';

  @override
  String get setAsDefaultSubtitle => 'システム選択画面を開く';

  @override
  String get searchOnlyMode => '検索のみ';

  @override
  String get searchOnlyModeSubtitle => 'アプリ名を非表示にし、検索で起動';

  @override
  String get autoShowKeyboard => 'キーボードを表示';

  @override
  String get autoShowKeyboardAppsSubtitle => 'ドロワーを開いたときにキーボードを表示';

  @override
  String get autoShowKeyboardTasksSubtitle => 'タスクを開いたときにキーボードを表示';

  @override
  String get autoLaunchOnMatch => '一致時に自動起動';

  @override
  String get autoLaunchOnMatchSubtitle => '一つのアプリが一致したら起動';

  @override
  String get quickLaunchHints => 'クイック起動ヒント';

  @override
  String get quickLaunchHintsSubtitle => '起動するための最短のユニークな文字を強調表示';

  @override
  String get extraChar => 'Extra character';

  @override
  String get extraCharSubtitle => 'Require an extra character before auto-launch';

  @override
  String get panelTasks => 'タスク';

  @override
  String get panelAI => 'AI assistant';

  @override
  String get removeOnComplete => '完了時に削除';

  @override
  String get removeOnCompleteSubtitle => '完了したタスクを削除';

  @override
  String get clearCompletedDaily => '完了タスクを毎日クリア';

  @override
  String get clearCompletedDailySubtitle => '1日の終わりに完了タスクを削除';

  @override
  String get donate => '寄付';

  @override
  String get donateSubtitle => 'Last Launcherの開発を支援';

  @override
  String get rateApp => 'Last Launcherを評価';

  @override
  String get rateAppSubtitle => 'Playストアでレビューを残す';

  @override
  String get sendFeedback => 'フィードバックを送信';

  @override
  String get sendFeedbackSubtitle => '開発者にメールを送る';

  @override
  String get help => 'ヘルプ';

  @override
  String get helpSubtitle => 'プロジェクトページを表示';

  @override
  String get version => 'バージョン';

  @override
  String get license => 'ライセンス';

  @override
  String get openSourceLicenses => 'オープンソースライセンス';

  @override
  String get aboutSubtitle => 'バージョンとライセンス';

  @override
  String get hintSwipeUp => '上にスワイプでアプリ';

  @override
  String hintSwipeRightFor(String module) {
    return '右にスワイプで$module';
  }

  @override
  String hintSwipeLeftFor(String module) {
    return '左にスワイプで$module';
  }

  @override
  String get hintLongPress => '長押しで設定';

  @override
  String get noResults => '結果なし';

  @override
  String get emptyTaskList => '入力してタスクを追加';

  @override
  String get returnToAddTask => 'Enterキーでタスクを追加';

  @override
  String get actionRename => '名前変更';

  @override
  String get actionUnpin => 'ピン解除';

  @override
  String get actionPin => 'ピン留め';

  @override
  String get actionPinFull => '満杯';

  @override
  String get actionHide => '非表示';

  @override
  String get actionUnhide => '再表示';

  @override
  String get actionRemove => '削除';

  @override
  String get actionClose => '閉じる';

  @override
  String get actionAppInfo => 'アプリ情報';

  @override
  String get actionEnable => '有効にする';

  @override
  String get renameDialogTitle => '名前変更';

  @override
  String get renameDialogCancel => 'キャンセル';

  @override
  String get renameDialogSave => '保存';

  @override
  String get showWorkAppDot => '仕事用プロファイルのドットを表示';

  @override
  String get showWorkAppDotSubtitle => '仕事用プロファイルのアプリの前に小さなドットを表示';

  @override
  String get showWorkAppDotOnHome => 'ホーム画面に仕事用ドットを表示';

  @override
  String get showWorkAppDotOnHomeSubtitle => 'ホーム画面に固定されたアプリに仕事用プロファイルのドットを表示';

  @override
  String get hidePersonalWhenWorkActive => '仕事用以外のアプリを表示しない';

  @override
  String get hidePersonalWhenWorkActiveSubtitle => '仕事用プロファイルが一時停止されると、仕事用以外のアプリが再表示されます';

  @override
  String get homeScreenFull => 'ホーム画面がいっぱいです';

  @override
  String get sectionObsidianSync => 'Obsidian同期';

  @override
  String get obsidianSyncEnabled => 'Obsidian金庫と同期';

  @override
  String get obsidianSyncEnabledSubtitle => 'ローカルObsidian金庫の tasks.md を読み書き';

  @override
  String get obsidianVaultFolder => '金庫フォルダ';

  @override
  String get obsidianVaultFolderNotSelected => '未選択';

  @override
  String get syncToVault => '金庫にプッシュ';

  @override
  String get syncFromVault => '金庫からプル';

  @override
  String get syncSuccess => '同期完了';

  @override
  String syncError(String error) {
    return '同期エラー: $error';
  }

  @override
  String get noFolderSelected => '金庫フォルダが選択されていません';

  @override
  String get obsidianVaultFolderPermission => 'All files access';

  @override
  String get obsidianVaultFolderPermissionSubtitle => 'Grant access to read/write files outside the app';

  @override
  String get obsidianVaultFolderHint => '/storage/emulated/0/Documents/Obsidian';

  @override
  String get obsidianVaultFolderSave => 'Save';

  @override
  String get sectionBackup => 'バックアップ';

  @override
  String get backupSettings => '設定をバックアップ';

  @override
  String get backupSettingsSubtitle => 'ピン留めアプリ、タスク、設定を金庫に保存';

  @override
  String get backupSuccess => 'バックアップを保存しました';

  @override
  String get backupFailed => 'バックアップに失敗しました';

  @override
  String get restoreSettings => '設定を復元';

  @override
  String get restoreSettingsSubtitle => '金庫からピン留めアプリ、タスク、設定を復元';

  @override
  String get restoreSettingsConfirm => 'これにより、現在の設定、ピン留めアプリ、タスクが置き換えられます。続行しますか?';

  @override
  String get restoreSuccess => '設定を復元しました';

  @override
  String get noBackupFound => '金庫にバックアップが見つかりませんでした';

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
