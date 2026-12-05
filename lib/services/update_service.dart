import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Checks GitHub Releases for a newer TripBro APK (sideload / pre-Play channel).
class UpdateService {
  static const releasesApi = 'https://api.github.com/repos/Mohanakrishnan02/TripBro-App/releases/latest';
  static const releasesPage = 'https://github.com/Mohanakrishnan02/TripBro-App/releases/latest';

  static Future<PackageInfo> current() => PackageInfo.fromPlatform();

  static Future<UpdateCheckResult> check() async {
    final info = await PackageInfo.fromPlatform();
    try {
      final res = await http.get(
        Uri.parse(releasesApi),
        headers: {'Accept': 'application/vnd.github+json'},
      ).timeout(const Duration(seconds: 12));
      if (res.statusCode != 200) {
        return UpdateCheckResult(current: info.version, latest: info.version, apkUrl: null, hasUpdate: false, message: 'Could not reach updates (${res.statusCode}).');
      }
      final json = jsonDecode(res.body) as Map<String, dynamic>;
      final tag = (json['tag_name'] as String? ?? '').replaceFirst(RegExp(r'^v'), '');
      final assets = (json['assets'] as List?) ?? const [];
      String? apk;
      for (final a in assets) {
        final name = (a as Map)['name']?.toString() ?? '';
        if (name.toLowerCase().endsWith('.apk')) {
          apk = a['browser_download_url']?.toString();
          break;
        }
      }
      final hasUpdate = _isNewer(tag, info.version);
      return UpdateCheckResult(
        current: info.version,
        latest: tag.isEmpty ? info.version : tag,
        apkUrl: apk,
        hasUpdate: hasUpdate,
        message: hasUpdate ? 'TripBro $tag is ready to install.' : 'You are on the latest build (${info.version}).',
      );
    } catch (e) {
      return UpdateCheckResult(
        current: info.version,
        latest: info.version,
        apkUrl: null,
        hasUpdate: false,
        message: 'Update check failed. Open GitHub Releases manually.',
      );
    }
  }

  static Future<void> openLatest({String? apkUrl}) async {
    final uri = Uri.parse(apkUrl ?? releasesPage);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  static bool _isNewer(String latest, String current) {
    List<int> parts(String v) => v.split(RegExp(r'[^0-9]+')).where((s) => s.isNotEmpty).map(int.parse).toList();
    final a = parts(latest);
    final b = parts(current);
    for (var i = 0; i < 3; i++) {
      final x = i < a.length ? a[i] : 0;
      final y = i < b.length ? b[i] : 0;
      if (x != y) return x > y;
    }
    return false;
  }
}

class UpdateCheckResult {
  final String current;
  final String latest;
  final String? apkUrl;
  final bool hasUpdate;
  final String message;
  const UpdateCheckResult({
    required this.current,
    required this.latest,
    required this.apkUrl,
    required this.hasUpdate,
    required this.message,
  });
}
