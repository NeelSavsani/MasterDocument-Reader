import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FileAccessPermissionService {
  FileAccessPermissionService._();

  static const _requestShownKey = 'all_files_access_request_shown';
  static const _settingsChannel = MethodChannel('master_document_reader/sharing');

  /// Requests Android file access once, on the first app launch.
  static Future<void> requestOnFirstLaunch() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;

    final preferences = SharedPreferencesAsync();
    if (await preferences.getBool(_requestShownKey) ?? false) return;

    try {
      final androidInfo = await DeviceInfoPlugin().androidInfo;
      if (androidInfo.version.sdkInt >= 30) {
        // Android presents its dedicated "Allow access to manage all files"
        // system settings page for this permission.
        await Permission.manageExternalStorage.request();
      } else {
        await Permission.storage.request();
      }
      await preferences.setBool(_requestShownKey, true);
    } catch (error) {
      debugPrint('Could not request file access: $error');
    }
  }

  /// Checks whether broad file access is currently granted on Android.
  static Future<bool> hasFileAccess() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;

    final androidInfo = await DeviceInfoPlugin().androidInfo;
    if (androidInfo.version.sdkInt >= 30) {
      return Permission.manageExternalStorage.isGranted;
    }
    return Permission.storage.isGranted;
  }

  /// Opens Android's all-files access request again when the user asks for it.
  static Future<bool> requestFileAccess() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;

    final androidInfo = await DeviceInfoPlugin().androidInfo;
    if (androidInfo.version.sdkInt >= 30) {
      await Permission.manageExternalStorage.request();
    } else {
      await Permission.storage.request();
    }
    return hasFileAccess();
  }

  /// Opens Android's dedicated all-files access toggle for this application.
  static Future<void> openFileAccessSettings() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;

    final androidInfo = await DeviceInfoPlugin().androidInfo;
    if (androidInfo.version.sdkInt >= 30) {
      await _settingsChannel.invokeMethod<void>('openFileAccessSettings');
    } else {
      await openAppSettings();
    }
  }
}
