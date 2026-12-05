import '../data/catalog.dart';
import '../models/models.dart';

/// One day in a trip plan.
class DayPlan {
  final int dayNumber;
  final DateTime date;
  final List<Spot> spots;
  final String note;

  const DayPlan({
    required this.dayNumber,
    required this.date,
    required this.spots,
    required this.note,
  });
}

/// Builds a simple day-wise itinerary from the selected spots.
class Itinerary {
  static List<DayPlan> of(TripPlan plan) {
    final dest = Catalog.destinationByName(plan.to);
    final selected = dest?.spots.where((s) => plan.spotIds.contains(s.id)).toList() ?? <Spot>[];
    final days = plan.days;
    final plans = <DayPlan>[];

    if (days <= 0) return plans;

    // Spread spots across days in selection order (first picked = earlier in trip).
    final buckets = List.generate(days, (_) => <Spot>[]);
    for (var i = 0; i < selected.length; i++) {
      buckets[i % days].add(selected[i]);
    }

    for (var i = 0; i < days; i++) {
      final date = DateTime(plan.start.year, plan.start.month, plan.start.day).add(Duration(days: i));
      final spots = buckets[i];
      String note;
      if (i == 0) {
        note = spots.isEmpty
            ? 'Arrive in ${plan.to} and settle into your stay.'
            : 'Arrive, check in, then explore: ${spots.map((s) => s.name).join(', ')}.';
      } else if (i == days - 1) {
        note = spots.isEmpty
            ? 'Morning free time, then head back to ${plan.from}.'
            : 'Visit ${spots.map((s) => s.name).join(', ')}, then return to ${plan.from}.';
      } else {
        note = spots.isEmpty
            ? 'Free day — cafés, markets, or a rest at your stay.'
            : 'Focus day: ${spots.map((s) => s.name).join(', ')}.';
      }
      plans.add(DayPlan(dayNumber: i + 1, date: date, spots: spots, note: note));
    }
    return plans;
  }
}
