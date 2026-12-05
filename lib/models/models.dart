import 'dart:math';

enum TravelMode {
  train('Train', '🚂'),
  bus('Bus', '🚌'),
  flight('Flight', '✈️'),
  selfDrive('Self-drive', '🚗');

  final String label;
  final String emoji;
  const TravelMode(this.label, this.emoji);
}

class City {
  final String name;
  final String state;
  final double lat;
  final double lng;
  final String? stationCode; // IRCTC station code, null if no rail head
  const City(this.name, this.state, this.lat, this.lng, {this.stationCode});

  /// Rough road distance in km (great-circle x 1.3 winding factor).
  static double roadKm(City a, City b) {
    const r = 6371.0;
    double rad(double d) => d * pi / 180;
    final dLat = rad(b.lat - a.lat);
    final dLng = rad(b.lng - a.lng);
    final h = pow(sin(dLat / 2), 2) + cos(rad(a.lat)) * cos(rad(b.lat)) * pow(sin(dLng / 2), 2);
    return 2 * r * asin(sqrt(h)) * 1.3;
  }

  /// Alias used by location / Discover sorting.
  static double distanceKm(City a, City b) => roadKm(a, b);
}

class Spot {
  final String id;
  final String name;
  final String blurb;
  final int? fee; // null => free entry
  final String? groundRule; // dress code / timings / season
  const Spot(this.id, this.name, this.blurb, {this.fee, this.groundRule});
  String get feeLabel => fee == null ? 'Free Entry' : '₹$fee';
}

enum StayType {
  hostel('Hostel', '🛏️'),
  homestay('Homestay', '🏡'),
  lodge('Lodge / guesthouse', '🔑'),
  resort('Resort / hotel', '🏨');

  final String label;
  final String emoji;
  const StayType(this.label, this.emoji);
}

class Stay {
  final String id;
  final String name;
  final String area;
  final int pricePerNight;
  final double rating;
  final Set<String> covers; // spot ids this stay is a good base for
  final StayType type;
  final List<String> amenities;
  final bool freeCancellation;
  final int reviewCount;
  final List<String> vibes; // solo-friendly, female-safe, party, quiet
  const Stay(
    this.id,
    this.name,
    this.area,
    this.pricePerNight,
    this.rating,
    this.covers, {
    this.type = StayType.lodge,
    this.amenities = const [],
    this.freeCancellation = false,
    this.reviewCount = 0,
    this.vibes = const [],
  });
}

/// Demo travel companion (Travel Buddy–style, offline).
class BroBuddy {
  final String id;
  final String name;
  final String fromCity;
  final String goingTo;
  final List<String> interests;
  final String vibe;
  final bool verified;
  final String windowLabel;
  final bool femaleFriendly;
  const BroBuddy({
    required this.id,
    required this.name,
    required this.fromCity,
    required this.goingTo,
    required this.interests,
    required this.vibe,
    required this.verified,
    required this.windowLabel,
    this.femaleFriendly = false,
  });
}

/// Skill-for-stay gig (Volunteer Yatra–style, offline).
class VolunteerGig {
  final String id;
  final String destination;
  final String host;
  final String skill;
  final String durationLabel;
  final bool stayCovered;
  final bool mealsCovered;
  final bool femaleCohort;
  final String blurb;
  final String saveHint;
  const VolunteerGig({
    required this.id,
    required this.destination,
    required this.host,
    required this.skill,
    required this.durationLabel,
    required this.stayCovered,
    required this.mealsCovered,
    required this.femaleCohort,
    required this.blurb,
    required this.saveHint,
  });
}

class FoodPick {
  final String meal; // Breakfast / Lunch / Snacks / Dinner
  final String name;
  final String where;
  final int approxCost;
  const FoodPick(this.meal, this.name, this.where, this.approxCost);
}

class Rental {
  final String name;
  final String type; // bike | car
  final double rating;
  final int reviews;
  final int daily;
  const Rental(this.name, this.type, this.rating, this.reviews, this.daily);
}

enum TripScope {
  india('India', '🇮🇳'),
  international('International', '🌏');

  final String label;
  final String emoji;
  const TripScope(this.label, this.emoji);
}

class Destination {
  final City city;
  final String tagline;
  final String bestSeason;
  final List<Spot> spots;
  final List<Stay> stays;
  final List<FoodPick> food;
  final List<Rental> rentals;
  final List<String> permits;
  final List<String> packing;
  final String localTransit;
  final TripScope scope;
  final String country;
  const Destination({
    required this.city,
    required this.tagline,
    required this.bestSeason,
    required this.spots,
    required this.stays,
    required this.food,
    required this.rentals,
    required this.permits,
    required this.packing,
    required this.localTransit,
    this.scope = TripScope.india,
    this.country = 'India',
  });
  String get name => city.name;
  bool get isInternational => scope == TripScope.international;

