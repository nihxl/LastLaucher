import 'package:last_launcher/features/modules/tasks/task.dart';
import 'package:last_launcher/shared/data/app_channel.dart';

/// Syncs tasks between Last Launcher and a local Obsidian vault using the
/// Storage Access Framework (SAF).
///
/// The user picks a folder via the system document picker. Tasks are stored
/// as markdown checkboxes in a `LastLauncher/Tasks.md` file inside that folder:
///
///   - [ ] Task title         (incomplete)
///   - [x] Task title         (complete)
///
/// No network access is used — everything is local file I/O via content URIs.
class ObsidianSyncService {
  static const _folderName = 'LastLauncher';
  static const _fileName = 'Tasks.md';

  final AppChannel _channel;

  ObsidianSyncService(this._channel);

  /// Reads tasks from the vault file. Returns an empty list if the file
  /// doesn't exist yet or can't be read.
  Future<List<Task>> readTasks(String folderUri) async {
    final content = await _channel.readVaultFile(
      folderUri: folderUri,
      fileName: _fileName,
    );
    if (content == null || content.isEmpty) return [];
    return _parseMarkdown(content);
  }

  /// Writes tasks to the vault file, creating the folder and file if needed.
  Future<bool> writeTasks(String folderUri, List<Task> tasks) async {
    return await _channel.writeVaultFile(
      folderUri: folderUri,
      content: _serializeMarkdown(tasks),
      fileName: _fileName,
    );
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
