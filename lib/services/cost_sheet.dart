import 'dart:math';

import '../data/catalog.dart';
import '../models/models.dart';

/// Rough cost estimate for a trip. All numbers are indicative, never a quote.
class CostSheet {
  final double distanceKm;
  final int transit; // round trip, whole group
  final int stay;
  final int spots;
  final int food;
  final int rental;
  final int groupSize;

  const CostSheet({
    required this.distanceKm,
    required this.transit,
    required this.stay,
    required this.spots,
    required this.food,
    required this.rental,
    required this.groupSize,
  });

  int get total => transit + stay + spots + food + rental;
  int get perPerson => (total / max(1, groupSize)).ceil();

  static CostSheet of(TripPlan plan) {
    final dest = Catalog.destinationByName(plan.to);
    final from = Catalog.cityByName(plan.from);
    final to = dest?.city ?? Catalog.cityByName(plan.to);
    final km = (from != null && to != null) ? City.roadKm(from, to) : 0.0;
    final g = max(1, plan.groupSize);

    // Transit (round trip)
    double oneWay;
    var shared = false;
    switch (plan.mode) {
      case TravelMode.train:
        oneWay = km * 0.75;
        break;
      case TravelMode.bus:
        oneWay = km * 1.4;
        break;
      case TravelMode.flight:
        // Cap long-haul estimates so international budget trips stay realistic.
        oneWay = max(3500.0, min(28000.0, 2200 + km * 1.6));
        break;
      case TravelMode.selfDrive:
        // Fuel at ~14 km/l and Rs 105/l, plus ~Rs 0.5/km toll. One vehicle for everyone.
        oneWay = km / 14 * 105 + km * 0.5;
        shared = true;
        break;
    }
    final transit = (oneWay * 2 * (shared ? 1 : g)).round();

    // Stay: one room per two people. Bro Impact volunteer gigs cover lodging.
    var stay = 0;
    final volunteerCoversStay = plan.volunteerGigId != null;
    if (!volunteerCoversStay && dest != null && plan.stayId != null) {
      final s = dest.stays.where((x) => x.id == plan.stayId);
      if (s.isNotEmpty) stay = s.first.pricePerNight * plan.nights * (g / 2).ceil();
    }

    // Spot entry fees (per person)
    var spotFees = 0;
    if (dest != null) {
      for (final sp in dest.spots.where((x) => plan.spotIds.contains(x.id))) {
        spotFees += (sp.fee ?? 0) * g;
      }
    }

    // Food: sum of the day's picks per person per day.
    var food = 0;
    if (dest != null) {
      final perDay = dest.food.fold<int>(0, (a, f) => a + f.approxCost);
      food = perDay * plan.days * g;
    }

    // Rental: one vehicle, per day.
    var rental = 0;
    if (dest != null && plan.rentalName != null) {
      final r = dest.rentals.where((x) => x.name == plan.rentalName);
      if (r.isNotEmpty) rental = r.first.daily * plan.days;
    }

    return CostSheet(
      distanceKm: km,
      transit: transit,
      stay: stay,
      spots: spotFees,
      food: food,
      rental: rental,
      groupSize: g,
    );
  }
}
