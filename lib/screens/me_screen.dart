import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../models/models.dart';
import '../services/auth_service.dart';
import '../services/deep_links.dart';
import '../services/india_intel.dart';
import '../services/update_service.dart';
import '../state/app_state.dart';
import '../widgets/bro_bot_mark.dart';
import '../widgets/common.dart';
import 'bro_bot_screen.dart';
import 'whatsapp_hub_screen.dart';

class MeScreen extends StatelessWidget {
  const MeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final p = app.profile;
    final contact = p.email.isNotEmpty
        ? p.email
        : (p.phone.isEmpty ? 'No contact added' : '+91 ${p.phone}');
    return Scaffold(
      appBar: AppBar(title: const Text('Me')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        SectionCard(
          child: Row(children: [
            _avatar(p),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(p.name.isEmpty ? 'Explorer' : p.name, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Brand.ink)),
                Text(contact, style: const TextStyle(color: Brand.muted)),
                if (p.email.isNotEmpty && p.phone.isNotEmpty)
                  Text('+91 ${p.phone}', style: const TextStyle(color: Brand.muted, fontSize: 12)),
                const SizedBox(height: 4),
                Wrap(spacing: 6, runSpacing: 4, children: [
                  const Pill('Budget trips', color: Brand.coral),
                  Pill(p.travelStyle == 'solo' ? 'Solo traveller' : p.travelStyle, color: Brand.ink),
                  if (p.openToBuddies) const Pill('Bro Circle', color: Brand.teal),
                  if (p.homeCity.isNotEmpty) Pill(p.homeCity),
                ]),
              ]),
            ),
            IconButton(onPressed: () => _editProfile(context), icon: const Icon(Icons.edit_outlined)),
          ]),
        ),
        const SizedBox(height: 16),
        const Text('Assist & Sync', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Brand.ink)),
        const SizedBox(height: 8),
        SectionCard(
          padding: EdgeInsets.zero,
          child: Column(children: [
            ListTile(
              leading: const BroBotMark(size: 40),
              title: const Text('BroBot AI chat', style: TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text('Synced answers from your ${app.trips.length} trips · ${app.chat.length} messages saved'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const BroBotScreen())),
            ),
            const Divider(height: 1),
            ListTile(
              leading: CircleAvatar(backgroundColor: Brand.teal.withValues(alpha: 0.15), child: const Icon(Icons.chat, color: Brand.teal)),
              title: const Text('WhatsApp Sync', style: TextStyle(fontWeight: FontWeight.w800)),
              subtitle: const Text('Bro Share, day plan, join URLs & SOS from live app data'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const WhatsAppHubScreen())),
            ),
          ]),
        ),
        const SizedBox(height: 16),
        const Text('Emergency & Safety Hub', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Brand.ink)),
        const SizedBox(height: 8),
        for (final e in IndiaIntel.emergency)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: SectionCard(
              padding: EdgeInsets.zero,
              child: ListTile(
                leading: CircleAvatar(backgroundColor: Brand.danger.withValues(alpha: 0.1), child: const Icon(Icons.call, color: Brand.danger)),
                title: Text('${e.label} · ${e.number}', style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text(e.hint),
                onTap: () => DeepLinks.open(context, DeepLinks.tel(e.number)),
              ),
            ),
          ),
        SectionCard(
          padding: EdgeInsets.zero,
          child: ListTile(
            leading: CircleAvatar(backgroundColor: Brand.teal.withValues(alpha: 0.12), child: const Icon(Icons.person_pin_circle_outlined, color: Brand.teal)),
            title: Text(p.emergencyPhone.isEmpty ? 'Add your SOS contact' : 'SOS: ${p.emergencyName} · ${p.emergencyPhone}', style: const TextStyle(fontWeight: FontWeight.w800)),
            subtitle: const Text('Tap to call. Long-press to share a WhatsApp location request.'),
            onTap: () => p.emergencyPhone.isEmpty ? _editProfile(context) : DeepLinks.open(context, DeepLinks.tel(p.emergencyPhone)),
            onLongPress: p.emergencyPhone.isEmpty
                ? null
                : () => DeepLinks.open(
                      context,
                      DeepLinks.whatsapp(
                        '🆘 I need help. Please call me. (Sent from TripBro)',
                        phone: p.emergencyPhone,
                      ),
                    ),
          ),
        ),
        const SizedBox(height: 16),
        const Text('Settings', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Brand.ink)),
        const SizedBox(height: 8),
        SectionCard(
          padding: EdgeInsets.zero,
          child: Column(children: [
            ListTile(
              leading: const Icon(Icons.translate),
              title: const Text('Language'),
              subtitle: Text('${p.language} (full translation coming soon)'),
              onTap: () async {
                final v = await showModalBottomSheet<String>(
                  context: context,
                  showDragHandle: true,
                  builder: (_) => SafeArea(
                    child: ListView(shrinkWrap: true, children: [
                      for (final l in IndiaIntel.languages) ListTile(title: Text(l), onTap: () => Navigator.pop(context, l)),
                    ]),
                  ),
                );
                if (v != null) {
                  p.language = v;
                  await app.saveProfile(p);
                }
              },
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.system_update_alt),
              title: const Text('Check for updates'),
              subtitle: const Text('Download the latest TripBro APK from GitHub Releases'),
              onTap: () => _checkUpdates(context),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Log out'),
              onTap: () async {
                await context.read<AuthService>().signOut();
                await app.signOut();
              },
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.delete_forever, color: Brand.danger),
              title: const Text('Clear local data & log out', style: TextStyle(color: Brand.danger)),
              onTap: () => _confirmDelete(context, app),
            ),
          ]),
        ),
        const SizedBox(height: 24),
        const Center(child: BrandMark(size: 88, elevated: true)),
        const SizedBox(height: 12),
        const Center(child: Wordmark(size: 24, showEyebrow: true)),
        const SizedBox(height: 4),
        const Center(child: Text(Brand.tagline, style: TextStyle(color: Brand.muted, fontSize: 12))),
      ]),
    );
  }

  Widget _avatar(UserProfile p) {
    if (p.photoUrl.isNotEmpty) {
      return CircleAvatar(
        radius: 28,
        backgroundColor: Brand.ink,
        backgroundImage: NetworkImage(p.photoUrl),
      );
    }
    final initial = p.name.trim().isEmpty ? '?' : p.name.trim()[0].toUpperCase();
    return CircleAvatar(
      radius: 28,
      backgroundColor: Brand.ink,
      child: Text(initial, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 22)),
    );
  }

  Future<void> _checkUpdates(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(const SnackBar(content: Text('Checking for updates…')));
    final result = await UpdateService.check();
    if (!context.mounted) return;
    messenger.hideCurrentSnackBar();
    await showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(result.hasUpdate ? 'Update available' : 'You’re up to date'),
        content: Text('${result.message}\n\nInstalled: ${result.current}${result.hasUpdate ? '\nLatest: ${result.latest}' : ''}'),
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
            TextButton(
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

  Future<void> _confirmDelete(BuildContext context, AppState app) async {
    final auth = context.read<AuthService>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Clear local data & log out?'),
        content: const Text(
          'This removes your profile and saved trips from this phone and signs you out. Your Firebase login can still sign back in.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Clear', style: TextStyle(color: Brand.danger))),
        ],
      ),
    );
    if (ok == true) {
      await auth.signOut();
      await app.deleteLocalData();
    }
  }

  Future<void> _editProfile(BuildContext context) async {
    final app = context.read<AppState>();
    final p = app.profile;
    final name = TextEditingController(text: p.name);
    final phone = TextEditingController(text: p.phone);
    final eName = TextEditingController(text: p.emergencyName);
    final ePhone = TextEditingController(text: p.emergencyPhone);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (c) => Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.of(c).viewInsets.bottom + 16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: name, decoration: const InputDecoration(labelText: 'Your name')),
          const SizedBox(height: 12),
          if (p.email.isNotEmpty)
            InputDecorator(
              decoration: const InputDecoration(labelText: 'Email (from Google / Firebase)'),
              child: Text(p.email),
            ),
          if (p.email.isNotEmpty) const SizedBox(height: 12),
          TextField(
            controller: phone,
            keyboardType: TextInputType.phone,
            maxLength: 10,
            decoration: const InputDecoration(labelText: 'Your mobile (optional)', prefixText: '+91 '),
          ),
          const SizedBox(height: 12),
          TextField(controller: eName, decoration: const InputDecoration(labelText: 'SOS contact name')),
          const SizedBox(height: 12),
          TextField(
            controller: ePhone,
            keyboardType: TextInputType.phone,
            maxLength: 10,
            decoration: const InputDecoration(labelText: 'SOS contact mobile (10 digits)', prefixText: '+91 '),
          ),
          FilledButton(
            onPressed: () async {
              final auth = context.read<AuthService>();
              p.name = name.text.trim();
              p.phone = phone.text.trim();
              p.emergencyName = eName.text.trim();
              p.emergencyPhone = ePhone.text.trim();
              await app.saveProfile(p);
              try {
                await auth.updateDisplayName(p.name);
              } catch (_) {}
              if (c.mounted) Navigator.pop(c);
            },
            child: const Text('Save'),
          ),
        ]),
      ),
    );
    name.dispose();
    phone.dispose();
    eName.dispose();
    ePhone.dispose();
  }
}
