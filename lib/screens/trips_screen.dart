import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'plan_screen.dart';

class TripsScreen extends StatefulWidget {
  const TripsScreen({super.key});

  @override
  State<TripsScreen> createState() => _TripsScreenState();
}

class _TripsScreenState extends State<TripsScreen> {
  String filter = 'ongoing';

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final list = app.byStatus(filter)..sort((a, b) => a.start.compareTo(b.start));
    return Scaffold(
      appBar: AppBar(title: const Text('My Trips')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'draft', label: Text('Drafts (${app.byStatus('draft').length})')),
              ButtonSegment(value: 'ongoing', label: Text('Upcoming (${app.byStatus('ongoing').length})')),
              ButtonSegment(value: 'past', label: Text('Past (${app.byStatus('past').length})')),
            ],
            selected: {filter},
            onSelectionChanged: (s) => setState(() => filter = s.first),
            showSelectedIcon: false,
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Text('🧳', style: TextStyle(fontSize: 56)),
                    const SizedBox(height: 8),
                    Text('No ${filter == 'ongoing' ? 'upcoming' : filter} trips', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
                    const Text('Plan one from the Plan tab.', style: TextStyle(color: Brand.muted)),
                  ]),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (_, i) => _TripTile(trip: list[i]),
                ),
        ),
      ]),
    );
  }
}

class _TripTile extends StatelessWidget {
  final TripPlan trip;
  const _TripTile({required this.trip});

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('d MMM');
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => TripDetailScreen(tripId: trip.id))),
      child: SectionCard(
        child: Row(children: [
          Text(trip.mode.emoji, style: const TextStyle(fontSize: 32)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(trip.title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: Brand.ink)),
              Text('${df.format(trip.start)} – ${df.format(trip.end)} · ${trip.groupSize} traveller(s)', style: const TextStyle(color: Brand.muted)),
              if (trip.alreadyBooked) const Padding(padding: EdgeInsets.only(top: 6), child: Pill('Tickets booked')),
            ]),
          ),
          const Icon(Icons.chevron_right, color: Brand.mutedLight),
        ]),
      ),
    );
  }
}
