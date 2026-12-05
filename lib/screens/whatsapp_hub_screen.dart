import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../data/community.dart';
import '../services/deep_links.dart';
import '../services/whatsapp_sync.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

/// WhatsApp actions always built from live Hive-backed AppState.
class WhatsAppHubScreen extends StatelessWidget {
  const WhatsAppHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final trips = app.trips.where((t) => t.status != 'past').toList();
    final opens = Community.openTrips.take(3).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('WhatsApp Sync')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('Everything here pulls from your app data in real time.', style: TextStyle(color: Brand.muted)),
        const SizedBox(height: 12),
        SectionCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Live sync status', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Brand.ink)),
            const SizedBox(height: 8),
            Text('Profile: ${app.profile.name.isEmpty ? '—' : app.profile.name}'),
            Text('Trips: ${app.trips.length} · Wishlist stays: ${app.savedStayIds.length}'),
            Text('Join requests: ${app.requestedJoinCodes.length} · BroBot chats: ${app.chat.length}'),
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: () => DeepLinks.open(context, WhatsAppSync.openMessage(WhatsAppSync.syncDigest(app))),
              icon: const Icon(Icons.sync),
              label: const Text('Send sync digest on WhatsApp'),
            ),
          ]),
        ),
        const SizedBox(height: 16),
        const Text('Your trips', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Brand.ink)),
        const SizedBox(height: 8),
        if (trips.isEmpty)
          const SectionCard(child: Text('No active trips — plan one and WhatsApp share will unlock automatically.'))
        else
          for (final t in trips)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SectionCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t.title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                  Text('${t.scope.emoji} ${t.scope.label}${t.shareUrl == null ? '' : ' · ${t.shareUrl}'}',
                      style: const TextStyle(color: Brand.muted)),
                  const SizedBox(height: 10),
                  FilledButton(
                    onPressed: () => DeepLinks.open(context, WhatsAppSync.openMessage(WhatsAppSync.broShare(t))),
                    child: const Text('Bro Share on WhatsApp'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () => DeepLinks.open(context, WhatsAppSync.openMessage(WhatsAppSync.dayPlan(t))),
                    child: const Text('Send day-wise plan'),
                  ),
                ]),
              ),
            ),
        const SizedBox(height: 8),
        const Text('Open stranger trips', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Brand.ink)),
        const SizedBox(height: 8),
        for (final o in opens)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: SectionCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(o.title, style: const TextStyle(fontWeight: FontWeight.w800)),
                SelectableText(o.shareUrl, style: const TextStyle(color: Brand.teal, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () => DeepLinks.open(context, WhatsAppSync.openMessage(WhatsAppSync.openTripInvite(o))),
                  child: const Text('Share join URL on WhatsApp'),
                ),
              ]),
            ),
          ),
        const SizedBox(height: 8),
        SectionCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('SOS WhatsApp', style: TextStyle(fontWeight: FontWeight.w900, color: Brand.ink)),
            const SizedBox(height: 6),
            const Text('Uses your saved SOS contact when available.', style: TextStyle(color: Brand.muted)),
            const SizedBox(height: 10),
            FilledButton.tonal(
              onPressed: () {
                final phone = app.profile.emergencyPhone.isEmpty ? null : '91${app.profile.emergencyPhone}';
                DeepLinks.open(context, WhatsAppSync.openMessage(WhatsAppSync.sos(app.profile), phone: phone));
              },
              child: const Text('Message SOS contact'),
            ),
          ]),
        ),
      ]),
    );
  }
}
