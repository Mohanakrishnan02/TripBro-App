import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/models.dart';

/// Profile + saved trips, persisted offline in Hive (works on hill stations).
class AppState extends ChangeNotifier {
  static const _boxName = 'tripbro';
  late Box<String> _box;

  UserProfile profile = UserProfile();
  List<TripPlan> trips = [];
  bool ready = false;

  Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox<String>(_boxName);
    final p = _box.get('profile');
    if (p != null) profile = UserProfile.fromJson(jsonDecode(p) as Map<String, dynamic>);
    final t = _box.get('trips');
    if (t != null) {
      trips = (jsonDecode(t) as List).map((e) => TripPlan.fromJson(e as Map<String, dynamic>)).toList();
    }
    ready = true;
    notifyListeners();
  }

  Future<void> _save() async {
    await _box.put('profile', jsonEncode(profile.toJson()));
    await _box.put('trips', jsonEncode(trips.map((t) => t.toJson()).toList()));
    notifyListeners();
  }

  Future<void> saveProfile(UserProfile p) async {
    profile = p;
    await _save();
  }

  Future<void> signOut() async {
    profile.signedIn = false;
    await _save();
  }

  /// Wipes everything stored on this device. (Server-side deletion needs the API.)
  Future<void> deleteLocalData() async {
    profile = UserProfile();
    trips = [];
    await _box.clear();
    notifyListeners();
  }

  Future<void> upsertTrip(TripPlan trip) async {
    final i = trips.indexWhere((t) => t.id == trip.id);
    if (i >= 0) {
      trips[i] = trip;
    } else {
      trips.insert(0, trip);
    }
    await _save();
  }

  Future<void> deleteTrip(String id) async {
    trips.removeWhere((t) => t.id == id);
    await _save();
  }

  List<TripPlan> byStatus(String status) => trips.where((t) => t.status == status).toList();
}
