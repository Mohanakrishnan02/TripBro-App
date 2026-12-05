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

  Future<void> _open(BuildContext context, String text, {String? phone}) async {
    final uri = WhatsAppSync.openMessage(text, phone: phone);
    await DeepLinks.open(context, uri);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final trips = app.trips.where((t) => t.status != 'past').toList();
    final opens = [
      ...app.trips.where((t) => t.shareUrl != null && t.status != 'past').map(
            (t) => (
              title: t.title,
              url: t.shareUrl!,
              invite: WhatsAppSync.broShare(t),
            ),
          ),
      ...Community.openTrips.take(3).map(
            (o) => (
              title: o.title,
              url: o.shareUrl,
              invite: WhatsAppSync.openTripInvite(o),
            ),
          ),
    ];
    final sosPhone = DeepLinks.normalizeWhatsAppPhone(app.profile.emergencyPhone);

    return Scaffold(
      appBar: AppBar(title: const Text('WhatsApp Sync')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const WarnBox(
          'Opens WhatsApp with a ready message from your live TripBro data. WhatsApp must be installed on this phone.',
          icon: Icons.chat,
          color: Brand.teal,
        ),
        const SizedBox(height: 12),
        SectionCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Live sync status', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Brand.ink)),
            const SizedBox(height: 8),
            Text('Profile: ${app.profile.name.isEmpty ? '—' : app.profile.name}'),
            Text(
              app.profile.phone.isEmpty
                  ? (app.profile.email.isEmpty ? 'Contact: —' : 'Email: ${app.profile.email}')
                  : 'Phone: +91 ${app.profile.phone}',
            ),
            Text('Trips: ${app.trips.length} · Wishlist stays: ${app.savedStayIds.length}'),
            Text('Join requests: ${app.requestedJoinCodes.length} · BroBot chats: ${app.chat.length}'),
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: () => _open(context, WhatsAppSync.syncDigest(app)),
              icon: const Icon(Icons.sync),
              label: const Text('Send sync digest on WhatsApp'),
            ),
          ]),
        ),
        const SizedBox(height: 16),
        const Text('Your trips', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Brand.ink)),
        const SizedBox(height: 8),
        if (trips.isEmpty)
          const SectionCard(
            child: Text(
              'No active trips yet. Go to Plan, save a trip, then come back — Bro Share and day-plan buttons unlock here.',
            ),
          )
        else
          for (final t in trips)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SectionCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t.title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                  Text(
                    '${t.scope.emoji} ${t.scope.label}${t.shareUrl == null ? '' : ' · ${t.shareUrl}'}',
                    style: const TextStyle(color: Brand.muted),
                  ),
                  const SizedBox(height: 10),
                  FilledButton(
                    onPressed: () => _open(context, WhatsAppSync.broShare(t)),
                    child: const Text('Bro Share on WhatsApp'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () => _open(context, WhatsAppSync.dayPlan(t)),
                    child: const Text('Send day-wise plan'),
                  ),
                  if (t.shareUrl != null) ...[
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => _open(
                        context,
                        'Join my TripBro stranger trip ${t.title}: ${t.shareUrl}',
                      ),
                      icon: const Icon(Icons.link),
                      label: const Text('Share join URL'),
                    ),
                  ],
                ]),
              ),
            ),
        const SizedBox(height: 8),
        const Text('Open stranger trips', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Brand.ink)),
        const SizedBox(height: 8),
        if (opens.isEmpty)
          const SectionCard(child: Text('No open-trip links yet. Publish one from Plan → Open as stranger trip.'))
        else
          for (final o in opens)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SectionCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(o.title, style: const TextStyle(fontWeight: FontWeight.w800)),
                  SelectableText(o.url, style: const TextStyle(color: Brand.teal, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () => _open(context, o.invite),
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
            Text(
              sosPhone == null
                  ? 'Add a 10-digit SOS contact in Me → edit profile first. Until then this opens WhatsApp so you can pick anyone.'
                  : 'Will open WhatsApp chat with +$sosPhone.',
              style: const TextStyle(color: Brand.muted),
            ),
            const SizedBox(height: 10),
            FilledButton.tonal(
              onPressed: () => _open(
                context,
                WhatsAppSync.sos(app.profile),
                phone: app.profile.emergencyPhone,
              ),
              child: Text(sosPhone == null ? 'Compose SOS on WhatsApp' : 'Message SOS contact'),
            ),
          ]),
        ),
      ]),
    );
  }
}
