import 'dart:io';

import 'package:last_launcher/features/modules/tasks/task.dart';
import 'package:permission_handler/permission_handler.dart';

/// Syncs tasks between Last Launcher and a local Obsidian vault.
///
/// The vault is expected to already exist on the device. Tasks are stored as
/// markdown checkboxes in a subfolder:
///
///   <vault>/LastLauncher/Tasks.md
///
/// Each task is one line:
///   - [ ] Task title         (incomplete)
///   - [x] Task title         (complete)
///
/// No network access is used — everything is local file I/O.
class ObsidianSyncService {
  static const _folderName = 'LastLauncher';
  static const _fileName = 'Tasks.md';

  /// Returns the full path to the tasks file, or null if the vault path isn't
  /// configured / accessible.
  Future<String?> _tasksFilePath(String vaultPath) async {
    final cleanPath = vaultPath.endsWith('/')
        ? vaultPath.substring(0, vaultPath.length - 1)
        : vaultPath;
    final folder = Directory('${cleanPath}/$_folderName');
    if (!(await folder.exists())) {
      await folder.create(recursive: true);
    }
    return '${folder.path}/$_fileName';
  }

  /// Checks whether the app has permission to read/write shared storage.
  ///
  /// On Android 10+ (targetSdk 30+), accessing arbitrary paths under
  /// `/sdcard/Documents/` requires the `MANAGE_EXTERNAL_STORAGE` permission
  /// ("All files access" in system settings).
  Future<bool> hasStoragePermission() async {
    return await Permission.manageExternalStorage.isGranted;
  }

  /// Requests the "All files access" permission. On Android 13+ this opens the
  /// system settings page for the app.
  Future<bool> requestStoragePermission() async {
    final status = await Permission.manageExternalStorage.request();
    return status.isGranted;
  }

  /// Reads tasks from the vault file. Returns an empty list if the file doesn't
  /// exist yet.
  Future<List<Task>> readTasks(String vaultPath) async {
    final filePath = await _tasksFilePath(vaultPath);
    if (filePath == null) return [];
    final file = File(filePath);
    if (!(await file.exists())) return [];
    final content = await file.readAsString();
    return _parseMarkdown(content);
  }

  /// Writes tasks to the vault file, creating the folder and file if needed.
  Future<void> writeTasks(String vaultPath, List<Task> tasks) async {
    final filePath = await _tasksFilePath(vaultPath);
    if (filePath == null) return;
    final file = File(filePath);
    await file.create(recursive: true);
    await file.writeAsString(_serializeMarkdown(tasks));
  }

  /// Parses markdown checkbox lines into [Task] objects.
  ///
  /// Lines matching `- [ ] title` or `- [x] title` are recognized. Indentation
  /// is ignored. All other lines are skipped.
  static List<Task> _parseMarkdown(String content) {
    final tasks = <Task>[];
    final checkboxLine = RegExp(r'^\s*-\s*\[([ x])\]\s*(.*)$', multiLine: true);
    for (final match in checkboxLine.allMatches(content)) {
      final done = match.group(1) == 'x';
      final title = match.group(2)?.trim() ?? '';
      if (title.isEmpty) continue;
      tasks.add(Task(
        id: _taskId(title),
        title: title,
        done: done,
      ));
    }
    return tasks;
  }

  /// Serializes [Task] objects into markdown checkbox text.
  static String _serializeMarkdown(List<Task> tasks) {
    final lines = <String>[];
    for (final task in tasks) {
      final checkbox = task.done ? '[x]' : '[ ]';
      lines.add('- $checkbox ${task.title}');
    }
    return lines.join('\n') + (lines.isNotEmpty ? '\n' : '');
  }

  /// Derives a stable task id from its title. Used when importing from Obsidian
  /// where tasks have no explicit id.
  static String _taskId(String title) {
    // Simple stable id: hash of title. Good enough for a local task list.
    return title.hashCode.toUnsigned(32).toRadixString(16);
  }
}
