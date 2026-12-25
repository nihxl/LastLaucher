import 'package:flutter/material.dart';
import 'package:last_launcher/features/modules/launcher_module.dart';
import 'package:last_launcher/features/modules/none_module.dart';
import 'package:last_launcher/features/modules/tasks_module.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SearchPrefs {
  const SearchPrefs({
    required this.matchOriginal,
    required this.includeHidden,
    required this.hidePersonalWhenWorkActive,
  });

  final bool matchOriginal;
  final bool includeHidden;
  final bool hidePersonalWhenWorkActive;
}

class SettingsState extends ChangeNotifier {
  SettingsState(this._prefs) {
    _load();
  }

  /// Incremented when settings that require rebuilding the [MaterialApp]
  /// subtree change (theme mode, status bar visibility, background color).
  /// Exists separately from [notifyListeners] so routine setting changes
  /// (e.g. keyboard toggle) don't rebuild the entire app.
  final themeNotifier = ValueNotifier<int>(0);

  static const _themeKey = 'theme_mode';
  static const _autoKeyboardKey = 'auto_keyboard';
  static const _autoKeyboardTasksKey = 'auto_keyboard_tasks';
  static const _searchOnlyKey = 'search_only';
  static const _autoLaunchKey = 'auto_launch';
  static const _tasksEnabledKey = 'tasks_enabled';
  static const _leftPanelKey = 'left_panel';
  static const _rightPanelKey = 'right_panel';
  static const _showHintsKey = 'show_hints';
  static const _showWorkAppDotKey = 'show_work_app_dot';
  static const _showWorkAppDotOnHomeKey = 'show_work_app_dot_on_home';
  static const _hidePersonalWhenWorkActiveKey =
      'hide_personal_when_work_active';
  static const _removeOnCompleteKey = 'remove_on_complete';
  static const _hideStatusBarKey = 'hide_status_bar';
  static const _hidePinnedFromDrawerKey = 'hide_pinned_from_drawer';
  static const _includeHiddenInSearchKey = 'include_hidden_in_search';
  static const _matchOriginalNameKey = 'match_original_name';
  static const _lockedKey = 'locked';
  static const _doubleTapToSleepKey = 'double_tap_to_sleep';
  static const _quickLaunchHintsKey = 'quick_launch_hints';
  static const _extraCharKey = 'extra_char';
  static const _clearCompletedDailyKey = 'clear_completed_daily';
  static const _backgroundColorKey = 'background_color';
  static const _obsidianSyncEnabledKey = 'obsidian_sync_enabled';
  static const _obsidianVaultUriKey = 'obsidian_vault_uri';
  static const _aiApiKeyKey = 'ai_api_key';
  static const _aiSearchApiKeyKey = 'ai_search_api_key';
  static const _aiModelKey = 'ai_model';
  static const _aiReasoningEffortKey = 'ai_reasoning_effort';

  /// Default background color: Lavender (#E6E6FA).
  static const int _defaultBackgroundColor = 0xFFE6E6FA;

  final SharedPreferences _prefs;
  ThemeMode _themeMode = ThemeMode.system;
  bool _extraTheme = false;
  bool _autoKeyboard = true;
  bool _autoKeyboardTasks = true;
  bool _searchOnly = false;
  bool _autoLaunch = true;
  LauncherModule _leftPanel = const NoneModule();
  LauncherModule _rightPanel = const NoneModule();
  bool _showHints = true;
  bool _showWorkAppDot = true;
  bool _showWorkAppDotOnHome = false;
  bool _savedShowWorkAppDotOnHome = false;
  bool _savedShowWorkAppDot = true;
  bool _hidePersonalWhenWorkActive = false;
  bool _removeOnComplete = false;
  bool _hideStatusBar = false;
  bool _hidePinnedFromDrawer = true;
  bool _includeHiddenInSearch = false;
  bool _matchOriginalName = true;
  bool _locked = false;
  bool _doubleTapToSleep = true;
  bool _quickLaunchHints = false;
  bool _extraChar = false;
  bool _savedExtraCharFromAutoLaunch = false;
  bool _savedQuickLaunchHints = false;
  bool _savedQuickLaunchHintsFromAutoLaunch = false;
  bool _clearCompletedDaily = false;
  int _backgroundColor = _defaultBackgroundColor;
  bool _obsidianSyncEnabled = false;
  String _obsidianVaultUri = '';
  String _aiApiKey = '';
  String _aiSearchApiKey = '';
  String _aiModel = _defaultAIModel;
  String _aiReasoningEffort = 'none';

