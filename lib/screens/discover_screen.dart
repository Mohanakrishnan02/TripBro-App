import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../data/catalog.dart';
import '../data/community.dart';
import '../models/models.dart';
import '../services/deep_links.dart';
import '../services/location_service.dart';
import '../services/whatsapp_sync.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'plan_screen.dart';

/// Places near you · Bro Circle · Bro Impact · Open trips · Saved.
class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  String tab = 'places';
  String? filterDest;
  TripScope? filterScope;
  bool openToAll = false;
  City? nearCity;
  String? locationHint;
  bool locating = false;
  final joinField = TextEditingController();

  @override
  void initState() {
    super.initState();
    locating = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _applyPendingJoin();
      _locate(); // auto on open — no tap required
    });
  }

  @override
  void dispose() {
    joinField.dispose();
    super.dispose();
  }

  void _applyPendingJoin() {
    final app = context.read<AppState>();
    final code = app.pendingJoinCode;
    if (code == null) return;
    joinField.text = code;
    setState(() => tab = 'open');
    app.clearPendingJoinCode();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Join code $code loaded — tap Request a seat')),
    );
  }

  Future<void> _locate() async {
    setState(() {
      locating = true;
      locationHint = null;
    });
    final err = await LocationService.ensurePermission();
    if (err != null) {
      if (!mounted) return;
      setState(() {
        locating = false;
        locationHint = err;
      });
      return;
    }
    final city = await LocationService.nearestCity();
    if (!mounted) return;
    final app = context.read<AppState>();
    if (city != null && app.profile.homeCity != city.name) {
      await app.saveProfile(app.profile..homeCity = city.name);
    }
    setState(() {
      nearCity = city;
      locating = false;
      locationHint = city == null ? 'Could not fix your location — browse all places below.' : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    if (app.pendingJoinCode != null && joinField.text != app.pendingJoinCode) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _applyPendingJoin());
    }
    final destNames = Catalog.destinations.map((d) => d.name).toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Discover'),
        actions: [
          IconButton(
            tooltip: 'Refresh location',
            onPressed: locating ? null : _locate,
            icon: locating
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.my_location),
          ),
        ],
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'places', label: Text('Places'), icon: Icon(Icons.place_outlined)),
                ButtonSegment(value: 'open', label: Text('Open to all'), icon: Icon(Icons.public)),
                ButtonSegment(value: 'circle', label: Text('Bro Circle'), icon: Icon(Icons.groups_outlined)),
                ButtonSegment(value: 'impact', label: Text('Impact'), icon: Icon(Icons.volunteer_activism_outlined)),
                ButtonSegment(value: 'saved', label: Text('Saved'), icon: Icon(Icons.favorite_outline)),
              ],
              selected: {tab},
              onSelectionChanged: (s) => setState(() => tab = s.first),
              showSelectedIcon: false,
            ),
          ),
        ),
        if (tab == 'places' || tab == 'open')
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(children: [
              Expanded(
                child: Text(
                  nearCity == null
                      ? (locationHint ?? 'Finding places near you…')
                      : 'Starting from ${nearCity!.name}',
                  style: const TextStyle(color: Brand.muted, fontWeight: FontWeight.w600),
                ),
              ),
              FilterChip(
                label: Text(openToAll ? 'Any → any' : 'Near me'),
                selected: openToAll,
                onSelected: (v) => setState(() => openToAll = v),
              ),
            ]),
          ),
        if (tab != 'saved' && tab != 'places')
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: const Text('All places'),
                    selected: filterDest == null && filterScope == null,
                    onSelected: (_) => setState(() {
                      filterDest = null;
                      filterScope = null;
                    }),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: const Text('🇮🇳 India'),
                    selected: filterScope == TripScope.india && filterDest == null,
                    onSelected: (_) => setState(() {
                      filterScope = TripScope.india;
                      filterDest = null;
                    }),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: const Text('🌏 International'),
                    selected: filterScope == TripScope.international && filterDest == null,
                    onSelected: (_) => setState(() {
                      filterScope = TripScope.international;
                      filterDest = null;
                    }),
                  ),
                ),
                for (final d in destNames)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(d),
                      selected: filterDest == d,
                      onSelected: (_) => setState(() {
                        filterDest = d;
                        filterScope = Catalog.destinationByName(d)?.scope;
                      }),
                    ),
                  ),
              ],
            ),
          ),
        Expanded(
          child: switch (tab) {
            'places' => _places(app),
            'open' => _openTrips(app),
            'circle' => _circle(app),
            'impact' => _impact(app),
            _ => _saved(app),
          },
        ),
      ]),
    );
  }

  Widget _places(AppState app) {
    final startName = nearCity?.name ?? (app.profile.homeCity.isEmpty ? 'Chennai' : app.profile.homeCity);
    final start = Catalog.cityByName(startName) ?? Catalog.origins.first;
    final list = LocationService.destinationsNear(
      start,
      scope: openToAll ? null : (filterScope ?? TripScope.india),
      openToAll: openToAll,
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: [
        const Text('Budget escapes near you', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Brand.ink)),
        const SizedBox(height: 4),
        Text(
          locating
              ? 'Detecting your location…'
              : openToAll
                  ? 'Any city → any destination — days & ₹/person for solo / budget trips.'
                  : 'From $startName · photos, days & ₹/person for budget solos.',
          style: const TextStyle(color: Brand.muted),
        ),
        if (locating) ...[
          const SizedBox(height: 10),
          const LinearProgressIndicator(minHeight: 3, color: Brand.coral),
        ],
        if (locationHint != null) ...[
          const SizedBox(height: 8),
          WarnBox(locationHint!, icon: Icons.location_off_outlined, color: Brand.teal),
        ],
        const SizedBox(height: 10),
        for (final d in list) ...[
          _placeCard(app, d, from: startName),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _placeCard(AppState app, Destination d, {required String from}) {
    final km = City.distanceKm(
      Catalog.cityByName(from) ?? Catalog.origins.first,
      d.city,
    );
    final gallery = d.galleryUrls;
    return SectionCard(
      padding: EdgeInsets.zero,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
          height: 108,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
            itemCount: gallery.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, i) => ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                gallery[i],
                width: 148,
                height: 98,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  width: 148,
                  height: 98,
                  color: Brand.sand,
                  alignment: Alignment.center,
                  child: Text(d.scope.emoji, style: const TextStyle(fontSize: 28)),
                ),
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return Container(width: 148, height: 98, color: Brand.sand);
                },
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(d.name, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Brand.ink))),
              Pill(d.scope.emoji, color: Brand.ink),
            ]),
            Text(d.tagline, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Brand.muted, fontSize: 13)),
            const SizedBox(height: 6),
            Wrap(spacing: 6, runSpacing: 4, children: [
              Pill('${d.suggestedDays} days', color: Brand.teal),
              Pill('~${rupees(d.approxBudgetPerPerson)}/person', color: Brand.coral),
              Pill('${km.round()} km'),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(visualDensity: VisualDensity.compact),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => PlanScreen(
                          resume: TripPlan(
                            id: 'draft-${d.name}-${DateTime.now().millisecondsSinceEpoch}',
                            from: from,
                            to: d.name,
                            start: DateTime.now().add(const Duration(days: 14)),
                            end: DateTime.now().add(Duration(days: 14 + d.suggestedDays)),
                            mode: d.isInternational ? TravelMode.flight : TravelMode.train,
                            spotIds: const [],
                            groupSize: 1,
                            confirmed: false,
                            budgetCap: d.approxBudgetPerPerson,
                            scope: d.scope,
                          ),
                        ),
                      ),
                    );
                  },
                  child: const Text('Plan this trip'),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact),
                onPressed: () => DeepLinks.open(context, DeepLinks.mapsSearch('${d.name} tourist places')),
                child: const Text('Map'),
              ),
            ]),
          ]),
        ),
      ]),
    );
  }

  Widget _openTrips(AppState app) {
    final list = openToAll
        ? Community.openTripsFor()
        : Community.openTripsFor(destination: filterDest, scope: filterScope);
    final myOpen = app.trips.where((t) => t.openToStrangers && t.joinCode != null).toList();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Community trips · open to all', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Brand.ink)),
        const SizedBox(height: 4),
        const Text('Solo travellers joining seats on budget trips — any city → any destination. Meet in public; never send money to strangers.',
            style: TextStyle(color: Brand.muted)),
        const SizedBox(height: 12),
        SectionCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Have a join URL or code?', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            TextField(
              controller: joinField,
              decoration: const InputDecoration(
                labelText: 'tripbro.app/join/CODE or CODE',
                hintText: 'e.g. https://tripbro.app/join/OOTY4',
              ),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () async {
                final code = DeepLinks.parseJoinCode(joinField.text);
                if (code == null) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Paste a valid join URL or code')));
                  return;
                }
                final post = Community.openTripByCode(code);
                if (post == null) {
                  await app.requestJoin(code);
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Requested seat on $code. Host sees it when TripBro API is live.')),
                  );
                  return;
                }
                await app.requestJoin(post.code);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Requested ${post.title}. Host ${post.hostName} can approve when chat is live.')),
                );
              },
              child: const Text('Request a seat'),
            ),
          ]),
        ),
        if (myOpen.isNotEmpty) ...[
          const SizedBox(height: 16),
          const Text('Your published links', style: TextStyle(fontWeight: FontWeight.w800, color: Brand.ink)),
          const SizedBox(height: 8),
          for (final t in myOpen)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SectionCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t.title, style: const TextStyle(fontWeight: FontWeight.w900)),
                  Text(t.shareUrl ?? '', style: const TextStyle(color: Brand.teal, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () => DeepLinks.open(
                      context,
                      DeepLinks.whatsapp(
                        'Open stranger trip ${t.title} — ${t.openSeats} seats left.\nJoin: ${t.shareUrl}\nPlanned with TripBro.',
                      ),
                    ),
                    icon: const Icon(Icons.ios_share),
                    label: const Text('Share join URL'),
                  ),
                ]),
              ),
            ),
        ],
        const SizedBox(height: 16),
        const Text('Open seats right now', style: TextStyle(fontWeight: FontWeight.w800, color: Brand.ink)),
        const SizedBox(height: 8),
        if (list.isEmpty)
          const SectionCard(child: Text('No open trips for this filter — post one from Plan with “Open as stranger trip”.'))
        else
          for (final t in list) ...[
            _openCard(app, t),
            const SizedBox(height: 10),
          ],
      ],
    );
  }

  Widget _openCard(AppState app, OpenTripPost t) {
    final requested = app.hasRequestedJoin(t.code);
    final df = DateFormat('d MMM');
    return SectionCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text('${t.scope.emoji} ${t.title}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Brand.ink)),
          ),
          if (t.verifiedHost) const Icon(Icons.verified, size: 18, color: Brand.teal),
        ]),
        Text('Host ${t.hostName} · ${t.seatsLeft} seats · ~${rupees(t.budgetPerPerson)}/person · ${t.pace}',
            style: const TextStyle(color: Brand.muted)),
        const SizedBox(height: 6),
        Text(t.blurb, style: const TextStyle(height: 1.35)),
        const SizedBox(height: 8),
        SelectableText(t.shareUrl, style: const TextStyle(color: Brand.teal, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final v in t.vibes) Pill(v),
          if (t.womenPreferred) const Pill('Women preferred', color: Brand.coral),
          Pill('${df.format(t.start)} – ${df.format(t.end)}'),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
            child: FilledButton(
              onPressed: requested
                  ? null
                  : () async {
                      await app.requestJoin(t.code);
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Requested seat on ${t.code}')));
                    },
              child: Text(requested ? 'Requested ✓' : 'Request seat'),
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: () => DeepLinks.open(
              context,
              DeepLinks.whatsapp('Join my TripBro stranger trip ${t.title}: ${t.shareUrl}'),
            ),
            child: const Text('Share URL'),
          ),
        ]),
      ]),
    );
  }

  Widget _circle(AppState app) {
    final tripDests = app.trips
        .where((t) => t.status != 'past')
        .map((t) => t.to)
        .where((to) => to.trim().isNotEmpty)
        .toSet();
    final preferred = filterDest ?? (tripDests.length == 1 ? tripDests.first : null);
    final list = Community.buddiesFor(preferred);
    final matched = preferred == null
        ? list
        : [
            ...list.where((b) => b.goingTo.toLowerCase() == preferred.toLowerCase()),
            ...list.where((b) => b.goingTo.toLowerCase() != preferred.toLowerCase()),
          ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Bro Circle · solo community', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Brand.ink)),
        const SizedBox(height: 4),
        Text(
          preferred == null
              ? 'Budget & solo travellers going your way — wave hello or invite them on WhatsApp.'
              : 'Buddies headed to $preferred first. Use filters above for other cities in your community.',
          style: const TextStyle(color: Brand.muted),
        ),
        const SizedBox(height: 8),
        const WarnBox('Safety first: meet in public, never send money to a stranger, and use 112 if anything feels off.',
            icon: Icons.shield_outlined, color: Brand.teal),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('I\'m open to travel buddies', style: TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(app.profile.openToBuddies ? 'Visible in Bro Circle' : 'Hidden from Bro Circle'),
          value: app.profile.openToBuddies,
          activeThumbColor: Brand.coral,
          onChanged: (v) {
            app.profile.openToBuddies = v;
            app.saveProfile(app.profile);
          },
        ),
        if (tripDests.isNotEmpty) ...[
          const SizedBox(height: 4),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              const Text('Your trips:', style: TextStyle(fontWeight: FontWeight.w700, color: Brand.muted)),
              for (final d in tripDests)
                ActionChip(
                  label: Text(d),
                  onPressed: () => setState(() => filterDest = d),
                  backgroundColor: preferred == d ? Brand.coral.withValues(alpha: 0.15) : null,
                ),
            ],
          ),
        ],
        const SizedBox(height: 12),
        if (matched.isEmpty)
          const SectionCard(child: Text('No buddies for this destination yet — try All places or another city.'))
        else
          for (final b in matched) ...[
            _buddyCard(app, b, highlightDest: preferred),
            const SizedBox(height: 10),
          ],
      ],
    );
  }

  Widget _buddyCard(AppState app, BroBuddy b, {String? highlightDest}) {
    final waved = app.hasWaved(b.id);
    final matchesTrip = highlightDest != null && b.goingTo.toLowerCase() == highlightDest.toLowerCase();
    return SectionCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (matchesTrip)
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Pill('Matches your trip', color: Brand.coral),
          ),
        Row(children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: matchesTrip ? Brand.coral : Brand.ink,
            child: Text(b.name.isEmpty ? '?' : b.name[0], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Flexible(child: Text(b.name, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16))),
                if (b.verified) ...[
                  const SizedBox(width: 6),
                  const Icon(Icons.verified, size: 16, color: Brand.teal),
                ],
              ]),
              Text('${b.fromCity} → ${b.goingTo}', style: const TextStyle(color: Brand.muted, fontWeight: FontWeight.w600)),
              Text(b.windowLabel, style: const TextStyle(color: Brand.muted, fontSize: 12)),
            ]),
          ),
        ]),
        const SizedBox(height: 8),
        Text(b.vibe, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final i in b.interests) Pill(i),
          if (b.femaleFriendly) const Pill('Female travellers around', color: Brand.coral),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
            child: FilledButton.tonal(
              onPressed: waved
                  ? null
                  : () async {
                      await app.waveBuddy(b.id);
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Waved at ${b.name}. They\'ll see it when chat goes live.')),
                      );
                    },
              child: Text(waved ? 'Waved ✓' : 'Wave hello'),
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: () => DeepLinks.open(
              context,
              DeepLinks.whatsapp(
                WhatsAppSync.buddyWave(
                  buddyName: b.name,
                  goingTo: b.goingTo,
                  window: b.windowLabel,
                ),
              ),
            ),
            icon: const Icon(Icons.chat, size: 18),
            label: const Text('WhatsApp'),
          ),
        ]),
      ]),
    );
  }

  Widget _impact(AppState app) {
    final list = Community.volunteersFor(filterDest);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Bro Impact — skill for stay', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Brand.ink)),
        const SizedBox(height: 4),
        const Text('Volunteer Yatra–style: trade a skill for lodging (and often meals). Listings are demo seeds until hosts go live.',
            style: TextStyle(color: Brand.muted)),
        const SizedBox(height: 12),
        if (list.isEmpty)
          const SectionCard(child: Text('No gigs here yet — try another destination.'))
        else
          for (final g in list) ...[
            _gigCard(app, g),
            const SizedBox(height: 10),
          ],
      ],
    );
  }

  Widget _gigCard(AppState app, VolunteerGig g) {
    final saved = app.isVolunteerSaved(g.id);
    return SectionCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(g.host, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Brand.ink))),
          IconButton(
            onPressed: () => app.toggleVolunteerWishlist(g.id),
            icon: Icon(saved ? Icons.favorite : Icons.favorite_border, color: Brand.coral),
          ),
        ]),
        Text('${g.destination} · ${g.durationLabel}', style: const TextStyle(color: Brand.muted)),
        const SizedBox(height: 8),
        Text(g.blurb, style: const TextStyle(height: 1.35)),
        const SizedBox(height: 8),
        Wrap(spacing: 6, runSpacing: 6, children: [
          Pill(g.skill, color: Brand.ink),
          if (g.stayCovered) const Pill('Stay covered'),
          if (g.mealsCovered) const Pill('Meals covered'),
          if (g.femaleCohort) const Pill('Female cohort dates', color: Brand.coral),
          Pill(g.saveHint, color: Brand.teal),
        ]),
        const SizedBox(height: 10),
        FilledButton(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Saved interest in ${g.host}. Attach it from Plan → Stay when you build a ${g.destination} trip.')),
            );
            app.toggleVolunteerWishlist(g.id);
          },
          child: const Text('I\'m interested'),
        ),
      ]),
    );
  }

  Widget _saved(AppState app) {
    final stays = <Stay>[];
    for (final d in Catalog.destinations) {
      for (final s in d.stays) {
        if (app.isStaySaved(s.id)) stays.add(s);
      }
    }
    final spots = <(String, Spot)>[];
    for (final d in Catalog.destinations) {
      for (final s in d.spots) {
        if (app.isSpotSaved(s.id)) spots.add((d.name, s));
      }
    }
    final gigs = Community.volunteers.where((g) => app.isVolunteerSaved(g.id)).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Wishlist', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Brand.ink)),
        const SizedBox(height: 4),
        const Text('Airbnb / Booking.com–style saves — compare stays, spots and impact gigs offline.', style: TextStyle(color: Brand.muted)),
        const SizedBox(height: 16),
        Text('Stays (${stays.length})', style: const TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        if (stays.isEmpty)
          const Text('Heart a stay in Plan → Stay to save it here.', style: TextStyle(color: Brand.muted))
        else
          for (final s in stays)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SectionCard(
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(s.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                      Text('${s.type.emoji} ${s.type.label} · ${s.area} · ${rupees(s.pricePerNight)}/night',
                          style: const TextStyle(color: Brand.muted)),
                    ]),
                  ),
                  IconButton(onPressed: () => app.toggleStayWishlist(s.id), icon: const Icon(Icons.favorite, color: Brand.coral)),
                ]),
              ),
            ),
        const SizedBox(height: 12),
        Text('Spots (${spots.length})', style: const TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        if (spots.isEmpty)
          const Text('Heart a spot in Plan → Spots to save it.', style: TextStyle(color: Brand.muted))
        else
          for (final pair in spots)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SectionCard(
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(pair.$2.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                      Text('${pair.$1} · ${pair.$2.feeLabel}', style: const TextStyle(color: Brand.muted)),
                    ]),
                  ),
                  IconButton(onPressed: () => app.toggleSpotWishlist(pair.$2.id), icon: const Icon(Icons.favorite, color: Brand.coral)),
                ]),
              ),
            ),
        const SizedBox(height: 12),
        Text('Impact gigs (${gigs.length})', style: const TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        if (gigs.isEmpty)
          const Text('Save a Bro Impact gig to revisit it.', style: TextStyle(color: Brand.muted))
        else
          for (final g in gigs)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SectionCard(
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(g.host, style: const TextStyle(fontWeight: FontWeight.w800)),
                      Text('${g.destination} · ${g.skill}', style: const TextStyle(color: Brand.muted)),
                    ]),
                  ),
                  IconButton(onPressed: () => app.toggleVolunteerWishlist(g.id), icon: const Icon(Icons.favorite, color: Brand.coral)),
                ]),
              ),
            ),
      ],
    );
  }
}
