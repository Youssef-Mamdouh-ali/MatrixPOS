import 'package:package_info_plus/package_info_plus.dart';

class AppInfo {
  AppInfo._();

  static String version = '';

  static Future<void> load() async {
    try {
      final info = await PackageInfo.fromPlatform();
      version = info.version;
    } catch (_) {
      version = '';
    }
  }
}