  /// Default model: Nemotron 3 Super (balanced general-purpose model).
  static const String _defaultAIModel = 'nvidia/nemotron-3.5-bolt-e4b';

  /// Reasoning effort options supported by Nemotron models.
  static const List<String> aiReasoningEffortOptions = ['none', 'medium', 'high'];

  ThemeMode get themeMode => _extraTheme ? ThemeMode.dark : _themeMode;
  bool get isExtra => _extraTheme;
  bool get autoKeyboard => _autoKeyboard;
  bool get autoKeyboardTasks => _autoKeyboardTasks;
  bool get searchOnly => _searchOnly;
  bool get autoLaunch => _autoLaunch;
  LauncherModule get leftPanel => _leftPanel;
  LauncherModule get rightPanel => _rightPanel;
  bool get tasksEnabled =>
      _leftPanel is TasksModule || _rightPanel is TasksModule;
  bool get showHints => _showHints;
  bool get showWorkAppDot => _showWorkAppDot;
  bool get showWorkAppDotOnHome => _showWorkAppDotOnHome;
  bool get hidePersonalWhenWorkActive => _hidePersonalWhenWorkActive;
  bool get removeOnComplete => _removeOnComplete;
  bool get hideStatusBar => _hideStatusBar;
  bool get hidePinnedFromDrawer => _hidePinnedFromDrawer;
  bool get includeHiddenInSearch => _includeHiddenInSearch;
  bool get matchOriginalName => _matchOriginalName;
  bool get locked => _locked;
  bool get doubleTapToSleep => _doubleTapToSleep;
  bool get quickLaunchHints => _quickLaunchHints;
  bool get extraChar => _extraChar;
  bool get clearCompletedDaily => _clearCompletedDaily;

  /// Whether Obsidian vault sync is enabled.
  bool get obsidianSyncEnabled => _obsidianSyncEnabled;

  /// Folder URI selected by the user via the system document picker.
  /// Empty string means no folder has been selected yet.
  String get obsidianVaultUri => _obsidianVaultUri;

  /// NVIDIA API key for Nemotron access. Stored in SharedPreferences only
  /// (not in the vault), since it is a secret.
  String get aiApiKey => _aiApiKey;

  /// Optional Tavily (`tvly-...`) or Brave Search API key for web search.
  /// When empty, DuckDuckGo is used with no API key required.
  String get aiSearchApiKey => _aiSearchApiKey;

  /// Selected Nemotron model ID.
  String get aiModel => _aiModel;

  /// Reasoning effort for the model: 'none', 'medium', or 'high'.
  String get aiReasoningEffort => _aiReasoningEffort;

  /// The user's chosen app background color. Defaults to Lavender.
  Color get backgroundColor => Color(_backgroundColor);
  SearchPrefs get searchPrefs => SearchPrefs(
    matchOriginal: _matchOriginalName,
    includeHidden: _includeHiddenInSearch,
    hidePersonalWhenWorkActive: _hidePersonalWhenWorkActive,
  );

