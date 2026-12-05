import '../data/catalog.dart';
import '../data/community.dart';
import '../models/models.dart';
import 'cost_sheet.dart';
import 'india_intel.dart';
import 'itinerary.dart';

class ChatMessage {
  final String id;
  final bool fromBot;
  final String text;
  final DateTime at;
  final List<String> suggestions;

  ChatMessage({
    required this.id,
    required this.fromBot,
    required this.text,
    DateTime? at,
    this.suggestions = const [],
  }) : at = at ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'fromBot': fromBot,
        'text': text,
        'at': at.toIso8601String(),
        'suggestions': suggestions,
      };

  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
        id: j['id'] as String,
        fromBot: j['fromBot'] as bool,
        text: j['text'] as String,
        at: DateTime.parse(j['at'] as String),
        suggestions: ((j['suggestions'] as List?) ?? const []).cast<String>(),
      );
}

/// Offline BroBot — travel AI synced to the user's saved trips & catalog.
/// Real LLM / WhatsApp Business API plug in when the TripBro backend is live.
class BroBot {
  static String greeting(UserProfile profile, List<TripPlan> trips) {
    final name = profile.name.isEmpty ? 'Bro' : profile.name.split(' ').first;
    final active = trips.where((t) => t.status != 'past').toList();
    if (active.isEmpty) {
      return 'Hey $name 👋 I\'m BroBot — for budget & solo travellers. Ask about cheap trips, hostels, Bro Circle buddies, Bro Impact, or open join links. Plan a trip and I\'ll sync live.';
    }
    final t = active.first;
    return 'Hey $name 👋 Synced to your ${t.title} trip (${t.days} days). Ask about cost, packing, buddies, WhatsApp share, or open seats.';
  }

