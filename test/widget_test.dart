import 'package:flutter_test/flutter_test.dart';
import 'package:tripbro/data/catalog.dart';
import 'package:tripbro/models/models.dart';
import 'package:tripbro/services/cost_sheet.dart';
import 'package:tripbro/services/itinerary.dart';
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
}
