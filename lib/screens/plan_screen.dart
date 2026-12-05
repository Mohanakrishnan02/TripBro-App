import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../data/catalog.dart';
import '../models/models.dart';
import '../services/deep_links.dart';
import '../services/india_intel.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/trip_summary.dart';
import '../services/pdf_service.dart';

/// Plan tab: Details → Transit → Spots → Stays → Food → Rentals → Summary.
class PlanScreen extends StatefulWidget {
  final TripPlan? resume;
  final VoidCallback? onConfirmed;
  const PlanScreen({super.key, this.resume, this.onConfirmed});

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  static const _titles = ['Trip details', 'Tickets', 'Spots', 'Stay', 'Food', 'Getting around', 'Summary'];

  int step = 0;
  String? from;
  String? to;
  DateTimeRange? range;
  TravelMode mode = TravelMode.train;
  int group = 1;
  final spotIds = <String>[];
  String? stayId;
  String? rentalName; // null = none
  bool rentalAnswered = false;
  bool booked = false;
  final pnr = TextEditingController();
  String? draftId;

  Destination? get dest => to == null ? null : Catalog.destinationByName(to!);

  @override
  void initState() {
    super.initState();
    final r = widget.resume;
    if (r != null) {
      draftId = r.id;
      from = r.from;
      to = r.to;
      range = DateTimeRange(start: r.start, end: r.end);
      mode = r.mode;
      group = r.groupSize;
      spotIds.addAll(r.spotIds);
      stayId = r.stayId;
      rentalName = r.rentalName;
      rentalAnswered = r.rentalName != null || r.stayId != null;
      booked = r.alreadyBooked;
      pnr.text = r.pnr ?? '';
      step = r.stayId != null ? 5 : (r.spotIds.isNotEmpty ? 3 : 1);
    }
  }

  @override
  void dispose() {
    pnr.dispose();
    super.dispose();
  }

  bool get detailsValid => from != null && to != null && range != null && from != to;

  TripPlan buildPlan({bool confirmed = false}) {
    draftId ??= DateTime.now().microsecondsSinceEpoch.toString();
    return TripPlan(
      id: draftId!,
      from: from!,
      to: to!,
      start: range!.start,
      end: range!.end,
      mode: mode,
      spotIds: List.of(spotIds),
      stayId: stayId,
      rentalName: rentalName,
      groupSize: group,
      confirmed: confirmed,
      alreadyBooked: booked,
      pnr: pnr.text.trim().isEmpty ? null : pnr.text.trim(),
    );
  }

  /// Persist the in-progress plan so a phone call / app switch never loses it.
  Future<void> autosave() async {
    if (!detailsValid) return;
    await context.read<AppState>().upsertTrip(buildPlan());
  }

  String? validateStep() {
    switch (step) {
      case 0:
        if (!detailsValid) return from == to && from != null ? 'From and To must be different' : 'Pick From, To and your dates';
        return null;
      case 2:
        return spotIds.isEmpty ? 'Select at least one spot' : null;
      case 3:
        return stayId == null ? 'Choose a stay' : null;
      case 5:
        return rentalAnswered ? null : 'Tell us if you need a bike/car';
      default:
        return null;
    }
  }

  Future<void> next() async {
    final err = validateStep();
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    await autosave();
    if (!mounted) return;
    if (step < _titles.length - 1) setState(() => step++);
  }

