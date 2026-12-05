import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

/// Checks GitHub Releases and installs the APK in-place (same package update).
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
          ? 'TripBro $tag is ready. TripBro will download and open the system installer — same app, updated in place.'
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
          ? 'TripBro $tag is ready. TripBro will download and open the system installer — same app, updated in place.'
          : 'You are on the latest build (${info.version}+${info.buildNumber}).',
    );
  }

  /// Download APK inside the app, then open Android’s package installer (updates this install).
  static Future<UpdateInstallResult> downloadAndInstall(
    String apkUrl, {
    void Function(double progress)? onProgress,
  }) async {
    if (!Platform.isAndroid) {
      await openLatest(apkUrl: apkUrl);
      return const UpdateInstallResult(ok: true, message: 'Opened download page.');
    }

    try {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/TripBro-update.apk');
      if (await file.exists()) {
        try {
          await file.delete();
        } catch (_) {}
      }

      final client = http.Client();
      try {
        final req = http.Request('GET', Uri.parse(apkUrl));
        req.headers['User-Agent'] = 'TripBro-Android';
        final res = await client.send(req).timeout(const Duration(minutes: 3));
        if (res.statusCode < 200 || res.statusCode >= 400) {
          return UpdateInstallResult(ok: false, message: 'Download failed (HTTP ${res.statusCode}).');
        }
        final total = res.contentLength ?? 0;
        var received = 0;
        final sink = file.openWrite();
        await for (final chunk in res.stream) {
          sink.add(chunk);
          received += chunk.length;
          if (total > 0 && onProgress != null) {
            onProgress((received / total).clamp(0.0, 1.0));
          }
        }
        await sink.flush();
        await sink.close();
      } finally {
        client.close();
      }

      if (!await file.exists() || await file.length() < 1000) {
        return const UpdateInstallResult(ok: false, message: 'Download incomplete. Try again.');
      }

      onProgress?.call(1);
      final opened = await OpenFilex.open(file.path, type: 'application/vnd.android.package-archive');
      if (opened.type == ResultType.done) {
        return const UpdateInstallResult(
          ok: true,
          message: 'Installer opened. Tap Install / Update to replace this TripBro build.',
        );
      }
      if (opened.type == ResultType.noAppToOpen || opened.type == ResultType.permissionDenied) {
        // Fall back to browser only if installer cannot start.
        await openLatest(apkUrl: apkUrl);
        return UpdateInstallResult(
          ok: false,
          message: 'Allow “Install unknown apps” for TripBro in Settings, then try Update again. (${opened.message})',
        );
      }
      return UpdateInstallResult(ok: false, message: opened.message);
    } catch (e) {
      return UpdateInstallResult(ok: false, message: 'Update failed: $e');
    }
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

class UpdateInstallResult {
  final bool ok;
  final String message;
  const UpdateInstallResult({required this.ok, required this.message});
}
