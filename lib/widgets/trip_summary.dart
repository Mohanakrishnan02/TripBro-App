import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../core/theme.dart';
import '../data/catalog.dart';
import '../models/models.dart';
import '../data/community.dart';
import '../services/cost_sheet.dart';
import '../services/deep_links.dart';
import '../services/india_intel.dart';
import '../services/itinerary.dart';
import 'common.dart';

/// Full trip overview: itinerary, permits, cost sheet and Bro Share.
class TripSummary extends StatelessWidget {
  final TripPlan plan;
  final ValueChanged<int>? onGroupSizeChanged;
  const TripSummary({super.key, required this.plan, this.onGroupSizeChanged});

  @override
  Widget build(BuildContext context) {
    final dest = Catalog.destinationByName(plan.to);
    final cost = CostSheet.of(plan);
    final days = Itinerary.of(plan);
    final df = DateFormat('d MMM');
    final spots = dest?.spots.where((s) => plan.spotIds.contains(s.id)).toList() ?? [];
    final stay = dest?.stays.where((s) => s.id == plan.stayId).firstOrNull;
    final rental = dest?.rentals.where((r) => r.name == plan.rentalName).firstOrNull;
    final trainNote = IndiaIntel.trainWindowNote(plan);
    final gig = Community.volunteers.where((g) => g.id == plan.volunteerGigId).firstOrNull;
    final overBudget = plan.budgetCap != null && cost.total > plan.budgetCap!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(plan.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Brand.ink)),
            const SizedBox(height: 4),
            Text('${df.format(plan.start)} – ${df.format(plan.end)} · ${plan.days} days · ${plan.mode.emoji} ${plan.mode.label}',
                style: const TextStyle(color: Brand.muted)),
            const SizedBox(height: 12),
            _line(Icons.place_outlined, spots.isEmpty ? 'No spots selected' : spots.map((s) => s.name).join(' → ')),
            _line(
              Icons.hotel_outlined,
              gig != null
                  ? 'Bro Impact · ${gig.host} (stay covered)'
                  : stay == null
                      ? 'No stay selected'
                      : '${stay.type.emoji} ${stay.name} · ${rupees(stay.pricePerNight)}/night',
            ),
            _line(Icons.two_wheeler_outlined,
                rental == null ? 'Public transport / autos' : '${rental.name} · ${rupees(rental.daily)}/day'),
            _line(Icons.public, '${plan.scope.emoji} ${plan.scope.label}'),
            if (plan.lookingForBuddies) _line(Icons.groups_outlined, 'Open to Bro Circle travel buddies'),
            if (plan.openToStrangers && plan.shareUrl != null)
              _line(Icons.link, 'Stranger trip · ${plan.openSeats} seats · ${plan.shareUrl}'),
            if (plan.budgetCap != null) _line(Icons.savings_outlined, 'Budget cap ${rupees(plan.budgetCap!)}'),
          ]),
        ),
        if (overBudget) ...[
          const SizedBox(height: 12),
          WarnBox('Estimate ${rupees(cost.total)} is over your ${rupees(plan.budgetCap!)} cap — trim stays, switch to Bro Impact, or raise the cap.'),
        ],
        if (trainNote != null) ...[const SizedBox(height: 12), WarnBox(trainNote, icon: Icons.train_outlined, color: Brand.teal)],
        const SizedBox(height: 12),
        SectionCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Day-wise plan', style: TextStyle(fontWeight: FontWeight.w800, color: Brand.ink)),
            const SizedBox(height: 8),
            for (final day in days) ...[
              Text('Day ${day.dayNumber} · ${df.format(day.date)}',
                  style: const TextStyle(fontWeight: FontWeight.w800, color: Brand.coral)),
              const SizedBox(height: 4),
              Text(day.note, style: const TextStyle(height: 1.35)),
              if (day.spots.isNotEmpty) ...[
                const SizedBox(height: 4),
                for (final s in day.spots)
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 2),
                    child: Text('• ${s.name} (${s.feeLabel})${s.groundRule != null ? ' — ${s.groundRule}' : ''}'),
                  ),
              ],
              if (day != days.last) const SizedBox(height: 12),
            ],
          ]),
        ),
        if (dest != null && dest.permits.isNotEmpty) ...[
          const SizedBox(height: 12),
          SectionCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Permits & gate rules', style: TextStyle(fontWeight: FontWeight.w800, color: Brand.ink)),
              const SizedBox(height: 8),
              for (final p in dest.permits)
                Padding(padding: const EdgeInsets.only(bottom: 6), child: Text('• $p', style: const TextStyle(height: 1.35))),
            ]),
          ),
        ],
        if (dest != null && dest.packing.isNotEmpty) ...[
          const SizedBox(height: 12),
          SectionCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Packing list', style: TextStyle(fontWeight: FontWeight.w800, color: Brand.ink)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [for (final item in dest.packing) Pill(item)],
              ),
            ]),
          ),
        ],
        const SizedBox(height: 12),
        SectionCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Cost estimate', style: TextStyle(fontWeight: FontWeight.w800, color: Brand.ink)),
            const SizedBox(height: 8),
            _cost('Transit (round trip)', cost.transit),
            _cost('Stay', cost.stay),
            _cost('Entry fees', cost.spots),
            _cost('Food', cost.food),
            _cost('Local rental', cost.rental),
            const Divider(height: 24),
            _cost('Total', cost.total, bold: true),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Brand.coral.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(16)),
              child: Row(children: [
                const Text('🤝', style: TextStyle(fontSize: 24)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Bro Share', style: TextStyle(fontWeight: FontWeight.w800, color: Brand.ink)),
                    Text('${rupees(cost.perPerson)} per person · ${plan.groupSize} traveller(s)',
                        style: const TextStyle(color: Brand.ink)),
                  ]),
                ),
                if (onGroupSizeChanged != null) ...[
                  IconButton(
                    onPressed: plan.groupSize > 1 ? () => onGroupSizeChanged!(plan.groupSize - 1) : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  IconButton(
                    onPressed: plan.groupSize < 20 ? () => onGroupSizeChanged!(plan.groupSize + 1) : null,
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ]),
            ),
            const SizedBox(height: 8),
            const Text('Estimates only — confirm real prices on the booking site.',
                style: TextStyle(color: Brand.mutedLight, fontSize: 12)),
          ]),
        ),
      ],
    );
  }

  Widget _line(IconData icon, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 18, color: Brand.teal),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ]),
      );

  Widget _cost(String label, int value, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(label, style: TextStyle(fontWeight: bold ? FontWeight.w900 : FontWeight.w500, color: Brand.ink)),
          Text(rupees(value), style: TextStyle(fontWeight: bold ? FontWeight.w900 : FontWeight.w700, color: Brand.ink)),
        ]),
      );
}

