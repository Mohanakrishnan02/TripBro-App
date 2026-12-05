import '../models/models.dart';

/// Offline demo community data inspired by Hostelbird / Travel Buddy / Volunteer Yatra.
class Community {
  static const buddies = <BroBuddy>[
    BroBuddy(
      id: 'b1',
      name: 'Ananya',
      fromCity: 'Bengaluru',
      goingTo: 'Ooty',
      interests: ['tea gardens', 'photography', 'hostels'],
      vibe: 'Solo · quiet mornings',
      verified: true,
      windowLabel: '10–14 Jan',
      femaleFriendly: true,
    ),
    BroBuddy(
      id: 'b2',
      name: 'Rahul',
      fromCity: 'Chennai',
      goingTo: 'Goa',
      interests: ['beaches', 'scooters', 'cafés'],
      vibe: 'Budget backpacker',
      verified: true,
      windowLabel: 'This weekend',
    ),
    BroBuddy(
      id: 'b3',
      name: 'Meera',
      fromCity: 'Hyderabad',
      goingTo: 'Pondicherry',
      interests: ['French quarter', 'cycles', 'food'],
      vibe: 'Weekend explorer',
      verified: true,
      windowLabel: 'Next Sat–Mon',
      femaleFriendly: true,
    ),
    BroBuddy(
      id: 'b4',
      name: 'Karthik',
      fromCity: 'Coimbatore',
      goingTo: 'Munnar',
      interests: ['treks', 'tea estates', 'homestays'],
      vibe: 'Group of 2 open to +2',
      verified: false,
      windowLabel: 'Feb 1–4',
    ),
    BroBuddy(
      id: 'b5',
      name: 'Divya',
      fromCity: 'Madurai',
      goingTo: 'Madurai',
      interests: ['temples', 'local food', 'day trips'],
      vibe: 'Day-trip buddy',
      verified: true,
      windowLabel: 'Anytime this month',
      femaleFriendly: true,
    ),
    BroBuddy(
      id: 'b6',
      name: 'Imran',
      fromCity: 'Mumbai',
      goingTo: 'Goa',
      interests: ['hostels', 'nightlife', 'surf'],
      vibe: 'Hostel hopper',
      verified: true,
      windowLabel: '20–25 Jan',
    ),
    BroBuddy(
      id: 'b7',
      name: 'Sneha',
      fromCity: 'Chennai',
      goingTo: 'Ooty',
      interests: ['Ooty lake', 'botanical garden', 'tea'],
      vibe: 'First-timer · wants a lake walk buddy',
      verified: true,
      windowLabel: 'This month',
      femaleFriendly: true,
    ),
    BroBuddy(
      id: 'b8',
      name: 'Arjun',
      fromCity: 'Delhi',
      goingTo: 'Manali',
      interests: ['solang', 'cafés', 'snow'],
      vibe: 'Solo trekker open to +1',
      verified: true,
      windowLabel: 'Long weekend',
    ),
    BroBuddy(
      id: 'b9',
      name: 'Priya',
      fromCity: 'Bengaluru',
      goingTo: 'Jaipur',
      interests: ['forts', 'food walks', 'markets'],
      vibe: 'Culture weekend',
      verified: true,
      windowLabel: 'Next fortnight',
      femaleFriendly: true,
    ),
    BroBuddy(
      id: 'b10',
      name: 'Nikhil',
      fromCity: 'Hyderabad',
      goingTo: 'Bangkok',
      interests: ['street food', 'hostels', 'temples'],
      vibe: 'First international · budget',
      verified: true,
      windowLabel: 'Mar 5–10',
    ),
  ];

  static const volunteers = <VolunteerGig>[
    VolunteerGig(
      id: 'v1',
      destination: 'Ooty',
      host: 'Nilgiri Homestay Collective',
      skill: 'Social media & listing photos',
      durationLabel: '3–7 days',
      stayCovered: true,
      mealsCovered: true,
      femaleCohort: true,
      blurb: 'Help a family homestay refresh OTA photos and Instagram — stay + meals covered (Volunteer Yatra–style).',
      saveHint: 'Save ~₹1,500–3,000/night on stay',
    ),
    VolunteerGig(
      id: 'v2',
      destination: 'Goa',
      host: 'Palolem Backpacker Hub',
      skill: 'Front-desk / guest experience',
      durationLabel: '1 week',
      stayCovered: true,
      mealsCovered: true,
      femaleCohort: true,
      blurb: 'Morning desk shifts at a South Goa hostel. Meet travellers; bed + breakfast included.',
      saveHint: 'Hostel bed free for the week',
    ),
    VolunteerGig(
      id: 'v3',
      destination: 'Pondicherry',
      host: 'Auroville craft SHG',
      skill: 'Product photography',
      durationLabel: 'Weekend (3 days)',
      stayCovered: true,
      mealsCovered: false,
      femaleCohort: true,
      blurb: 'Shoot product photos for a women\'s craft group. Homestay covered; food at café rates.',
      saveHint: 'Stay covered near White Town',
    ),
    VolunteerGig(
      id: 'v4',
      destination: 'Munnar',
      host: 'Tea-estate school',
      skill: 'English conversation / STEM club',
      durationLabel: '1–2 weeks',
      stayCovered: true,
      mealsCovered: true,
      femaleCohort: false,
      blurb: 'Teach evening conversation classes at a plantation school. Estate room + meals included.',
      saveHint: 'Hill-station stay + meals free',
    ),
    VolunteerGig(
      id: 'v5',
      destination: 'Madurai',
      host: 'Temple-street heritage lodge',
      skill: 'OTA listing & reviews reply',
      durationLabel: '4–5 days',
      stayCovered: true,
      mealsCovered: true,
      femaleCohort: false,
      blurb: 'Set up Booking.com / Airbnb-style listing copy and reply templates for a family lodge.',
      saveHint: 'Central Madurai stay covered',
    ),
  ];