  /// Cover image for Discover / Place cards (network, Play-ready placeholders).
  String get coverImageUrl => 'https://picsum.photos/seed/tripbro-${city.name.hashCode.abs()}/900/560';

  /// Compact gallery for Discover cards (cover + spot seeds).
  List<String> get galleryUrls {
    final urls = <String>[coverImageUrl];
    for (var i = 0; i < spots.length && urls.length < 4; i++) {
      urls.add('https://picsum.photos/seed/tripbro-spot-${spots[i].id.hashCode.abs()}/640/400');
    }
    while (urls.length < 3) {
      urls.add('https://picsum.photos/seed/tripbro-extra-${city.name.hashCode.abs()}-${urls.length}/640/400');
    }
    return urls;
  }

  /// Suggested trip length from spot count (budget backpacker pace).
  int get suggestedDays {
    final n = spots.length;
    if (n <= 2) return 2;
    if (n <= 4) return 3;
    if (n <= 6) return 4;
    return 5;
  }

  /// Rough per-person budget for [suggestedDays] (hostel + food + local + entry).
  int get approxBudgetPerPerson {
    final stay = stays.isEmpty
        ? 1200
        : (stays.map((s) => s.pricePerNight).reduce((a, b) => a < b ? a : b));
    final foodDay = food.isEmpty
        ? 400
        : (food.map((f) => f.approxCost).fold<int>(0, (a, b) => a + b) / food.length * 3).round();
    final fees = spots.fold<int>(0, (a, s) => a + (s.fee ?? 0));
    final local = 250 * suggestedDays;
    return stay * (suggestedDays - 1) + foodDay * suggestedDays + fees + local;
  }
}

/// Public "stranger trip" board post — share a URL so anyone can request a seat.
class OpenTripPost {
  final String id;
  final String code; // short join code used in tripbro.app/join/<code>
  final String hostName;
  final String from;
  final String to;
  final DateTime start;
  final DateTime end;
  final int seatsLeft;
  final int budgetPerPerson;
  final TripScope scope;
  final String pace; // chill | balanced | packed
  final bool womenPreferred;
  final bool verifiedHost;
  final String blurb;
  final List<String> vibes;

  const OpenTripPost({
    required this.id,
    required this.code,
    required this.hostName,
    required this.from,
    required this.to,
    required this.start,
    required this.end,
    required this.seatsLeft,
    required this.budgetPerPerson,
    required this.scope,
    required this.pace,
    required this.womenPreferred,
    required this.verifiedHost,
    required this.blurb,
    required this.vibes,
  });

  String get shareUrl => 'https://tripbro.app/join/$code';
  String get title => '$from → $to';
}

/// A trip as saved on the device.
class TripPlan {
  String id;
  String from;
  String to;
  DateTime start;
  DateTime end;
  TravelMode mode;
  List<String> spotIds;
  String? stayId;
  String? rentalName; // null => no rental (public transport)
  int groupSize;
  bool confirmed;
  bool alreadyBooked; // user marked tickets booked
  String? pnr;
  int? budgetCap; // max total estimate the group wants (₹)
  String? volunteerGigId; // Bro Impact skill-for-stay
  bool lookingForBuddies;
  TripScope scope;
  bool openToStrangers; // publish as Open Trip with share URL
  String? joinCode;
  int openSeats;
  DateTime createdAt;

  TripPlan({
    required this.id,
    required this.from,
    required this.to,
    required this.start,
    required this.end,
    required this.mode,
    List<String>? spotIds,
    this.stayId,
    this.rentalName,
    this.groupSize = 1,
    this.confirmed = false,
    this.alreadyBooked = false,
    this.pnr,
    this.budgetCap,
    this.volunteerGigId,
    this.lookingForBuddies = false,
    this.scope = TripScope.india,
    this.openToStrangers = false,
    this.joinCode,
    this.openSeats = 0,
    DateTime? createdAt,
  })  : spotIds = spotIds ?? [],
        createdAt = createdAt ?? DateTime.now();

  String? get shareUrl => joinCode == null ? null : 'https://tripbro.app/join/$joinCode';

  int get days => end.difference(start).inDays + 1;
  int get nights => max(1, days - 1);

  /// draft | ongoing | past
  String get status {
    final today = DateTime.now();
    final d = DateTime(today.year, today.month, today.day);
    if (!confirmed) return 'draft';
    if (d.isAfter(end)) return 'past';
    return 'ongoing';
  }