  Future<void> confirm() async {
    final app = context.read<AppState>();
    await app.upsertTrip(buildPlan(confirmed: true));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Trip confirmed and saved offline ✅')));
    widget.onConfirmed?.call();
    if (widget.resume != null) {
      if (Navigator.of(context).canPop()) Navigator.of(context).pop();
      return;
    }
    setState(() {
      step = 0;
      from = null;
      to = null;
      range = null;
      spotIds.clear();
      stayId = null;
      rentalName = null;
      rentalAnswered = false;
      booked = false;
      pnr.clear();
      draftId = null;
      group = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isSummary = step == _titles.length - 1;
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[step]),
        leading: step > 0 ? IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => setState(() => step--)) : null,
        automaticallyImplyLeading: false,
        actions: [Padding(padding: const EdgeInsets.only(right: 16), child: Center(child: Text('${step + 1}/${_titles.length}', style: const TextStyle(color: Brand.muted))))],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(value: (step + 1) / _titles.length, minHeight: 4, color: Brand.coral, backgroundColor: Brand.border),
        ),
      ),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: ListView(padding: const EdgeInsets.all(16), children: [_stepBody()]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: isSummary
                ? FilledButton(onPressed: confirm, child: const Text('Confirm & save trip'))
                : FilledButton(onPressed: next, child: Text(step == 0 ? 'Find tickets & places' : 'Next')),
          ),
        ]),
      ),
    );
  }

  Widget _stepBody() {
    switch (step) {
      case 0:
        return _details();
      case 1:
        return _tickets();
      case 2:
        return _spots();
      case 3:
        return _stays();
      case 4:
        return _food();
      case 5:
        return _rentals();
      default:
        return _summary();
    }
  }

  // ---- Step 0 -------------------------------------------------------------
  Widget _details() {
    final df = DateFormat('d MMM yyyy');
    final fromOptions = Catalog.origins.map((c) => c.name).toList();
    final toOptions = Catalog.destinations.map((d) => d.name).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Where are you off to? 🇮🇳', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Brand.ink)),
      const SizedBox(height: 4),
      const Text('Domestic trips only — we sort the rest.', style: TextStyle(color: Brand.muted)),
      const SizedBox(height: 16),
      _pickerField('From', from, Icons.trip_origin, () async {
        final v = await _pickOne('From', [...fromOptions, ...toOptions.where((t) => !fromOptions.contains(t))]);
        if (v != null) setState(() => from = v);
      }),
      const SizedBox(height: 12),
      _pickerField('To', to, Icons.place, () async {
        final v = await _pickOne('To', toOptions);
        if (v != null) {
          setState(() {
            if (to != v) {
              spotIds.clear();
              stayId = null;
              rentalName = null;
              rentalAnswered = false;
            }
            to = v;
          });
        }
      }),
      const SizedBox(height: 12),
      _pickerField('Dates', range == null ? null : '${df.format(range!.start)} – ${df.format(range!.end)}', Icons.date_range, () async {
        final now = DateTime.now();
        final r = await showDateRangePicker(
          context: context,
          firstDate: DateTime(now.year, now.month, now.day),
          lastDate: now.add(const Duration(days: 365)),
          initialDateRange: range,
        );
        if (r != null) setState(() => range = r);
      }),
      const SizedBox(height: 20),
      const Text('How are you travelling?', style: TextStyle(fontWeight: FontWeight.w800, color: Brand.ink)),
      const SizedBox(height: 8),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final m in TravelMode.values)
          ChoiceChip(
            label: Text('${m.emoji} ${m.label}'),
            selected: mode == m,
            onSelected: (_) => setState(() => mode = m),
            selectedColor: Brand.ink,
            labelStyle: TextStyle(color: mode == m ? Colors.white : Brand.ink, fontWeight: FontWeight.w700),
            checkmarkColor: Colors.white,
            backgroundColor: Colors.white,
            side: const BorderSide(color: Brand.ink),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
          ),
      ]),
      const SizedBox(height: 20),
      Row(children: [
        const Expanded(child: Text('Travellers', style: TextStyle(fontWeight: FontWeight.w800, color: Brand.ink))),
        IconButton(onPressed: group > 1 ? () => setState(() => group--) : null, icon: const Icon(Icons.remove_circle_outline)),
        Text('$group', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        IconButton(onPressed: group < 20 ? () => setState(() => group++) : null, icon: const Icon(Icons.add_circle_outline)),
      ]),
    ]);
  }

  Widget _pickerField(String label, String? value, IconData icon, VoidCallback onTap) => InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: InputDecorator(
          decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon, color: Brand.coral)),
          child: Text(value ?? 'Select', style: TextStyle(color: value == null ? Brand.mutedLight : Brand.ink, fontWeight: FontWeight.w600)),
        ),
      );

  Future<String?> _pickOne(String title, List<String> options) => showModalBottomSheet<String>(
        context: context,
        showDragHandle: true,
        builder: (_) => SafeArea(
          child: ListView(shrinkWrap: true, children: [
            Padding(padding: const EdgeInsets.all(16), child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
            for (final o in options) ListTile(title: Text(o), onTap: () => Navigator.pop(context, o)),
          ]),
        ),
      );

  // ---- Step 1 -------------------------------------------------------------
  Widget _tickets() {
    final f = from!, t = to!, d = range!.start;
    final note = IndiaIntel.trainWindowNote(buildPlan());
    final destCity = Catalog.cityByName(t);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('$f → $t · ${DateFormat('EEE, d MMM').format(d)}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Brand.ink)),
      const SizedBox(height: 4),
      const Text('TripBro doesn\'t book for you — pick any option below and we\'ll open it pre-filled.', style: TextStyle(color: Brand.muted)),
      const SizedBox(height: 16),
      if (note != null) ...[WarnBox(note, icon: Icons.schedule, color: Brand.teal), const SizedBox(height: 12)],
      if (mode == TravelMode.train && destCity?.stationCode == null)
        const Padding(padding: EdgeInsets.only(bottom: 12), child: WarnBox('This destination has no rail head — take a train to the nearest city, then a bus/cab.')),
      if (mode == TravelMode.train) ...[
        _linkTile('ConfirmTkt — trains', 'Live availability for $f → $t', Icons.train, DeepLinks.confirmTkt(f, t, d)),
        _linkTile('IRCTC', 'Official booking', Icons.confirmation_number_outlined, DeepLinks.irctc()),
      ],
      if (mode == TravelMode.bus || mode == TravelMode.train)
        _linkTile('redBus — buses', 'Overnight and day buses', Icons.directions_bus, DeepLinks.redBus(f, t, d)),
      if (mode == TravelMode.flight) _linkTile('Flights', 'Compare fares on Google Flights', Icons.flight, DeepLinks.flights(f, t, d)),
      if (mode == TravelMode.selfDrive) ...[
        _linkTile('Route on Google Maps', 'Check the road and tolls', Icons.map_outlined, DeepLinks.mapsRoute(f, t)),
        if (dest?.permits.isNotEmpty ?? false) ...[
          const SizedBox(height: 8),
          for (final p in dest!.permits) Padding(padding: const EdgeInsets.only(bottom: 8), child: WarnBox(p)),
        ],
      ],
      const SizedBox(height: 12),
      SectionCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('I\'ve already booked my tickets', style: TextStyle(fontWeight: FontWeight.w700)),
            value: booked,
            activeThumbColor: Brand.coral,
            onChanged: (v) => setState(() => booked = v),
          ),
          if (booked)
            TextField(controller: pnr, decoration: const InputDecoration(labelText: 'PNR / booking reference (optional)')),
        ]),
      ),
    ]);
  }

  Widget _linkTile(String title, String sub, IconData icon, Uri uri) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: SectionCard(
          padding: EdgeInsets.zero,
          child: ListTile(
            leading: CircleAvatar(backgroundColor: Brand.coral.withValues(alpha: 0.12), child: Icon(icon, color: Brand.coral)),
            title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
            subtitle: Text(sub),
            trailing: const Icon(Icons.open_in_new, size: 18),
            onTap: () => DeepLinks.open(context, uri),
          ),
        ),
      );

  // ---- Step 2 -------------------------------------------------------------
  Widget _spots() {
    final d = dest!;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('${d.name} · ${d.tagline}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Brand.ink)),
      Text('Best season: ${d.bestSeason}', style: const TextStyle(color: Brand.muted)),
      const SizedBox(height: 12),
      for (final s in d.spots)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: SelectableCard(
            selected: spotIds.contains(s.id),
            onTap: () => setState(() => spotIds.contains(s.id) ? spotIds.remove(s.id) : spotIds.add(s.id)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(s.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
                Pill(s.feeLabel, color: s.fee == null ? Brand.teal : Brand.coral),
              ]),
              const SizedBox(height: 4),
              Text(s.blurb, style: const TextStyle(color: Brand.muted)),
              if (s.groundRule != null) ...[
                const SizedBox(height: 6),
                Text('ℹ️ ${s.groundRule}', style: const TextStyle(fontSize: 13)),
              ],
              if (spotIds.contains(s.id)) ...[
                const SizedBox(height: 6),
                Text('Stop #${spotIds.indexOf(s.id) + 1}', style: const TextStyle(color: Brand.coral, fontWeight: FontWeight.w800)),
              ],
            ]),
          ),
        ),
      if (d.permits.isNotEmpty) ...[
        const SizedBox(height: 4),
        for (final p in d.permits) Padding(padding: const EdgeInsets.only(bottom: 8), child: WarnBox(p)),
      ],
    ]);
  }

  // ---- Step 3 -------------------------------------------------------------
  Widget _stays() {
    final d = dest!;
    final sel = spotIds.toSet();
    final ranked = [...d.stays]..sort((a, b) {
        final ca = a.covers.intersection(sel).length;
        final cb = b.covers.intersection(sel).length;
        if (ca != cb) return cb.compareTo(ca);
        return a.pricePerNight.compareTo(b.pricePerNight);
      });
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Pick one base for the whole trip', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Brand.ink)),
      const Text('Ranked by how many of your spots are close, then cheapest first.', style: TextStyle(color: Brand.muted)),
      const SizedBox(height: 12),
      for (final s in ranked)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: SelectableCard(
            selected: stayId == s.id,
            onTap: () => setState(() => stayId = s.id),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              Text(s.area, style: const TextStyle(color: Brand.muted)),
              const SizedBox(height: 6),
              Wrap(spacing: 6, runSpacing: 6, children: [
                Pill('${rupees(s.pricePerNight)}/night', color: Brand.coral),
                Pill('★ ${s.rating}', color: Brand.ink),
                Pill('Covers ${s.covers.intersection(sel).length}/${sel.length} spots'),
              ]),
            ]),
          ),
        ),
      OutlinedButton.icon(
        onPressed: () => DeepLinks.open(context, DeepLinks.hotels(d.name, range!.start, range!.end)),
        icon: const Icon(Icons.search),
        label: Text('Search more stays in ${d.name}'),
      ),
    ]);
  }

  // ---- Step 4 -------------------------------------------------------------
  Widget _food() {
    final d = dest!;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Eat like a local', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Brand.ink)),
      const SizedBox(height: 12),
      for (final f in d.food)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: SectionCard(
            child: Row(children: [
              CircleAvatar(
                backgroundColor: Brand.teal.withValues(alpha: 0.12),
                child: Text(switch (f.meal) { 'Breakfast' => '🥞', 'Lunch' => '🍛', 'Snacks' => '🍵', _ => '🍽️' }),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${f.meal} · ${f.name}', style: const TextStyle(fontWeight: FontWeight.w800)),
                  Text(f.where, style: const TextStyle(color: Brand.muted)),
                ]),
              ),
              Text('~${rupees(f.approxCost)}', style: const TextStyle(fontWeight: FontWeight.w800)),
            ]),
          ),
        ),
      OutlinedButton.icon(
        onPressed: () => DeepLinks.open(context, DeepLinks.mapsSearch('restaurants in ${d.name}')),
        icon: const Icon(Icons.map_outlined),
        label: const Text('Find more on Google Maps'),
      ),
    ]);
  }

  // ---- Step 5 -------------------------------------------------------------
  Widget _rentals() {
    final d = dest!;
    final ranked = [...d.rentals]..sort((a, b) => b.rating.compareTo(a.rating));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Need a bike or car there?', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Brand.ink)),
      const SizedBox(height: 4),
      const Text('Town bus/auto first — rentals are optional.', style: TextStyle(color: Brand.muted)),
      const SizedBox(height: 12),
      SegmentedButton<bool>(
        segments: const [
          ButtonSegment(value: true, label: Text('Yes, rent'), icon: Icon(Icons.two_wheeler)),
          ButtonSegment(value: false, label: Text('No, public transport'), icon: Icon(Icons.directions_bus)),
        ],
        emptySelectionAllowed: true,
        selected: !rentalAnswered ? <bool>{} : {rentalName != null},
        onSelectionChanged: (s) => setState(() {
          if (s.isEmpty) return;
          rentalAnswered = true;
          if (s.first) {
            rentalName ??= ranked.first.name;
          } else {
            rentalName = null;
          }
        }),
      ),
      const SizedBox(height: 16),
      if (rentalAnswered && rentalName != null) ...[
        const Text('Top rated near your stay', style: TextStyle(fontWeight: FontWeight.w800, color: Brand.ink)),
        const SizedBox(height: 8),
        for (final r in ranked)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: SelectableCard(
              selected: rentalName == r.name,
              onTap: () => setState(() => rentalName = r.name),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${r.type == 'bike' ? '🛵' : '🚗'} ${r.name}', style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text('★ ${r.rating} (${r.reviews} reviews) · ${rupees(r.daily)}/day'),
              ]),
            ),
          ),
      ],
      if (rentalAnswered && rentalName == null)
        SectionCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Getting around by public transport', style: TextStyle(fontWeight: FontWeight.w800, color: Brand.ink)),
            const SizedBox(height: 6),
            Text(d.localTransit, style: const TextStyle(height: 1.4)),
          ]),
        ),
    ]);
  }

  // ---- Step 6 -------------------------------------------------------------
  Widget _summary() {
    final plan = buildPlan();
    return TripSummary(plan: plan, onGroupSizeChanged: (n) => setState(() => group = n));
  }
}