  static ChatMessage reply({
    required String userText,
    required UserProfile profile,
    required List<TripPlan> trips,
  }) {
    final q = userText.toLowerCase().trim();
    final trip = _bestTrip(trips, q);
    final dest = trip == null ? null : Catalog.destinationByName(trip.to);

    String text;
    var tips = <String>['Budget tip', 'Packing list', 'Share on WhatsApp', 'Open trips'];

    if (_has(q, ['hi', 'hello', 'hey', 'namaste'])) {
      text = greeting(profile, trips);
    } else if (_has(q, ['cost', 'budget', 'price', 'how much', '₹', 'rupee'])) {
      if (trip == null) {
        text = 'No active trip yet. Start in Plan, set a budget cap, and I\'ll break down Bro Share for you.';
        tips = ['Plan a trip', 'Budget tip', 'Hostels'];
      } else {
        final c = CostSheet.of(trip);
        final cap = trip.budgetCap;
        final over = cap != null && c.total > cap;
        text = 'Synced estimate for ${trip.title}:\n'
            '• Total ~₹${c.total} (${trip.groupSize} travellers)\n'
            '• Bro Share ~₹${c.perPerson}/person\n'
            '• Stay ₹${c.stay} · Food ₹${c.food} · Transit ₹${c.transit}\n'
            '${cap == null ? 'Tip: set a budget cap in Plan → Details.' : over ? '⚠️ Over your ₹$cap cap — try Bro Impact or a hostel filter.' : '✅ Inside your ₹$cap cap.'}';
        tips = ['Packing list', 'Bro Impact', 'Share on WhatsApp'];
      }
    } else if (_has(q, ['pack', 'packing', 'what to bring', 'bag'])) {
      if (dest == null) {
        text = 'Pick a destination in Plan and I\'ll sync the packing list. Rain jacket + ID is a safe start for hill stations.';
      } else {
        text = 'Packing for ${dest.name}:\n${dest.packing.map((p) => '• $p').join('\n')}';
      }
      tips = ['Permits', 'Budget tip', 'Day plan'];
    } else if (_has(q, ['permit', 'epass', 'visa', 'passport'])) {
      if (dest == null) {
        text = 'India hill stations often need e-passes; international trips need passport/visa checks. Plan a destination and I\'ll list the rules.';
      } else if (dest.isInternational) {
        text = '${dest.name} (${dest.country}) notes:\n${dest.permits.map((p) => '• $p').join('\n')}\nAlways re-check official visa pages before you fly.';
      } else {
        text = '${dest.name} permits & gate rules:\n${dest.permits.map((p) => '• $p').join('\n')}';
      }
      tips = ['Flights', 'Packing list', 'Budget tip'];
    } else if (_has(q, ['hostel', 'stay', 'hotel', 'where to stay'])) {
      if (dest == null) {
        text = 'In Plan → Stay, filter Hostel / Homestay / Free cancellation (Hostelbird-style). Heart stays to sync them into Saved.';
      } else {
        final hostels = dest.stays.where((s) => s.type == StayType.hostel).toList();
        text = hostels.isEmpty
            ? 'No hostels listed for ${dest.name} yet — try lodge/homestay filters or Bro Impact skill-for-stay.'
            : 'Hostel picks in ${dest.name}:\n${hostels.map((s) => '• ${s.name} · ₹${s.pricePerNight}/night · ★${s.rating}').join('\n')}';
      }
      tips = ['Bro Impact', 'Budget tip', 'Open trips'];
    } else if (_has(q, ['volunteer', 'impact', 'skill', 'free stay'])) {
      final gigs = Community.volunteersFor(trip?.to);
      text = gigs.isEmpty
          ? 'Bro Impact gigs trade skills for stay (Volunteer Yatra–style). Open Discover → Impact.'
          : 'Bro Impact near ${trip?.to ?? 'you'}:\n${gigs.take(3).map((g) => '• ${g.host} — ${g.skill} (${g.saveHint})').join('\n')}';
      tips = ['Hostels', 'Budget tip', 'Open trips'];
    } else if (_has(q, ['buddy', 'stranger', 'join', 'open trip', 'url', 'link'])) {
      final opens = Community.openTripsFor(destination: trip?.to);
      text = 'Stranger trips use a public join URL like https://tripbro.app/join/CODE.\n'
          'Publish from Plan → “Open as stranger trip”, then share on WhatsApp.\n'
          '${opens.isEmpty ? 'Browse Discover → Open trips for seats right now.' : 'Nearby open seats:\n${opens.take(3).map((o) => '• ${o.title} — ${o.shareUrl} (${o.seatsLeft} seats)').join('\n')}'}';
      tips = ['Share on WhatsApp', 'Safety tips', 'Budget tip'];
    } else if (_has(q, ['whatsapp', 'share', 'send', 'wa'])) {
      text = trip == null
          ? 'Plan a trip first. Then use Me → WhatsApp Sync or Trips → Share to send Bro Share + join URL. Everything pulls from your saved Hive data.'
          : 'Your ${trip.title} is synced. Open WhatsApp Sync to send:\n'
              '• Bro Share cost split\n'
              '• Day-wise plan blurb\n'
              '${trip.shareUrl == null ? '• Turn on stranger trip to add a join URL' : '• Join URL ${trip.shareUrl}'}';
      tips = ['Open trips', 'Budget tip', 'Safety tips'];
    } else if (_has(q, ['day', 'itinerary', 'plan', 'schedule'])) {
      if (trip == null) {
        text = 'No trip synced. Build one in Plan and I\'ll spell out day-wise stops.';
      } else {
        final days = Itinerary.of(trip);
        text = 'Day-wise for ${trip.title}:\n${days.map((d) => 'Day ${d.dayNumber}: ${d.note}').join('\n')}';
      }
      tips = ['Packing list', 'Budget tip', 'Share on WhatsApp'];
    } else if (_has(q, ['safe', 'safety', 'sos', 'emergency', 'scam'])) {
      text = 'Safety sync:\n'
          '${IndiaIntel.emergency.map((e) => '• ${e.label}: ${e.number}').join('\n')}\n'
          'For stranger trips: meet in public, never send money, use Discover join requests only. SOS contact lives under Me.';
      tips = ['Open trips', 'Share on WhatsApp', 'Budget tip'];
    } else if (_has(q, ['international', 'abroad', 'thailand', 'nepal', 'dubai', 'sri lanka', 'foreign'])) {
      final intl = Catalog.byScope(TripScope.international);
      text = 'International budget picks from India:\n${intl.map((d) => '• ${d.name}, ${d.country} — ${d.tagline}').join('\n')}\n'
          'Switch Plan → 🌏 International. I\'ll sync visa notes for the destination you pick.';
      tips = ['Visa tips', 'Budget tip', 'Hostels'];
    } else if (_has(q, ['flight', 'train', 'bus', 'ticket'])) {
      text = trip == null
          ? 'In Plan → Tickets I open IRCTC / redBus / Google Flights with your route filled. International defaults to flights.'
          : 'For ${trip.from} → ${trip.to} you chose ${trip.mode.label}. '
              '${trip.scope == TripScope.international ? 'Use Google Flights from the Tickets step and re-check visa rules.' : IndiaIntel.trainWindowNote(trip) ?? 'Bus/train links are on the Tickets step.'}';
      tips = ['Budget tip', 'Day plan', 'Share on WhatsApp'];
    } else {
      text = 'I sync to your TripBro data offline. Try asking about budget, packing, permits, hostels, Bro Impact, stranger-trip URLs, or WhatsApp share'
          '${trip == null ? '.' : ' for ${trip.title}.'}';
      tips = ['Budget tip', 'Open trips', 'Share on WhatsApp', 'Safety tips'];
    }

    return ChatMessage(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      fromBot: true,
      text: text,
      suggestions: tips,
    );
  }

  static TripPlan? _bestTrip(List<TripPlan> trips, String q) {
    if (trips.isEmpty) return null;
    for (final t in trips) {
      if (q.contains(t.to.toLowerCase()) || q.contains(t.from.toLowerCase())) return t;
    }
    final live = trips.where((t) => t.status != 'past').toList();
    return live.isNotEmpty ? live.first : trips.first;
  }

  static bool _has(String q, List<String> keys) => keys.any((k) => q.contains(k));
}