  String get title => '$from → $to';

  Map<String, dynamic> toJson() => {
        'id': id,
        'from': from,
        'to': to,
        'start': start.toIso8601String(),
        'end': end.toIso8601String(),
        'mode': mode.name,
        'spotIds': spotIds,
        'stayId': stayId,
        'rentalName': rentalName,
        'groupSize': groupSize,
        'confirmed': confirmed,
        'alreadyBooked': alreadyBooked,
        'pnr': pnr,
        'budgetCap': budgetCap,
        'volunteerGigId': volunteerGigId,
        'lookingForBuddies': lookingForBuddies,
        'scope': scope.name,
        'openToStrangers': openToStrangers,
        'joinCode': joinCode,
        'openSeats': openSeats,
        'createdAt': createdAt.toIso8601String(),
      };

  factory TripPlan.fromJson(Map<String, dynamic> j) => TripPlan(
        id: j['id'] as String,
        from: j['from'] as String,
        to: j['to'] as String,
        start: DateTime.parse(j['start'] as String),
        end: DateTime.parse(j['end'] as String),
        mode: TravelMode.values.firstWhere((m) => m.name == j['mode'], orElse: () => TravelMode.train),
        spotIds: (j['spotIds'] as List).cast<String>(),
        stayId: j['stayId'] as String?,
        rentalName: j['rentalName'] as String?,
        groupSize: (j['groupSize'] as int?) ?? 1,
        confirmed: (j['confirmed'] as bool?) ?? false,
        alreadyBooked: (j['alreadyBooked'] as bool?) ?? false,
        pnr: j['pnr'] as String?,
        budgetCap: j['budgetCap'] as int?,
        volunteerGigId: j['volunteerGigId'] as String?,
        lookingForBuddies: (j['lookingForBuddies'] as bool?) ?? false,
        scope: TripScope.values.firstWhere((s) => s.name == j['scope'], orElse: () => TripScope.india),
        openToStrangers: (j['openToStrangers'] as bool?) ?? false,
        joinCode: j['joinCode'] as String?,
        openSeats: (j['openSeats'] as int?) ?? 0,
        createdAt: DateTime.parse(j['createdAt'] as String),
      );
}

class UserProfile {
  String uid;
  String name;
  String phone;
  String email;
  String photoUrl;
  String emergencyName;
  String emergencyPhone;
  String language;
  bool signedIn;
  String travelStyle; // solo | duo | group
  List<String> interests;
  bool openToBuddies;
  String homeCity; // nearest / chosen starting city
  bool permissionsAsked; // location / contacts / phone / SMS gate completed
  UserProfile({
    this.uid = '',
    this.name = '',
    this.phone = '',
    this.email = '',
    this.photoUrl = '',
    this.emergencyName = '',
    this.emergencyPhone = '',
    this.language = 'English',
    this.signedIn = false,
    this.travelStyle = 'solo',
    List<String>? interests,
    this.openToBuddies = true,
    this.homeCity = '',
    this.permissionsAsked = false,
  }) : interests = interests ?? [];

  /// Full fetch before home: name + SOS contact required.
  bool get isComplete {
    final digits = emergencyPhone.replaceAll(RegExp(r'\D'), '');
    return name.trim().isNotEmpty &&
        emergencyName.trim().isNotEmpty &&
        digits.length >= 10;
  }

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'name': name,
        'phone': phone,
        'email': email,
        'photoUrl': photoUrl,
        'emergencyName': emergencyName,
        'emergencyPhone': emergencyPhone,
        'language': language,
        'signedIn': signedIn,
        'travelStyle': travelStyle,
        'interests': interests,
        'openToBuddies': openToBuddies,
        'homeCity': homeCity,
        'permissionsAsked': permissionsAsked,
      };

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
        uid: (j['uid'] as String?) ?? '',
        name: (j['name'] as String?) ?? '',
        phone: (j['phone'] as String?) ?? '',
        email: (j['email'] as String?) ?? '',
        photoUrl: (j['photoUrl'] as String?) ?? '',
        emergencyName: (j['emergencyName'] as String?) ?? '',
        emergencyPhone: (j['emergencyPhone'] as String?) ?? '',
        language: (j['language'] as String?) ?? 'English',
        signedIn: (j['signedIn'] as bool?) ?? false,
        travelStyle: (j['travelStyle'] as String?) ?? 'solo',
        interests: ((j['interests'] as List?) ?? const []).cast<String>(),
        openToBuddies: (j['openToBuddies'] as bool?) ?? true,
        homeCity: (j['homeCity'] as String?) ?? '',
        permissionsAsked: (j['permissionsAsked'] as bool?) ?? false,
      );
}
