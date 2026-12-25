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
  }) async {
    try {
      final result = await _channel.invokeMethod<String>('readVaultFile', {
        'folderPath': folderPath,
        'fileName': fileName,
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
  }) async {
    try {
      await _channel.invokeMethod<void>('writeVaultFile', {
        'folderPath': folderPath,
        'content': content,
        'fileName': fileName,
      });
      return true;
    } on PlatformException catch (e) {
      debugPrint('Failed to write vault file: $e');
      return false;
    }
  }
}
