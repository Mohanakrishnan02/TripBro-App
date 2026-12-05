import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../services/update_service.dart';

/// Top-of-app banner when a newer APK is on GitHub Releases.
class UpdateBanner extends StatelessWidget {
  final UpdateCheckResult result;
  final VoidCallback onDismiss;
  final VoidCallback onUpdate;

  const UpdateBanner({
    super.key,
    required this.result,
    required this.onDismiss,
    required this.onUpdate,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Brand.ink,
      elevation: 2,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
          child: Row(children: [
            const Icon(Icons.system_update_alt, color: Brand.coral),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  'Update available · v${result.latest}',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14),
                ),
                Text(
                  'You have v${result.current}. Tap Update — downloads inside TripBro.',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ]),
            ),
            TextButton(
              onPressed: onUpdate,
              style: TextButton.styleFrom(
                foregroundColor: Brand.coral,
                textStyle: const TextStyle(fontWeight: FontWeight.w900),
              ),
              child: const Text('UPDATE'),
            ),
            IconButton(
              onPressed: onDismiss,
              icon: const Icon(Icons.close, color: Colors.white70, size: 20),
              tooltip: 'Dismiss',
            ),
          ]),
        ),
      ),
    );
  }
}

/// Download APK in-app with progress, then open the system installer.
Future<void> startInAppUpdate(BuildContext context, UpdateCheckResult result) async {
  final url = result.apkUrl;
  if (url == null || url.isEmpty) {
    await UpdateService.openLatest();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No direct APK link — opened Releases page.')),
      );
    }
    return;
  }

  final progress = ValueNotifier<double>(0);
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => PopScope(
      canPop: false,
      child: AlertDialog(
        title: const Text('Updating TripBro'),
        content: ValueListenableBuilder<double>(
          valueListenable: progress,
          builder: (_, p, _) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(p < 1 ? 'Downloading v${result.latest}…' : 'Opening installer…'),
              const SizedBox(height: 14),
              LinearProgressIndicator(value: p <= 0 ? null : p, color: Brand.coral, minHeight: 6),
              const SizedBox(height: 8),
              Text('${(p * 100).clamp(0, 100).toStringAsFixed(0)}%', style: const TextStyle(color: Brand.muted)),
              const SizedBox(height: 8),
              const Text(
                'Android will ask to install. Choose Update / Install — same TripBro app, not a new one.',
                style: TextStyle(fontSize: 12, color: Brand.muted, height: 1.35),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  final install = await UpdateService.downloadAndInstall(
    url,
    onProgress: (p) => progress.value = p,
  );

  if (context.mounted) {
    Navigator.of(context, rootNavigator: true).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(install.message),
        duration: const Duration(seconds: 5),
        action: install.ok
            ? null
            : SnackBarAction(
                label: 'Browser',
                onPressed: () => UpdateService.openLatest(apkUrl: url),
              ),
      ),
    );
  }
  progress.dispose();
}

/// Always-visible result sheet from Me → Check for updates.
Future<void> showUpdateResultDialog(BuildContext context, UpdateCheckResult result) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (c) => AlertDialog(
      title: Row(children: [
        Icon(
          result.hasUpdate ? Icons.system_update_alt : Icons.check_circle_outline,
          color: result.hasUpdate ? Brand.coral : Brand.teal,
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(result.hasUpdate ? 'Update available' : 'Update status')),
      ]),
      content: Text(
        '${result.message}\n\nInstalled: ${result.current}'
        '${result.currentBuild.isNotEmpty ? '+${result.currentBuild}' : ''}'
        '${result.hasUpdate ? '\nLatest: ${result.latest}' : ''}',
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: const Text('Close')),
        if (result.hasUpdate)
          FilledButton(
            onPressed: () async {
              Navigator.pop(c);
              await startInAppUpdate(context, result);
            },
            child: const Text('Download & update'),
          )
        else
          FilledButton.tonal(
            onPressed: () async {
              Navigator.pop(c);
              await UpdateService.openLatest();
            },
            child: const Text('Open releases'),
          ),
      ],
    ),
  );
}

Future<UpdateCheckResult> runUpdateCheckWithLoader(BuildContext context) async {
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const AlertDialog(
      content: Row(children: [
        SizedBox(width: 28, height: 28, child: CircularProgressIndicator(strokeWidth: 3)),
        SizedBox(width: 16),
        Expanded(child: Text('Checking for updates…')),
      ]),
    ),
  );
  final result = await UpdateService.check();
  if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
  return result;
}
