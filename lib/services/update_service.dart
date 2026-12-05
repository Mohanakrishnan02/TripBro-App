import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Checks GitHub Releases for a newer TripBro APK (sideload / pre-Play channel).
class UpdateService {
  static const releasesApi = 'https://api.github.com/repos/Mohanakrishnan02/TripBro-App/releases/latest';
  static const releasesPage = 'https://github.com/Mohanakrishnan02/TripBro-App/releases/latest';
  static const _headers = {
    'Accept': 'application/vnd.github+json',
    'User-Agent': 'TripBro-Android',
    'X-GitHub-Api-Version': '2022-11-28',
  };

  static Future<PackageInfo> current() => PackageInfo.fromPlatform();

  static Future<UpdateCheckResult> check() async {
    final info = await PackageInfo.fromPlatform();
    final currentLabel = '${info.version}+${info.buildNumber}';
    try {
      final res = await http
          .get(Uri.parse(releasesApi), headers: _headers)
          .timeout(const Duration(seconds: 15));

      if (res.statusCode == 200) {
        return _fromApiJson(info, jsonDecode(res.body) as Map<String, dynamic>);
      }

      // Fallback: public releases page (works when API rate-limits anonymous clients).
      final page = await http
          .get(Uri.parse(releasesPage), headers: {'User-Agent': 'TripBro-Android'})
          .timeout(const Duration(seconds: 15));
      if (page.statusCode >= 200 && page.statusCode < 400) {
        final parsed = _fromHtml(info, page.body, page.headers['location'] ?? page.request?.url.toString() ?? releasesPage);
        if (parsed != null) return parsed;
      }

      return UpdateCheckResult(
        current: info.version,
        currentBuild: info.buildNumber,
        latest: info.version,
        apkUrl: null,
        hasUpdate: false,
        message: 'Could not reach updates (HTTP ${res.statusCode}). Tap Open releases to install manually.\nInstalled: $currentLabel',
      );
    } catch (e) {
      return UpdateCheckResult(
        current: info.version,
        currentBuild: info.buildNumber,
        latest: info.version,
        apkUrl: null,
        hasUpdate: false,
        message: 'Update check failed (no network or blocked). Open Releases to download the APK.\nInstalled: $currentLabel',
      );
    }
  }

  static UpdateCheckResult _fromApiJson(PackageInfo info, Map<String, dynamic> json) {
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
    final hasUpdate = _isNewer(tag, info.version) ||
        (tag == info.version && _buildFromTagNotes(json) > (int.tryParse(info.buildNumber) ?? 0));
    return UpdateCheckResult(
      current: info.version,
      currentBuild: info.buildNumber,
      latest: tag.isEmpty ? info.version : tag,
      apkUrl: apk,
      hasUpdate: hasUpdate,
      message: hasUpdate
          ? 'TripBro $tag is ready. Tap Download to install over your current app.'
          : 'You are on the latest build (${info.version}+${info.buildNumber}).',
    );
  }

  static int _buildFromTagNotes(Map<String, dynamic> json) {
    final body = (json['body'] as String?) ?? '';
    final m = RegExp(r'\+(\d+)').firstMatch(body);
    return m == null ? 0 : int.tryParse(m.group(1)!) ?? 0;
  }

  static UpdateCheckResult? _fromHtml(PackageInfo info, String html, String finalUrl) {
    final tagMatch = RegExp(r'/releases/tag/v?([0-9]+(?:\.[0-9]+){1,3})').firstMatch(html) ??
        RegExp(r'/releases/tag/v?([0-9]+(?:\.[0-9]+){1,3})').firstMatch(finalUrl);
    if (tagMatch == null) return null;
    final tag = tagMatch.group(1)!;
    final apkMatch = RegExp(
      r'https://github\.com/Mohanakrishnan02/TripBro-App/releases/download/[^"\s]+?\.apk',
      caseSensitive: false,
    ).firstMatch(html);
    final hasUpdate = _isNewer(tag, info.version);
    return UpdateCheckResult(
      current: info.version,
      currentBuild: info.buildNumber,
      latest: tag,
      apkUrl: apkMatch?.group(0),
      hasUpdate: hasUpdate,
      message: hasUpdate
          ? 'TripBro $tag is ready. Tap Download to install over your current app.'
          : 'You are on the latest build (${info.version}+${info.buildNumber}).',
    );
  }

  static Future<void> openLatest({String? apkUrl}) async {
    final uri = Uri.parse(apkUrl ?? releasesPage);
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok) {
      await launchUrl(Uri.parse(releasesPage), mode: LaunchMode.externalApplication);
    }
  }

  static bool _isNewer(String latest, String current) {
    List<int> parts(String v) =>
        v.split(RegExp(r'[^0-9]+')).where((s) => s.isNotEmpty).map(int.parse).toList();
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
  final String currentBuild;
  final String latest;
  final String? apkUrl;
  final bool hasUpdate;
  final String message;
  const UpdateCheckResult({
    required this.current,
    this.currentBuild = '',
    required this.latest,
    required this.apkUrl,
    required this.hasUpdate,
    required this.message,
  });
}
