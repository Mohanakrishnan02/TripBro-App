import 'package:intl/intl.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import 'cost_sheet.dart';
import 'deep_links.dart';
import 'itinerary.dart';

/// Builds WhatsApp payloads from live AppState so chat always mirrors the app.
class WhatsAppSync {
  static final _df = DateFormat('d MMM');

  static String broShare(TripPlan trip) {
    final cost = CostSheet.of(trip);
    final buf = StringBuffer()
      ..writeln('🚌 TripBro Bro Share')
      ..writeln('${trip.from} → ${trip.to}')
      ..writeln('${_df.format(trip.start)} – ${_df.format(trip.end)} · ${trip.days} days')
      ..writeln('${trip.scope.emoji} ${trip.scope.label} · ${trip.mode.emoji} ${trip.mode.label}')
      ..writeln('Total ~₹${cost.total} · ₹${cost.perPerson}/person × ${trip.groupSize}')
      ..writeln();
    if (trip.shareUrl != null) {
      buf.writeln('🔗 Join stranger trip (${trip.openSeats} seats): ${trip.shareUrl}');
    }
    buf.writeln('Planned with TripBro — Tickets, Stays & Trails, Sorted by Bro.');
    return buf.toString();
  }

  static String dayPlan(TripPlan trip) {
    final days = Itinerary.of(trip);
    final buf = StringBuffer()
      ..writeln('📅 ${trip.title} day-wise (TripBro)')
      ..writeln();
    for (final d in days) {
      buf.writeln('Day ${d.dayNumber} (${_df.format(d.date)}): ${d.note}');
    }
    if (trip.shareUrl != null) buf.writeln('\nJoin: ${trip.shareUrl}');
    return buf.toString();
  }

  static String openTripInvite(OpenTripPost post) {
    return '🤝 TripBro open stranger trip\n'
        '${post.title} · Host ${post.hostName}\n'
        '${_df.format(post.start)} – ${_df.format(post.end)}\n'
        '~₹${post.budgetPerPerson}/person · ${post.seatsLeft} seats left\n'
        '${post.blurb}\n\n'
        'Request a seat: ${post.shareUrl}\n'
        'Or paste the link in TripBro → Discover → Open trips.';
  }

  static String sos(UserProfile profile) {
    final who = profile.emergencyName.isEmpty ? 'my emergency contact' : profile.emergencyName;
    return '🆘 TripBro SOS\n'
        'I need help — please call me${profile.phone.isEmpty ? '' : ' on +91 ${profile.phone}'}.\n'
        'This ping is for $who.\n'
        'If it\'s an emergency, dial 112.';
  }

  static String buddyWave({required String buddyName, required String goingTo, required String window}) {
    return 'Hey $buddyName! Saw you on TripBro Bro Circle heading to $goingTo ($window). '
        'Want to compare plans or share a hostel? — sent from TripBro';
  }

  static String syncDigest(AppState app) {
    final trips = app.trips.where((t) => t.status != 'past').toList();
    final buf = StringBuffer()
      ..writeln('🔄 TripBro sync digest')
      ..writeln('Traveller: ${app.profile.name.isEmpty ? 'Explorer' : app.profile.name}')
      ..writeln('Saved stays: ${app.savedStayIds.length} · spots: ${app.savedSpotIds.length} · impact: ${app.savedVolunteerIds.length}')
      ..writeln('Join requests: ${app.requestedJoinCodes.length}')
      ..writeln('Active trips: ${trips.length}');
    for (final t in trips.take(3)) {
      buf.writeln('• ${t.title}${t.shareUrl == null ? '' : ' → ${t.shareUrl}'}');
    }
    buf.writeln('\nOpen TripBro to keep planning. WhatsApp messages always pull from this live data.');
    return buf.toString();
  }

  static Uri openMessage(String text, {String? phone}) => DeepLinks.whatsapp(text, phone: phone);
}
