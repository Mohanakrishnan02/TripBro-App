import 'package:flutter_test/flutter_test.dart';
import 'package:tripbro/data/catalog.dart';
import 'package:tripbro/data/community.dart';
import 'package:tripbro/models/models.dart';
import 'package:tripbro/services/bro_bot.dart';
import 'package:tripbro/services/cost_sheet.dart';
import 'package:tripbro/services/itinerary.dart';
import 'package:tripbro/services/deep_links.dart';
import 'package:tripbro/services/whatsapp_sync.dart';
import 'package:tripbro/widgets/common.dart';

void main() {
  test('rupees uses Indian digit grouping', () {
    expect(rupees(999), '₹999');
    expect(rupees(1500), '₹1,500');
    expect(rupees(123456), '₹1,23,456');
    expect(rupees(1234567), '₹12,34,567');
  });

  test('every catalog stay only references real spots', () {
    for (final d in Catalog.destinations) {
      final ids = d.spots.map((s) => s.id).toSet();
      for (final s in d.stays) {
        expect(ids.containsAll(s.covers), true, reason: '${d.name} / ${s.name}');
      }
    }
  });

  test('Bro Share divides the total across the group', () {
    final ooty = Catalog.destinationByName('Ooty')!;
    final plan = TripPlan(
      id: 't',
      from: 'Chennai',
      to: 'Ooty',
      start: DateTime(2027, 1, 10),
      end: DateTime(2027, 1, 13),
      mode: TravelMode.bus,
      spotIds: [ooty.spots.first.id],
      stayId: ooty.stays.first.id,
      groupSize: 3,
    );
    final cost = CostSheet.of(plan);
    expect(cost.total, greaterThan(0));
    expect(cost.perPerson, (cost.total / 3).ceil());
  });

  test('trip status follows confirmation and dates', () {
    final past = TripPlan(id: 'p', from: 'Chennai', to: 'Goa', start: DateTime(2020, 1, 1), end: DateTime(2020, 1, 3), mode: TravelMode.train, confirmed: true);
    final draft = TripPlan(id: 'd', from: 'Chennai', to: 'Goa', start: DateTime(2099, 1, 1), end: DateTime(2099, 1, 3), mode: TravelMode.train);
    expect(past.status, 'past');
    expect(draft.status, 'draft');
  });

  test('itinerary spreads spots across days', () {
    final ooty = Catalog.destinationByName('Ooty')!;
    final plan = TripPlan(
      id: 'i',
      from: 'Chennai',
      to: 'Ooty',
      start: DateTime(2027, 2, 1),
      end: DateTime(2027, 2, 3),
      mode: TravelMode.bus,
      spotIds: ooty.spots.take(3).map((s) => s.id).toList(),
      stayId: ooty.stays.first.id,
    );
    final days = Itinerary.of(plan);
    expect(days.length, 3);
    expect(days.expand((d) => d.spots).length, 3);
    expect(days.first.dayNumber, 1);
  });

  test('volunteer gig zeroes stay cost', () {
    final ooty = Catalog.destinationByName('Ooty')!;
    final gig = Community.volunteersFor('Ooty').first;
    final paid = TripPlan(
      id: 'paid',
      from: 'Chennai',
      to: 'Ooty',
      start: DateTime(2027, 3, 1),
      end: DateTime(2027, 3, 4),
      mode: TravelMode.bus,
      stayId: ooty.stays.first.id,
      groupSize: 1,
    );
    final impact = TripPlan(
      id: 'impact',
      from: 'Chennai',
      to: 'Ooty',
      start: DateTime(2027, 3, 1),
      end: DateTime(2027, 3, 4),
      mode: TravelMode.bus,
      volunteerGigId: gig.id,
      groupSize: 1,
    );
    expect(CostSheet.of(paid).stay, greaterThan(0));
    expect(CostSheet.of(impact).stay, 0);
  });

  test('catalog stays expose hostelbird-style metadata', () {
    final hostels = Catalog.destinations.expand((d) => d.stays).where((s) => s.type == StayType.hostel);
    expect(hostels, isNotEmpty);
    expect(hostels.every((s) => s.amenities.isNotEmpty), true);
  });

  test('catalog covers India and international scopes', () {
    expect(Catalog.byScope(TripScope.india), isNotEmpty);
    expect(Catalog.byScope(TripScope.international), isNotEmpty);
    expect(Catalog.destinationByName('Bangkok')?.isInternational, true);
  });

  test('open trip join codes parse from URLs', () {
    final post = Community.openTripByCode('https://tripbro.app/join/OOTY4');
    expect(post?.code, 'OOTY4');
    expect(post?.shareUrl, contains('/join/OOTY4'));
  });

  test('BroBot syncs budget answers to the active trip', () {
    final plan = TripPlan(
      id: 'b',
      from: 'Chennai',
      to: 'Ooty',
      start: DateTime(2027, 4, 1),
      end: DateTime(2027, 4, 3),
      mode: TravelMode.bus,
      stayId: Catalog.destinationByName('Ooty')!.stays.first.id,
      groupSize: 2,
      budgetCap: 50000,
    );
    final reply = BroBot.reply(userText: 'what is my budget?', profile: UserProfile(name: 'Mohan'), trips: [plan]);
    expect(reply.fromBot, true);
    expect(reply.text.toLowerCase(), contains('ooty'));
    expect(reply.text, contains('Bro Share'));
  });

  test('WhatsApp sync message includes join URL when open', () {
    final plan = TripPlan(
      id: 'w',
      from: 'Delhi',
      to: 'Manali',
      start: DateTime(2027, 5, 1),
      end: DateTime(2027, 5, 4),
      mode: TravelMode.bus,
      openToStrangers: true,
      joinCode: 'MANALI',
      openSeats: 2,
    );
    expect(WhatsAppSync.broShare(plan), contains('tripbro.app/join/MANALI'));
  });

  test('WhatsApp phone normalization handles IN numbers', () {
    expect(DeepLinks.normalizeWhatsAppPhone('9876543210'), '919876543210');
    expect(DeepLinks.normalizeWhatsAppPhone('+91 98765 43210'), '919876543210');
    expect(DeepLinks.normalizeWhatsAppPhone('919876543210'), '919876543210');
    expect(DeepLinks.normalizeWhatsAppPhone(''), isNull);
    expect(DeepLinks.whatsapp('hi', phone: '9876543210').toString(), contains('wa.me/919876543210'));
  });

  test('flight estimates stay capped for long-haul international', () {
    final plan = TripPlan(
      id: 'f',
      from: 'Chennai',
      to: 'Dubai',
      start: DateTime(2027, 6, 1),
      end: DateTime(2027, 6, 4),
      mode: TravelMode.flight,
      stayId: Catalog.destinationByName('Dubai')!.stays.first.id,
      groupSize: 1,
    );
    final cost = CostSheet.of(plan);
    expect(cost.transit, lessThanOrEqualTo(56000)); // 28k one-way × 2
    expect(cost.transit, greaterThan(0));
    expect(cost.food, greaterThan(0));
  });
}
