import 'dart:convert';

import 'package:last_launcher/features/app_drawer/app_list_state.dart';
import 'package:last_launcher/features/home/home_state.dart';
import 'package:last_launcher/features/modules/tasks/task_state.dart';
import 'package:last_launcher/features/settings/settings_state.dart';
import 'package:last_launcher/shared/data/app_channel.dart';

/// Backs up and restores all Last Launcher state to a single JSON file in the
/// user-selected Obsidian vault folder.
///
/// Backup file: `<vault>/LastLauncher/backup.json`
///
/// Contains:
///   - pinned apps (HomeState)
///   - tasks (TaskState)
///   - custom app labels and hidden apps (AppListState)
///   - all settings (SettingsState)
///
/// No network access — everything is local file I/O via content URIs.
class BackupService {
  static const _folderName = 'LastLauncher';
  static const _fileName = 'backup.json';

  final AppChannel _channel;

  BackupService(this._channel);

  /// Backs up all launcher state to the vault folder.
  ///
  /// Returns true on success, false on failure.
  Future<bool> backup({
    required String folderUri,
    required HomeState homeState,
    required TaskState taskState,
    required AppListState appListState,
    required SettingsState settingsState,
  }) async {
    final data = {
      'version': 1,
      'pinnedApps': homeState.toJson(),
      'tasks': taskState.toJson(),
      'customLabels': appListState.toJson(),
      'hiddenApps': appListState.hiddenAppsJson(),
      'settings': settingsState.toJson(),
    };
    final content = jsonEncode(data);
    return await _channel.writeVaultFile(
      folderUri: folderUri,
      content: content,
      fileName: _fileName,
    );
  }

  /// Restores all launcher state from the vault folder.
  ///
  /// Returns true on success, false on failure (or if no backup file exists).
  Future<bool> restore({
    required String folderUri,
    required HomeState homeState,
    required TaskState taskState,
    required AppListState appListState,
    required SettingsState settingsState,
  }) async {
    final content = await _channel.readVaultFile(
      folderUri: folderUri,
      fileName: _fileName,
    );
    if (content == null || content.isEmpty) return false;

    final Map<String, dynamic> data;
    try {
      data = jsonDecode(content) as Map<String, dynamic>;
    } on FormatException {
      return false;
    }

    final version = data['version'] as int? ?? 1;

    if (data['pinnedApps'] != null) {
      await homeState.fromJson(data['pinnedApps'] as List<dynamic>);
    }
    if (data['tasks'] != null) {
      await taskState.fromJson(data['tasks'] as List<dynamic>);
    }
    if (data['customLabels'] != null) {
      await appListState.fromJsonCustomLabels(
        data['customLabels'] as Map<String, dynamic>,
      );
    }
    if (data['hiddenApps'] != null) {
      await appListState.fromJsonHiddenApps(
        (data['hiddenApps'] as List<dynamic>).cast<String>(),
      );
    }
    if (data['settings'] != null) {
      await settingsState.fromJson(
        data['settings'] as Map<String, dynamic>,
        version: version,
      );
    }

    return true;
  }
}
