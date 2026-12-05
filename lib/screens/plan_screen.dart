import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../data/catalog.dart';
import '../data/community.dart';
import '../models/models.dart';
import '../services/deep_links.dart';
import '../services/india_intel.dart';
import '../services/pdf_service.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/trip_summary.dart';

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
  int? budgetCap;
  bool lookingForBuddies = true; // solo / community default
  String? volunteerGigId;
  StayType? stayTypeFilter;
  bool freeCancelOnly = false;
  TripScope scope = TripScope.india;
  bool openToStrangers = false;
  int openSeats = 2;
  String? joinCode;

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
      rentalAnswered = r.rentalName != null || r.stayId != null || r.volunteerGigId != null;
      booked = r.alreadyBooked;
      pnr.text = r.pnr ?? '';
      budgetCap = r.budgetCap;
      lookingForBuddies = r.lookingForBuddies;
      volunteerGigId = r.volunteerGigId;
      scope = r.scope;
      openToStrangers = r.openToStrangers;
      openSeats = r.openSeats == 0 ? 2 : r.openSeats;
      joinCode = r.joinCode;
      step = (r.stayId != null || r.volunteerGigId != null) ? 5 : (r.spotIds.isNotEmpty ? 3 : 1);
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final home = context.read<AppState>().profile.homeCity;
        if (from == null && home.isNotEmpty) setState(() => from = home);
      });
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
    if (openToStrangers) {
      joinCode ??=
          '${to!.replaceAll(RegExp(r'[^A-Za-z]'), '').toUpperCase().padRight(3, 'X').substring(0, 3)}'
          '${draftId!.hashCode.abs() % 900 + 100}';
    }
    return TripPlan(
      id: draftId!,
      from: from!,
      to: to!,
      start: range!.start,
      end: range!.end,
      mode: mode,
      spotIds: List.of(spotIds),
      stayId: volunteerGigId != null ? null : stayId,
      rentalName: rentalName,
      groupSize: group,
      confirmed: confirmed,
      alreadyBooked: booked,
      pnr: pnr.text.trim().isEmpty ? null : pnr.text.trim(),
      budgetCap: budgetCap,
      volunteerGigId: volunteerGigId,
      lookingForBuddies: lookingForBuddies || openToStrangers,
      scope: scope,
      openToStrangers: openToStrangers,
      joinCode: openToStrangers ? joinCode : null,
      openSeats: openToStrangers ? openSeats : 0,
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
        return (stayId == null && volunteerGigId == null) ? 'Choose a stay or a Bro Impact gig' : null;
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
    final plan = buildPlan(confirmed: true);
    await app.upsertTrip(plan);
    if (!mounted) return;
    final msg = plan.openToStrangers && plan.shareUrl != null
        ? 'Trip saved ✅ Share join URL: ${plan.shareUrl}'
        : 'Trip confirmed and saved offline ✅';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), duration: const Duration(seconds: 4)));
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
      budgetCap = null;
      lookingForBuddies = false;
      volunteerGigId = null;
      stayTypeFilter = null;
      freeCancelOnly = false;
      scope = TripScope.india;
      openToStrangers = false;
      openSeats = 2;
      joinCode = null;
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
    final home = context.watch<AppState>().profile.homeCity;
    final fromOptions = Catalog.origins.map((c) => c.name).toList();
    final scopedDests = Catalog.byScope(scope);
    final budgetFiltered = budgetCap == null
        ? scopedDests
        : scopedDests.where((d) => d.approxBudgetPerPerson <= budgetCap!).toList();
    final toOptions = (budgetFiltered.isEmpty ? scopedDests : budgetFiltered).map((d) => d.name).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Plan a budget trip', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Brand.ink)),
      const SizedBox(height: 4),
      const Text('For solo & budget backpackers — set spend first, then pick places that fit. Connect with Bro Circle when you’re ready.',
          style: TextStyle(color: Brand.muted)),
      const SizedBox(height: 16),
      const Text('What’s your max per person?', style: TextStyle(fontWeight: FontWeight.w800, color: Brand.ink)),
      const SizedBox(height: 4),
      const Text('Hostel + food + local travel estimate. We’ll highlight destinations that fit.',
          style: TextStyle(color: Brand.muted, fontSize: 13)),
      const SizedBox(height: 8),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final cap in [3000, 5000, 8000, 12000, 20000, 35000])
          ChoiceChip(
            label: Text(rupees(cap)),
            selected: budgetCap == cap,
            onSelected: (_) => setState(() {
              budgetCap = budgetCap == cap ? null : cap;
              if (to != null && budgetCap != null) {
                final d = Catalog.destinationByName(to!);
                if (d != null && d.approxBudgetPerPerson > budgetCap!) to = null;
              }
            }),
            selectedColor: Brand.coral,
            labelStyle: TextStyle(color: budgetCap == cap ? Colors.white : Brand.ink, fontWeight: FontWeight.w700),
            checkmarkColor: Colors.white,
          ),
      ]),
      if (budgetCap != null) ...[
        const SizedBox(height: 8),
        Text('${toOptions.length} destinations fit ~${rupees(budgetCap!)}/person',
            style: const TextStyle(color: Brand.teal, fontWeight: FontWeight.w700)),
      ],
      const SizedBox(height: 20),
      SegmentedButton<TripScope>(
        segments: [
          for (final s in TripScope.values) ButtonSegment(value: s, label: Text('${s.emoji} ${s.label}')),
        ],
        selected: {scope},
        onSelectionChanged: (v) => setState(() {
          scope = v.first;
          if (to != null && Catalog.destinationByName(to!)?.scope != scope) {
            to = null;
            spotIds.clear();
            stayId = null;
            volunteerGigId = null;
            rentalName = null;
            rentalAnswered = false;
          }
          if (scope == TripScope.international && mode != TravelMode.flight) mode = TravelMode.flight;
        }),
      ),
      const SizedBox(height: 16),
      _pickerField('From', from ?? (home.isEmpty ? null : home), Icons.my_location, () async {
        final options = [
          if (home.isNotEmpty) home,
          ...fromOptions.where((n) => n != home),
          ...Catalog.destinations.map((d) => d.name).where((t) => !fromOptions.contains(t) && t != home),
        ];
        final v = await _pickOne('From · starting city', options);
        if (v != null) setState(() => from = v);
      }),
      const SizedBox(height: 12),
      _pickerField('To', to, Icons.place, () async {
        final v = await _pickOne(budgetCap == null ? 'To · ${scope.label}' : 'To · under ${rupees(budgetCap!)}', toOptions);
        if (v != null) {
          setState(() {
            if (to != v) {
              spotIds.clear();
              stayId = null;
              rentalName = null;
              rentalAnswered = false;
              volunteerGigId = null;
            }
            to = v;
          });
        }
      }),
      if (to != null) ...[
        const SizedBox(height: 8),
        Text(
          '${Catalog.destinationByName(to!)?.suggestedDays ?? 3} days · ~${rupees(Catalog.destinationByName(to!)?.approxBudgetPerPerson ?? 0)}/person',
          style: const TextStyle(color: Brand.muted, fontWeight: FontWeight.w600),
        ),
      ],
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
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('I’m solo — find travel buddies', style: TextStyle(fontWeight: FontWeight.w700)),
        subtitle: const Text('Match with Bro Circle travellers going the same way (Discover)'),
        value: lookingForBuddies,
        activeThumbColor: Brand.coral,
        onChanged: (v) => setState(() => lookingForBuddies = v),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Open to community (share join URL)', style: TextStyle(fontWeight: FontWeight.w700)),
        subtitle: const Text('Post an open seat so other budget / solo travellers can request to join safely'),
        value: openToStrangers,
        activeThumbColor: Brand.coral,
        onChanged: (v) => setState(() {
          openToStrangers = v;
          if (v) lookingForBuddies = true;
        }),
      ),
      if (openToStrangers) ...[
        Row(children: [
          const Expanded(child: Text('Open seats', style: TextStyle(fontWeight: FontWeight.w800, color: Brand.ink))),
          IconButton(onPressed: openSeats > 1 ? () => setState(() => openSeats--) : null, icon: const Icon(Icons.remove_circle_outline)),
          Text('$openSeats', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          IconButton(onPressed: openSeats < 8 ? () => setState(() => openSeats++) : null, icon: const Icon(Icons.add_circle_outline)),
        ]),
        const WarnBox('Anyone with your TripBro join URL can request a seat. Meet in public, never send money to strangers.',
            icon: Icons.shield_outlined, color: Brand.teal),
      ],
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
      if (scope == TripScope.international) ...[
        const WarnBox('International leg — verify visa / passport rules before you pay. TripBro opens booking sites; it never books for you.',
            icon: Icons.public, color: Brand.teal),
        const SizedBox(height: 12),
      ],
      if (mode == TravelMode.train && destCity?.stationCode == null && scope == TripScope.india)
        const Padding(padding: EdgeInsets.only(bottom: 12), child: WarnBox('This destination has no rail head — take a train to the nearest city, then a bus/cab.')),
      if (mode == TravelMode.train && scope == TripScope.india) ...[
        _linkTile('ConfirmTkt — trains', 'Live availability for $f → $t', Icons.train, DeepLinks.confirmTkt(f, t, d)),
        _linkTile('IRCTC', 'Official booking', Icons.confirmation_number_outlined, DeepLinks.irctc()),
      ],
      if ((mode == TravelMode.bus || mode == TravelMode.train) && scope == TripScope.india)
        _linkTile('redBus — buses', 'Overnight and day buses', Icons.directions_bus, DeepLinks.redBus(f, t, d)),
      if (mode == TravelMode.flight || scope == TripScope.international)
        _linkTile('Flights', 'Compare fares on Google Flights', Icons.flight, DeepLinks.flights(f, t, d)),
      if (mode == TravelMode.selfDrive && scope == TripScope.india)
        _linkTile('Route on Google Maps', 'Check the road and tolls', Icons.map_outlined, DeepLinks.mapsRoute(f, t)),
      if (dest?.permits.isNotEmpty ?? false) ...[
        const SizedBox(height: 8),
        for (final p in dest!.permits) Padding(padding: const EdgeInsets.only(bottom: 8), child: WarnBox(p)),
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
    final app = context.watch<AppState>();
    final favorites = d.spots.where((s) => app.isSpotSaved(s.id)).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('${d.name} · spots nearby', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Brand.ink)),
      Text('${d.tagline} · Best season: ${d.bestSeason}', style: const TextStyle(color: Brand.muted)),
      const SizedBox(height: 8),
      const Text('Tap a card to add it to your itinerary. Use ♥ to save a favorite for later (Discover → Saved).',
          style: TextStyle(color: Brand.muted, fontSize: 13)),
      if (favorites.isNotEmpty) ...[
        const SizedBox(height: 14),
        const Text('Your favorites here', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: Brand.ink)),
        const SizedBox(height: 8),
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final s in favorites)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    avatar: const Icon(Icons.favorite, size: 16, color: Brand.coral),
                    label: Text(s.name),
                    selected: spotIds.contains(s.id),
                    onSelected: (_) => setState(() {
                      if (spotIds.contains(s.id)) {
                        spotIds.remove(s.id);
                      } else {
                        spotIds.add(s.id);
                      }
                    }),
                  ),
                ),
            ],
          ),
        ),
      ],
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
              const SizedBox(height: 8),
              Row(children: [
                TextButton.icon(
                  onPressed: () async {
                    final wasSaved = app.isSpotSaved(s.id);
                    await app.toggleSpotWishlist(s.id);
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(wasSaved ? 'Removed ${s.name} from favorites' : 'Saved ${s.name} to favorites'),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                  icon: Icon(
                    app.isSpotSaved(s.id) ? Icons.favorite : Icons.favorite_border,
                    color: Brand.coral,
                    size: 18,
                  ),
                  label: Text(
                    app.isSpotSaved(s.id) ? 'Favorited' : 'Favorite',
                    style: const TextStyle(color: Brand.coral, fontWeight: FontWeight.w700),
                  ),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                    foregroundColor: Brand.coral,
                  ),
                ),
                if (spotIds.contains(s.id)) ...[
                  const SizedBox(width: 8),
                  Text('Stop #${spotIds.indexOf(s.id) + 1}', style: const TextStyle(color: Brand.coral, fontWeight: FontWeight.w800)),
                ],
              ]),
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
    final app = context.watch<AppState>();
    final sel = spotIds.toSet();
    final gigs = Community.volunteersFor(d.name);
    var ranked = [...d.stays];
    if (stayTypeFilter != null) ranked = ranked.where((s) => s.type == stayTypeFilter).toList();
    if (freeCancelOnly) ranked = ranked.where((s) => s.freeCancellation).toList();
    ranked.sort((a, b) {
      final ca = a.covers.intersection(sel).length;
      final cb = b.covers.intersection(sel).length;
      if (ca != cb) return cb.compareTo(ca);
      return a.pricePerNight.compareTo(b.pricePerNight);
    });
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Pick one base for the whole trip', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Brand.ink)),
      const Text('Hostelbird / Booking.com–style filters: type, free cancel, vibes. Or pick a Bro Impact skill-for-stay.',
          style: TextStyle(color: Brand.muted)),
      const SizedBox(height: 12),
      SizedBox(
        height: 40,
        child: ListView(scrollDirection: Axis.horizontal, children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(label: const Text('All types'), selected: stayTypeFilter == null, onSelected: (_) => setState(() => stayTypeFilter = null)),
          ),
          for (final t in StayType.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text('${t.emoji} ${t.label}'),
                selected: stayTypeFilter == t,
                onSelected: (_) => setState(() => stayTypeFilter = stayTypeFilter == t ? null : t),
              ),
            ),
          FilterChip(
            label: const Text('Free cancellation'),
            selected: freeCancelOnly,
            onSelected: (v) => setState(() => freeCancelOnly = v),
          ),
        ]),
      ),
      const SizedBox(height: 12),
      if (gigs.isNotEmpty) ...[
        const Text('Bro Impact (skill for stay)', style: TextStyle(fontWeight: FontWeight.w800, color: Brand.ink)),
        const SizedBox(height: 8),
        for (final g in gigs)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: SelectableCard(
              selected: volunteerGigId == g.id,
              onTap: () => setState(() {
                volunteerGigId = g.id;
                stayId = null;
              }),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(g.host, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                Text('${g.skill} · ${g.durationLabel}', style: const TextStyle(color: Brand.muted)),
                const SizedBox(height: 6),
                Wrap(spacing: 6, runSpacing: 6, children: [
                  Pill(g.saveHint, color: Brand.teal),
                  if (g.mealsCovered) const Pill('Meals'),
                  if (g.femaleCohort) const Pill('Female cohort', color: Brand.coral),
                ]),
              ]),
            ),
          ),
        const SizedBox(height: 8),
        const Text('Or book a paid stay', style: TextStyle(fontWeight: FontWeight.w800, color: Brand.ink)),
        const SizedBox(height: 8),
      ],
      if (ranked.isEmpty)
        const SectionCard(child: Text('No stays match these filters — clear filters or open Booking.com / Hostelbird links below.'))
      else
        for (final s in ranked)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: SelectableCard(
              selected: stayId == s.id && volunteerGigId == null,
              onTap: () => setState(() {
                stayId = s.id;
                volunteerGigId = null;
              }),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${s.type.emoji} ${s.name}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                Text(s.area, style: const TextStyle(color: Brand.muted)),
                const SizedBox(height: 6),
                Wrap(spacing: 6, runSpacing: 6, children: [
                  Pill('${rupees(s.pricePerNight)}/night', color: Brand.coral),
                  Pill('★ ${s.rating} (${s.reviewCount})', color: Brand.ink),
                  Pill('Covers ${s.covers.intersection(sel).length}/${sel.length} spots'),
                  if (s.freeCancellation) const Pill('Free cancellation', color: Brand.teal),
                  for (final v in s.vibes) Pill(v),
                  for (final a in s.amenities.take(3)) Pill(a),
                ]),
                const SizedBox(height: 4),
                TextButton.icon(
                  onPressed: () async {
                    final wasSaved = app.isStaySaved(s.id);
                    await app.toggleStayWishlist(s.id);
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(wasSaved ? 'Removed ${s.name} from favorites' : 'Saved ${s.name} to favorites')),
                    );
                  },
                  icon: Icon(
                    app.isStaySaved(s.id) ? Icons.favorite : Icons.favorite_border,
                    color: Brand.coral,
                    size: 18,
                  ),
                  label: Text(
                    app.isStaySaved(s.id) ? 'Favorited' : 'Favorite stay',
                    style: const TextStyle(color: Brand.coral, fontWeight: FontWeight.w700),
                  ),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                    foregroundColor: Brand.coral,
                  ),
                ),
              ]),
            ),
          ),
      OutlinedButton.icon(
        onPressed: () => DeepLinks.open(context, DeepLinks.hotels(d.name, range!.start, range!.end)),
        icon: const Icon(Icons.search),
        label: Text('Search more on Google Hotels / Booking-style results in ${d.name}'),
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
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 96), children: [
        TripSummary(plan: trip, onGroupSizeChanged: (n) { trip.groupSize = n; app.upsertTrip(trip); }),
        const SizedBox(height: 16),
        if (trip.confirmed) ...[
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
          ),
          if (!trip.openToStrangers) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () async {
                final published = await app.publishOpenTrip(trip, seats: 2);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Open trip live: ${published.shareUrl}')),
                );
              },
              icon: const Icon(Icons.link),
              label: const Text('Publish stranger-trip join URL'),
            ),
          ],
        ] else
          FilledButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => PlanScreen(resume: trip))),
            child: const Text('Continue planning'),
          ),
      ]),
    );
  }
}