/// Opens a saved trip detail (view + share + PDF).
class TripDetailScreen extends StatelessWidget {
  final String tripId;
  const TripDetailScreen({super.key, required this.tripId});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final trip = app.trips.where((t) => t.id == tripId).firstOrNull;
    if (trip == null) return const Scaffold(body: Center(child: Text('Trip not found')));
    return Scaffold(
      appBar: AppBar(title: Text(trip.title), actions: [
        IconButton(
          icon: const Icon(Icons.delete_outline),
          onPressed: () async {
            final nav = Navigator.of(context);
            final ok = await showDialog<bool>(
              context: context,
              builder: (c) => AlertDialog(
                title: const Text('Delete this trip?'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
                  TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete')),
                ],
              ),
            );
            if (ok == true) {
              await app.deleteTrip(trip.id);
              nav.pop();
            }
          },
        ),
      ]),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        TripSummary(plan: trip, onGroupSizeChanged: (n) { trip.groupSize = n; app.upsertTrip(trip); }),
        const SizedBox(height: 16),
        if (trip.confirmed)
          TripActions(
            plan: trip,
            onPdf: () async {
              final messenger = ScaffoldMessenger.of(context);
              try {
                await PdfService.share(trip, travellerName: app.profile.name);
              } catch (e) {
                messenger.showSnackBar(SnackBar(content: Text('Could not create PDF: $e')));
              }
            },
          )
        else
          FilledButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => PlanScreen(resume: trip))),
            child: const Text('Continue planning'),
          ),
      ]),
    );
  }
}