  static List<BroBuddy> buddiesFor(String? destination) {
    if (destination == null || destination.isEmpty) return buddies;
    return buddies.where((b) => b.goingTo.toLowerCase() == destination.toLowerCase()).toList();
  }

  static List<VolunteerGig> volunteersFor(String? destination) {
    if (destination == null || destination.isEmpty) return volunteers;
    return volunteers.where((v) => v.destination.toLowerCase() == destination.toLowerCase()).toList();
  }

  /// Open "stranger trips" with shareable URLs (JoinMyTrip / Worldoh / WanderConnect style).
  static final openTrips = <OpenTripPost>[
    OpenTripPost(
      id: 'ot1',
      code: 'OOTY4',
      hostName: 'Sneha',
      from: 'Bengaluru',
      to: 'Ooty',
      start: DateTime(2027, 1, 10),
      end: DateTime(2027, 1, 13),
      seatsLeft: 2,
      budgetPerPerson: 6500,
      scope: TripScope.india,
      pace: 'chill',
      womenPreferred: true,
      verifiedHost: true,
      blurb: 'Solo women backpacking Ooty — hostel base, tea gardens, early Doddabetta. Share the link if you vibe.',
      vibes: ['solo', 'female-safe', 'hostels'],
    ),
    OpenTripPost(
      id: 'ot2',
      code: 'GOAWK',
      hostName: 'Arjun',
      from: 'Mumbai',
      to: 'Goa',
      start: DateTime(2027, 1, 17),
      end: DateTime(2027, 1, 20),
      seatsLeft: 3,
      budgetPerPerson: 8000,
      scope: TripScope.india,
      pace: 'balanced',
      womenPreferred: false,
      verifiedHost: true,
      blurb: 'Stranger trip weekend — scooters, South Goa quiet beaches, Bro Share costs. Post this URL in your group.',
      vibes: ['budget', 'scooters', 'beaches'],
    ),
    OpenTripPost(
      id: 'ot3',
      code: 'KTM27',
      hostName: 'Priya',
      from: 'Delhi',
      to: 'Kathmandu',
      start: DateTime(2027, 2, 5),
      end: DateTime(2027, 2, 10),
      seatsLeft: 2,
      budgetPerPerson: 18000,
      scope: TripScope.international,
      pace: 'balanced',
      womenPreferred: true,
      verifiedHost: true,
      blurb: 'India → Nepal budget run. Thamel hostel, Durbar + Boudha. Open seats via tripbro.app/join/KTM27',
      vibes: ['international', 'solo', 'hostels'],
    ),
    OpenTripPost(
      id: 'ot4',
      code: 'BKKSOLO',
      hostName: 'Dev',
      from: 'Chennai',
      to: 'Bangkok',
      start: DateTime(2027, 3, 1),
      end: DateTime(2027, 3, 6),
      seatsLeft: 4,
      budgetPerPerson: 25000,
      scope: TripScope.international,
      pace: 'packed',
      womenPreferred: false,
      verifiedHost: false,
      blurb: 'Street-food heavy Bangkok stranger trip. Capsule hostel near Khao San. Join via the shared URL.',
      vibes: ['food', 'solo', 'budget'],
    ),
    OpenTripPost(
      id: 'ot5',
      code: 'MANALI',
      hostName: 'Ishita',
      from: 'Delhi',
      to: 'Manali',
      start: DateTime(2027, 1, 24),
      end: DateTime(2027, 1, 28),
      seatsLeft: 3,
      budgetPerPerson: 7500,
      scope: TripScope.india,
      pace: 'chill',
      womenPreferred: true,
      verifiedHost: true,
      blurb: 'Women-preferred Manali open trip — Old Manali cafés + Solang day. Request a seat with the join link.',
      vibes: ['himalaya', 'female-safe', 'budget'],
    ),
    OpenTripPost(
      id: 'ot6',
      code: 'DXBBUD',
      hostName: 'Farhan',
      from: 'Hyderabad',
      to: 'Dubai',
      start: DateTime(2027, 2, 12),
      end: DateTime(2027, 2, 16),
      seatsLeft: 2,
      budgetPerPerson: 32000,
      scope: TripScope.international,
      pace: 'balanced',
      womenPreferred: false,
      verifiedHost: true,
      blurb: 'Budget Dubai — Deira hostel, Creek abras, shared desert safari. Strangers welcome via URL.',
      vibes: ['international', 'metro', 'budget'],
    ),
  ];

  static OpenTripPost? openTripByCode(String raw) {
    final code = raw.trim().toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    // Also accept full URLs like https://tripbro.app/join/OOTY4
    final fromUrl = RegExp(r'join/([A-Za-z0-9]+)').firstMatch(raw);
    final resolved = (fromUrl?.group(1) ?? code).toUpperCase();
    for (final t in openTrips) {
      if (t.code == resolved) return t;
    }
    return null;
  }

  static List<OpenTripPost> openTripsFor({String? destination, TripScope? scope}) {
    return openTrips.where((t) {
      if (scope != null && t.scope != scope) return false;
      if (destination != null && destination.isNotEmpty && t.to.toLowerCase() != destination.toLowerCase()) {
        return false;
      }
      return true;
    }).toList();
  }
}
