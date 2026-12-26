import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:last_launcher/shared/data/models.dart';

class AppChannel {
  AppChannel();

  static const _channel = MethodChannel('nl.bw20.last_launcher/apps');

  VoidCallback? onOpenSettings;

  void initialize() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'openSettings') {
        onOpenSettings?.call();
      }
      return null;
    });
  }

  Future<bool> consumePendingOpenSettings() async {
    try {
      final result = await _channel.invokeMethod<bool>(
        'consumePendingOpenSettings',
      );
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('Failed to consume pending open settings: $e');
      return false;
    }
  }

  Future<List<AppInfo>> getInstalledApps() async {
    try {
      final result = await _channel.invokeListMethod<Map>('getInstalledApps');
      if (result == null) return [];

      return result.map((map) {
        return AppInfo(
          packageName: map['packageName'] as String,
          label: map['label'] as String,
          isWorkApp: map['isWorkApp'] as bool? ?? false,
        );
      }).toList();
    } on PlatformException catch (e) {
      debugPrint('Failed to get installed apps: $e');
      return [];
    }
  }

  Future<void> expandQuickSettings() async {
    try {
      await _channel.invokeMethod<void>('expandQuickSettings');
    } on PlatformException catch (e) {
      debugPrint('Failed to expand quick settings: $e');
    }
  }

  Future<void> launchApp(String packageName, {bool isWorkApp = false}) async {
    try {
      await _channel.invokeMethod<void>('launchApp', {
        'packageName': packageName,
        'isWorkApp': isWorkApp,
      });
    } on PlatformException catch (e) {
      debugPrint('Failed to launch $packageName: $e');
    }
  }

  Future<void> openAppInfo(String packageName) async {
    try {
      await _channel.invokeMethod<void>('openAppInfo', {
        'packageName': packageName,
      });
    } on PlatformException catch (e) {
      debugPrint('Failed to open app info for $packageName: $e');
    }
  }

  Future<bool> lockScreen() async {
    try {
      final result = await _channel.invokeMethod<bool>('lockScreen');
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('Failed to lock screen: $e');
      return false;
    }
  }

  Future<void> openAccessibilitySettings() async {
    try {
      await _channel.invokeMethod<void>('openAccessibilitySettings');
    } on PlatformException catch (e) {
      debugPrint('Failed to open accessibility settings: $e');
    }
  }

  Future<bool> isAccessibilityServiceEnabled() async {
    try {
      final result = await _channel.invokeMethod<bool>(
        'isAccessibilityServiceEnabled',
      );
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('Failed to check accessibility service: $e');
      return false;
    }
  }

  Future<void> setFullscreen(bool enabled) async {
    try {
      await _channel.invokeMethod<void>('setFullscreen', {'enabled': enabled});
    } on PlatformException catch (e) {
      debugPrint('Failed to toggle fullscreen: $e');
    }
  }

  Future<bool> hasWorkProfile() async {
    try {
      final result = await _channel.invokeMethod<bool>('hasWorkProfile');
      return result ?? false;
    } catch (e) {
      debugPrint('Failed to check work profile: $e');
      return false;
    }
  }

  Future<bool> isDefaultLauncher() async {
    try {
      final result = await _channel.invokeMethod<bool>('isDefaultLauncher');
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('Failed to check default launcher status: $e');
      return false;
    }
  }

  Future<void> requestDefaultLauncher() async {
    try {
      await _channel.invokeMethod<void>('requestDefaultLauncher');
    } on PlatformException catch (e) {
      debugPrint('Failed to request default launcher: $e');
    }
  }

  /// Checks whether the "All files access" permission (MANAGE_EXTERNAL_STORAGE)
  /// is granted. On Android 10 and below this always returns true.
  Future<bool> isManageExternalStorageGranted() async {
    final result = await _channel.invokeMethod<bool>('isManageExternalStorageGranted');
    return result ?? false;
  }

  /// Opens the system "All files access" settings screen so the user can grant
  /// the MANAGE_EXTERNAL_STORAGE permission.
  Future<void> openAllFilesAccessSettings() async {
    await _channel.invokeMethod<void>('openAllFilesAccessSettings');
  }

  /// Reads the vault file content from a plain filesystem path.
  /// Returns the file content as a string, or null on failure.
  Future<String?> readVaultFile({
    required String folderPath,
    String fileName = 'Tasks.md',
    bool useRoot = false,
  }) async {
    try {
      final result = await _channel.invokeMethod<String>('readVaultFile', {
        'folderPath': folderPath,
        'fileName': fileName,
        'useRoot': useRoot,
      });
      return result;
    } on PlatformException catch (e) {
      debugPrint('Failed to read vault file: $e');
      return null;
    }
  }

  /// Writes content to the vault file via a plain filesystem path.
  Future<bool> writeVaultFile({
    required String folderPath,
    required String content,
    String fileName = 'Tasks.md',
    bool useRoot = false,
  }) async {
    try {
      await _channel.invokeMethod<void>('writeVaultFile', {
        'folderPath': folderPath,
        'content': content,
        'fileName': fileName,
        'useRoot': useRoot,
      });
      return true;
    } on PlatformException catch (e) {
      debugPrint('Failed to write vault file: $e');
      return false;
    }
  }

  /// Lists relative folder (trailing `/`) and file paths inside the Obsidian
  /// vault root or an optional [subPath].
  Future<List<String>> listVaultFiles({
    required String folderPath,
    String? subPath,
  }) async {
    try {
      final result = await _channel.invokeListMethod<String>(
        'listVaultFiles',
        {
          'folderPath': folderPath,
          if (subPath != null && subPath.trim().isNotEmpty)
            'subPath': subPath.trim(),
        },
      );
      return result ?? [];
    } on PlatformException catch (e) {
      debugPrint('Failed to list vault files: $e');
      return [];
    }
  }

  /// Plays native Android vibration + sound for Pomodoro cycle transitions.
  Future<void> playPomodoroAlert({
    required bool isCompletion,
    String? soundUri,
  }) async {
    try {
      await _channel.invokeMethod<void>('playPomodoroAlert', {
        'isCompletion': isCompletion,
        if (soundUri != null) 'soundUri': soundUri,
      });
    } on PlatformException catch (e) {
      debugPrint('Failed to play Pomodoro alert: $e');
    }
  }

  /// Opens Android's ringtone picker and returns the chosen URI (or 'silent').
  Future<String?> pickPomodoroSound({String? currentUri}) async {
    try {
      return await _channel.invokeMethod<String>('pickPomodoroSound', {
        if (currentUri != null) 'currentUri': currentUri,
      });
    } on PlatformException catch (e) {
      debugPrint('Failed to pick Pomodoro sound: $e');
      return null;
    }
  }

  Future<bool> hasCalendarPermission() async {
    try {
      final result = await _channel.invokeMethod<bool>('hasCalendarPermission');
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('Failed to check calendar permission: $e');
      return false;
    }
  }

  Future<bool> requestCalendarPermission() async {
    try {
      final result =
          await _channel.invokeMethod<bool>('requestCalendarPermission');
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('Failed to request calendar permission: $e');
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> getCalendarEvents({
    required int startMillis,
    required int endMillis,
  }) async {
    try {
      final result = await _channel.invokeListMethod<Map>(
        'getCalendarEvents',
        {'startMillis': startMillis, 'endMillis': endMillis},
      );
      if (result == null) return [];
      return result.map(Map<String, dynamic>.from).toList();
    } on PlatformException catch (e) {
      debugPrint('Failed to query calendar events: $e');
      return [];
    }
  }

  Future<String?> insertCalendarEvent({
    required String title,
    required int startMillis,
    required int endMillis,
    required bool allDay,
    String? notes,
    int? reminderMinutes,
  }) async {
    try {
      return await _channel.invokeMethod<String>('insertCalendarEvent', {
        'title': title,
        'startMillis': startMillis,
        'endMillis': endMillis,
        'allDay': allDay,
        if (notes != null) 'notes': notes,
        if (reminderMinutes != null) 'reminderMinutes': reminderMinutes,
      });
    } on PlatformException catch (e) {
      debugPrint('Failed to insert calendar event: $e');
      return null;
    }
  }

  Future<bool> updateCalendarEvent({
    required String eventId,
    String? title,
    int? startMillis,
    int? endMillis,
    bool? allDay,
    String? notes,
    int? reminderMinutes,
  }) async {
    try {
      final result = await _channel.invokeMethod<bool>('updateCalendarEvent', {
        'eventId': eventId,
        if (title != null) 'title': title,
        if (startMillis != null) 'startMillis': startMillis,
        if (endMillis != null) 'endMillis': endMillis,
        if (allDay != null) 'allDay': allDay,
        if (notes != null) 'notes': notes,
        if (reminderMinutes != null) 'reminderMinutes': reminderMinutes,
      });
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('Failed to update calendar event: $e');
      return false;
    }
  }

  Future<bool> deleteCalendarEvent(String eventId) async {
    try {
      final result = await _channel.invokeMethod<bool>(
        'deleteCalendarEvent',
        {'eventId': eventId},
      );
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('Failed to delete calendar event: $e');
      return false;
    }
  }
}
