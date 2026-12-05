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
                  'You have v${result.current}. Tap Update to download.',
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
              await UpdateService.openLatest(apkUrl: result.apkUrl);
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
