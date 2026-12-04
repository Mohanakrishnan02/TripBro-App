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

class Stay {
  final String id;
  final String name;
  final String area;
  final int pricePerNight;
  final double rating;
  final Set<String> covers; // spot ids this stay is a good base for
  const Stay(this.id, this.name, this.area, this.pricePerNight, this.rating, this.covers);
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
  });
  String get name => city.name;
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
    DateTime? createdAt,
  })  : spotIds = spotIds ?? [],
        createdAt = createdAt ?? DateTime.now();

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
        createdAt: DateTime.parse(j['createdAt'] as String),
      );
}

class UserProfile {
  String name;
  String phone;
  String emergencyName;
  String emergencyPhone;
  String language;
  bool signedIn;
  UserProfile({
    this.name = '',
    this.phone = '',
    this.emergencyName = '',
    this.emergencyPhone = '',
    this.language = 'English',
    this.signedIn = false,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'phone': phone,
        'emergencyName': emergencyName,
        'emergencyPhone': emergencyPhone,
        'language': language,
        'signedIn': signedIn,
      };

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
        name: (j['name'] as String?) ?? '',
        phone: (j['phone'] as String?) ?? '',
        emergencyName: (j['emergencyName'] as String?) ?? '',
        emergencyPhone: (j['emergencyPhone'] as String?) ?? '',
        language: (j['language'] as String?) ?? 'English',
        signedIn: (j['signedIn'] as bool?) ?? false,
      );
}