/// Share / export actions for a confirmed trip.
class TripActions extends StatelessWidget {
  final TripPlan plan;
  final VoidCallback onPdf;
  const TripActions({super.key, required this.plan, required this.onPdf});

  @override
  Widget build(BuildContext context) {
    final cost = CostSheet.of(plan);
    final text = '🚌 ${plan.from} → ${plan.to} (${DateFormat('d MMM').format(plan.start)} – ${DateFormat('d MMM').format(plan.end)})\n'
        'Total ~${rupees(cost.total)} · ${rupees(cost.perPerson)} per person for ${plan.groupSize}.\n'
        'Planned with TripBro — Tickets, Stays & Trails, Sorted by Bro.';
    final join = plan.shareUrl;
    final openText = join == null
        ? text
        : '$text\n\n🤝 Open stranger trip — ${plan.openSeats} seats left\nJoin: $join';
    return Column(children: [
      FilledButton.icon(onPressed: onPdf, icon: const Icon(Icons.picture_as_pdf_outlined), label: const Text('Itinerary PDF — share')),
      const SizedBox(height: 10),
      OutlinedButton.icon(
        onPressed: () => DeepLinks.open(context, DeepLinks.whatsapp(openText)),
        icon: const Icon(Icons.chat_outlined),
        label: Text(join != null ? 'Share join URL on WhatsApp' : 'Send Bro Share on WhatsApp'),
      ),
      if (join != null) ...[
        const SizedBox(height: 10),
        SelectableText(join, style: const TextStyle(color: Brand.teal, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        const Text('Post this URL anywhere — strangers can request a seat from Discover → Open trips.',
            style: TextStyle(color: Brand.muted, fontSize: 12)),
      ],
    ]);
  }
}