  void _load() {
    final value = _prefs.getString(_themeKey);
    _extraTheme = value == 'extra';
    _themeMode = switch (value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    _autoKeyboard = _prefs.getBool(_autoKeyboardKey) ?? true;
    _autoKeyboardTasks = _prefs.getBool(_autoKeyboardTasksKey) ?? true;
    _searchOnly = _prefs.getBool(_searchOnlyKey) ?? false;
    _autoLaunch = _prefs.getBool(_autoLaunchKey) ?? true;
    final leftId = _prefs.getString(_leftPanelKey);
    final rightId = _prefs.getString(_rightPanelKey);
    if (leftId == null && rightId == null) {
      // Migrate legacy tasks_enabled flag.
      final legacyTasks = _prefs.getBool(_tasksEnabledKey) ?? false;
      _leftPanel = legacyTasks ? TasksModule() : const NoneModule();
      _rightPanel = const NoneModule();
    } else {
      _leftPanel = moduleById(leftId);
      _rightPanel = moduleById(rightId);
    }
    _showHints = _prefs.getBool(_showHintsKey) ?? true;
    _showWorkAppDot = _prefs.getBool(_showWorkAppDotKey) ?? true;
    _showWorkAppDotOnHome = _prefs.getBool(_showWorkAppDotOnHomeKey) ?? false;
    _hidePersonalWhenWorkActive =
        _prefs.getBool(_hidePersonalWhenWorkActiveKey) ?? false;
    _removeOnComplete = _prefs.getBool(_removeOnCompleteKey) ?? false;
    _hideStatusBar = _prefs.getBool(_hideStatusBarKey) ?? false;
    _hidePinnedFromDrawer = _prefs.getBool(_hidePinnedFromDrawerKey) ?? true;
    _includeHiddenInSearch = _prefs.getBool(_includeHiddenInSearchKey) ?? false;
    _matchOriginalName = _prefs.getBool(_matchOriginalNameKey) ?? true;
    _locked = _prefs.getBool(_lockedKey) ?? false;
    _doubleTapToSleep = _prefs.getBool(_doubleTapToSleepKey) ?? true;
    _quickLaunchHints = _prefs.getBool(_quickLaunchHintsKey) ?? false;
    _extraChar = _prefs.getBool(_extraCharKey) ?? false;
    _clearCompletedDaily = _prefs.getBool(_clearCompletedDailyKey) ?? false;
    _backgroundColor =
        _prefs.getInt(_backgroundColorKey) ?? _defaultBackgroundColor;
    _obsidianSyncEnabled = _prefs.getBool(_obsidianSyncEnabledKey) ?? false;
    _obsidianVaultUri = _prefs.getString(_obsidianVaultUriKey) ?? '';
    _aiApiKey = _prefs.getString(_aiApiKeyKey) ?? '';
    _aiSearchApiKey = _prefs.getString(_aiSearchApiKeyKey) ?? '';
    _aiModel = _prefs.getString(_aiModelKey) ?? _defaultAIModel;
    _aiReasoningEffort =
        _prefs.getString(_aiReasoningEffortKey) ?? 'none';
  }

  Future<void> setTheme(String value) async {
    _extraTheme = value == 'extra';
    _themeMode = switch (value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      'extra' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    notifyListeners();
    themeNotifier.value++;
    await _prefs.setString(_themeKey, value);
  }

  String get themeValue {
    if (_extraTheme) return 'extra';
    return switch (_themeMode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
  }

  Future<void> setAutoKeyboard(bool enabled) async {
    _autoKeyboard = enabled;
    notifyListeners();
    await _prefs.setBool(_autoKeyboardKey, enabled);
  }

  Future<void> setAutoKeyboardTasks(bool enabled) async {
    _autoKeyboardTasks = enabled;
    notifyListeners();
    await _prefs.setBool(_autoKeyboardTasksKey, enabled);
  }

  Future<void> setSearchOnly(bool enabled) async {
    _searchOnly = enabled;
    if (enabled) {
      if (_quickLaunchHints) {
        _savedQuickLaunchHints = true;
        _quickLaunchHints = false;
        await _prefs.setBool(_quickLaunchHintsKey, false);
      }
    } else if (_savedQuickLaunchHints) {
      _quickLaunchHints = true;
      _savedQuickLaunchHints = false;
      await _prefs.setBool(_quickLaunchHintsKey, true);
    }
    notifyListeners();
    await _prefs.setBool(_searchOnlyKey, enabled);
  }

  Future<void> setAutoLaunch(bool enabled) async {
    _autoLaunch = enabled;
    if (!enabled && _quickLaunchHints) {
      _savedQuickLaunchHintsFromAutoLaunch = true;
      _quickLaunchHints = false;
      await _prefs.setBool(_quickLaunchHintsKey, false);
    } else if (enabled && _savedQuickLaunchHintsFromAutoLaunch) {
      _quickLaunchHints = true;
      _savedQuickLaunchHintsFromAutoLaunch = false;
      await _prefs.setBool(_quickLaunchHintsKey, true);
    }
    if (!enabled && _extraChar) {
      _savedExtraCharFromAutoLaunch = true;
      _extraChar = false;
      await _prefs.setBool(_extraCharKey, false);
    } else if (enabled && _savedExtraCharFromAutoLaunch) {
      _extraChar = true;
      _savedExtraCharFromAutoLaunch = false;
      await _prefs.setBool(_extraCharKey, true);
    }
    notifyListeners();
    await _prefs.setBool(_autoLaunchKey, enabled);
  }

  Future<void> setLeftPanel(LauncherModule panel) async {
    _leftPanel = panel;
    if (panel is! NoneModule && _rightPanel.id == panel.id) {
      _rightPanel = const NoneModule();
      await _prefs.setString(_rightPanelKey, _rightPanel.id);
    }
    notifyListeners();
    await _prefs.setString(_leftPanelKey, panel.id);
  }

  Future<void> setRightPanel(LauncherModule panel) async {
    _rightPanel = panel;
    if (panel is! NoneModule && _leftPanel.id == panel.id) {
      _leftPanel = const NoneModule();
      await _prefs.setString(_leftPanelKey, _leftPanel.id);
    }
    notifyListeners();
    await _prefs.setString(_rightPanelKey, panel.id);
  }

  Future<void> setShowHints(bool enabled) async {
    _showHints = enabled;
    notifyListeners();
    await _prefs.setBool(_showHintsKey, enabled);
  }

  Future<void> setShowWorkAppDot(bool enabled) async {
    _showWorkAppDot = enabled;
    if (enabled) {
      _showWorkAppDotOnHome = _savedShowWorkAppDotOnHome;
    } else {
      _savedShowWorkAppDotOnHome = _showWorkAppDotOnHome;
      _showWorkAppDotOnHome = false;
    }
    notifyListeners();
    await _prefs.setBool(_showWorkAppDotKey, enabled);
    await _prefs.setBool(_showWorkAppDotOnHomeKey, _showWorkAppDotOnHome);
  }

  Future<void> setShowWorkAppDotOnHome(bool enabled) async {
    _showWorkAppDotOnHome = enabled;
    notifyListeners();
    await _prefs.setBool(_showWorkAppDotOnHomeKey, enabled);
  }

  Future<void> setHidePersonalWhenWorkActive(bool enabled) async {
    _hidePersonalWhenWorkActive = enabled;
    if (enabled) {
      _savedShowWorkAppDot = _showWorkAppDot;
      _savedShowWorkAppDotOnHome = _showWorkAppDotOnHome;
      _showWorkAppDot = false;
      _showWorkAppDotOnHome = false;
    } else {
      _showWorkAppDot = _savedShowWorkAppDot;
      _showWorkAppDotOnHome = _savedShowWorkAppDotOnHome;
    }
    notifyListeners();
    await _prefs.setBool(_hidePersonalWhenWorkActiveKey, enabled);
    await _prefs.setBool(_showWorkAppDotKey, _showWorkAppDot);
    await _prefs.setBool(_showWorkAppDotOnHomeKey, _showWorkAppDotOnHome);
  }

  Future<void> setRemoveOnComplete(bool enabled) async {
    _removeOnComplete = enabled;
    notifyListeners();
    await _prefs.setBool(_removeOnCompleteKey, enabled);
  }

  Future<void> setHideStatusBar(bool enabled) async {
    _hideStatusBar = enabled;
    notifyListeners();
    themeNotifier.value++;
    await _prefs.setBool(_hideStatusBarKey, enabled);
  }

  Future<void> setHidePinnedFromDrawer(bool enabled) async {
    _hidePinnedFromDrawer = enabled;
    notifyListeners();
    await _prefs.setBool(_hidePinnedFromDrawerKey, enabled);
  }

  Future<void> setIncludeHiddenInSearch(bool enabled) async {
    _includeHiddenInSearch = enabled;
    notifyListeners();
    await _prefs.setBool(_includeHiddenInSearchKey, enabled);
  }

  Future<void> setMatchOriginalName(bool enabled) async {
    _matchOriginalName = enabled;
    notifyListeners();
    await _prefs.setBool(_matchOriginalNameKey, enabled);
  }

  Future<void> setLocked(bool enabled) async {
    _locked = enabled;
    notifyListeners();
    await _prefs.setBool(_lockedKey, enabled);
  }

  Future<void> setDoubleTapToSleep(bool enabled) async {
    _doubleTapToSleep = enabled;
    notifyListeners();
    await _prefs.setBool(_doubleTapToSleepKey, enabled);
  }

  Future<void> setQuickLaunchHints(bool enabled) async {
    _quickLaunchHints = enabled;
    notifyListeners();
    await _prefs.setBool(_quickLaunchHintsKey, enabled);
  }

  Future<void> setExtraChar(bool enabled) async {
    _extraChar = enabled;
    notifyListeners();
    await _prefs.setBool(_extraCharKey, enabled);
  }

  Future<void> setClearCompletedDaily(bool enabled) async {
    _clearCompletedDaily = enabled;
    notifyListeners();
    await _prefs.setBool(_clearCompletedDailyKey, enabled);
  }

  Future<void> setObsidianSyncEnabled(bool enabled) async {
    _obsidianSyncEnabled = enabled;
    notifyListeners();
    await _prefs.setBool(_obsidianSyncEnabledKey, enabled);
  }

  Future<void> setObsidianVaultUri(String uri) async {
    _obsidianVaultUri = uri;
    notifyListeners();
    await _prefs.setString(_obsidianVaultUriKey, uri);
  }

  Future<void> setAiApiKey(String apiKey) async {
    _aiApiKey = apiKey.trim();
    notifyListeners();
    await _prefs.setString(_aiApiKeyKey, _aiApiKey);
  }

  Future<void> setAiSearchApiKey(String apiKey) async {
    _aiSearchApiKey = apiKey.trim();
    notifyListeners();
    await _prefs.setString(_aiSearchApiKeyKey, _aiSearchApiKey);
  }

  Future<void> setAiModel(String model) async {
    _aiModel = model;
    notifyListeners();
    await _prefs.setString(_aiModelKey, _aiModel);
  }

  Future<void> setAiReasoningEffort(String effort) async {
    _aiReasoningEffort = effort;
    notifyListeners();
    await _prefs.setString(_aiReasoningEffortKey, _aiReasoningEffort);
  }

  /// Persists the app's background color and triggers a theme rebuild
  /// (the color is applied via [ThemeData.scaffoldBackgroundColor] in
  /// `app.dart`, which is only rebuilt on [themeNotifier] ticks).
  Future<void> setBackgroundColor(Color color) async {
    final value = color.value;
    _backgroundColor = value;
    notifyListeners();
    themeNotifier.value++;
    await _prefs.setInt(_backgroundColorKey, value);
  }

  /// Serializes all settings to a JSON map for backup.
  Map<String, dynamic> toJson() {
    return {
      'themeMode': themeValue,
      'autoKeyboard': _autoKeyboard,
      'autoKeyboardTasks': _autoKeyboardTasks,
      'searchOnly': _searchOnly,
      'autoLaunch': _autoLaunch,
      'leftPanel': _leftPanel.id,
      'rightPanel': _rightPanel.id,
      'showHints': _showHints,
      'showWorkAppDot': _showWorkAppDot,
      'showWorkAppDotOnHome': _showWorkAppDotOnHome,
      'hidePersonalWhenWorkActive': _hidePersonalWhenWorkActive,
      'removeOnComplete': _removeOnComplete,
      'hideStatusBar': _hideStatusBar,
      'hidePinnedFromDrawer': _hidePinnedFromDrawer,
      'includeHiddenInSearch': _includeHiddenInSearch,
      'matchOriginalName': _matchOriginalName,
      'locked': _locked,
      'doubleTapToSleep': _doubleTapToSleep,
      'quickLaunchHints': _quickLaunchHints,
      'extraChar': _extraChar,
      'clearCompletedDaily': _clearCompletedDaily,
      'backgroundColor': _backgroundColor,
      'obsidianSyncEnabled': _obsidianSyncEnabled,
      'obsidianVaultUri': _obsidianVaultUri,
      'aiModel': _aiModel,
      'aiReasoningEffort': _aiReasoningEffort,
    };
  }

  /// Restores all settings from a JSON map (used when restoring from backup).
  ///
  /// [version] is the backup format version, used for forward compatibility.
  Future<void> fromJson(
    Map<String, dynamic> json, {
    int version = 1,
  }) async {
    final themeValue = json['themeMode'] as String?;
    if (themeValue != null) {
      _extraTheme = themeValue == 'extra';
      _themeMode = switch (themeValue) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
    }
    _autoKeyboard = json['autoKeyboard'] as bool? ?? _autoKeyboard;
    _autoKeyboardTasks = json['autoKeyboardTasks'] as bool? ?? _autoKeyboardTasks;
    _searchOnly = json['searchOnly'] as bool? ?? _searchOnly;
    _autoLaunch = json['autoLaunch'] as bool? ?? _autoLaunch;
    final leftId = json['leftPanel'] as String?;
    final rightId = json['rightPanel'] as String?;
    if (leftId != null) {
      _leftPanel = moduleById(leftId);
    }
    if (rightId != null) {
      _rightPanel = moduleById(rightId);
    }
    _showHints = json['showHints'] as bool? ?? _showHints;
    _showWorkAppDot = json['showWorkAppDot'] as bool? ?? _showWorkAppDot;
    _showWorkAppDotOnHome =
        json['showWorkAppDotOnHome'] as bool? ?? _showWorkAppDotOnHome;
    _hidePersonalWhenWorkActive =
        json['hidePersonalWhenWorkActive'] as bool? ??
            _hidePersonalWhenWorkActive;
    _removeOnComplete = json['removeOnComplete'] as bool? ?? _removeOnComplete;
    _hideStatusBar = json['hideStatusBar'] as bool? ?? _hideStatusBar;
    _hidePinnedFromDrawer =
        json['hidePinnedFromDrawer'] as bool? ?? _hidePinnedFromDrawer;
    _includeHiddenInSearch =
        json['includeHiddenInSearch'] as bool? ?? _includeHiddenInSearch;
    _matchOriginalName =
        json['matchOriginalName'] as bool? ?? _matchOriginalName;
    _locked = json['locked'] as bool? ?? _locked;
    _doubleTapToSleep = json['doubleTapToSleep'] as bool? ?? _doubleTapToSleep;
    _quickLaunchHints =
        json['quickLaunchHints'] as bool? ?? _quickLaunchHints;
    _extraChar = json['extraChar'] as bool? ?? _extraChar;
    _clearCompletedDaily =
        json['clearCompletedDaily'] as bool? ?? _clearCompletedDaily;
    _backgroundColor =
        json['backgroundColor'] as int? ?? _backgroundColor;
    _obsidianSyncEnabled =
        json['obsidianSyncEnabled'] as bool? ?? _obsidianSyncEnabled;
    _obsidianVaultUri =
        json['obsidianVaultUri'] as String? ?? _obsidianVaultUri;
    _aiModel = json['aiModel'] as String? ?? _aiModel;
    _aiReasoningEffort =
        json['aiReasoningEffort'] as String? ?? _aiReasoningEffort;

    notifyListeners();
    themeNotifier.value++;

    await _prefs.setString(_themeKey, themeValue ?? 'system');
    await _prefs.setBool(_autoKeyboardKey, _autoKeyboard);
    await _prefs.setBool(_autoKeyboardTasksKey, _autoKeyboardTasks);
    await _prefs.setBool(_searchOnlyKey, _searchOnly);
    await _prefs.setBool(_autoLaunchKey, _autoLaunch);
    await _prefs.setString(_leftPanelKey, _leftPanel.id);
    await _prefs.setString(_rightPanelKey, _rightPanel.id);
    await _prefs.setBool(_showHintsKey, _showHints);
    await _prefs.setBool(_showWorkAppDotKey, _showWorkAppDot);
    await _prefs.setBool(
        _showWorkAppDotOnHomeKey, _showWorkAppDotOnHome);
    await _prefs.setBool(
        _hidePersonalWhenWorkActiveKey, _hidePersonalWhenWorkActive);
    await _prefs.setBool(_removeOnCompleteKey, _removeOnComplete);
    await _prefs.setBool(_hideStatusBarKey, _hideStatusBar);
    await _prefs.setBool(_hidePinnedFromDrawerKey, _hidePinnedFromDrawer);
    await _prefs.setBool(
        _includeHiddenInSearchKey, _includeHiddenInSearch);
    await _prefs.setBool(_matchOriginalNameKey, _matchOriginalName);
    await _prefs.setBool(_lockedKey, _locked);
    await _prefs.setBool(_doubleTapToSleepKey, _doubleTapToSleep);
    await _prefs.setBool(_quickLaunchHintsKey, _quickLaunchHints);
    await _prefs.setBool(_extraCharKey, _extraChar);
    await _prefs.setBool(_clearCompletedDailyKey, _clearCompletedDaily);
    await _prefs.setInt(_backgroundColorKey, _backgroundColor);
    await _prefs.setBool(_obsidianSyncEnabledKey, _obsidianSyncEnabled);
    await _prefs.setString(_obsidianVaultUriKey, _obsidianVaultUri);
  }
}
