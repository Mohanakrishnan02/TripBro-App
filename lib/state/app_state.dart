import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/models.dart';
import '../services/bro_bot.dart';

/// Profile + saved trips + wishlists + BroBot chat, persisted offline in Hive.
class AppState extends ChangeNotifier {
  static const _boxName = 'tripbro';
  late Box<String> _box;

  UserProfile profile = UserProfile();
  List<TripPlan> trips = [];
  List<ChatMessage> chat = [];
  Set<String> savedStayIds = {};
  Set<String> savedSpotIds = {};
  Set<String> savedVolunteerIds = {};
  Set<String> wavedBuddyIds = {};
  Set<String> requestedJoinCodes = {};
  String? pendingJoinCode; // from tripbro.app/join deep link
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
    final c = _box.get('chat');
    if (c != null) {
      chat = (jsonDecode(c) as List).map((e) => ChatMessage.fromJson(e as Map<String, dynamic>)).toList();
    }
    savedStayIds = _readIdSet('wishlist_stays');
    savedSpotIds = _readIdSet('wishlist_spots');
    savedVolunteerIds = _readIdSet('wishlist_volunteers');
    wavedBuddyIds = _readIdSet('waved_buddies');
    requestedJoinCodes = _readIdSet('requested_joins');
    ready = true;
    notifyListeners();
  }

  Set<String> _readIdSet(String key) {
    final raw = _box.get(key);
    if (raw == null) return {};
    return (jsonDecode(raw) as List).cast<String>().toSet();
  }

  Future<void> _save() async {
    await _box.put('profile', jsonEncode(profile.toJson()));
    await _box.put('trips', jsonEncode(trips.map((t) => t.toJson()).toList()));
    await _box.put('chat', jsonEncode(chat.map((m) => m.toJson()).toList()));
    await _box.put('wishlist_stays', jsonEncode(savedStayIds.toList()));
    await _box.put('wishlist_spots', jsonEncode(savedSpotIds.toList()));
    await _box.put('wishlist_volunteers', jsonEncode(savedVolunteerIds.toList()));
    await _box.put('waved_buddies', jsonEncode(wavedBuddyIds.toList()));
    await _box.put('requested_joins', jsonEncode(requestedJoinCodes.toList()));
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

  Future<void> deleteLocalData() async {
    profile = UserProfile();
    trips = [];
    chat = [];
    savedStayIds = {};
    savedSpotIds = {};
    savedVolunteerIds = {};
    wavedBuddyIds = {};
    requestedJoinCodes = {};
    await _box.clear();
    notifyListeners();
  }

  Future<void> addChatMessage(ChatMessage message) async {
    chat.add(message);
    if (chat.length > 200) chat = chat.sublist(chat.length - 200);
    await _save();
  }

  Future<void> addUserMessage(String text) async {
    await addChatMessage(ChatMessage(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      fromBot: false,
      text: text,
    ));
  }

  Future<void> addBotMessage(String text, {List<String> suggestions = const []}) async {
    await addChatMessage(ChatMessage(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      fromBot: true,
      text: text,
      suggestions: suggestions.isEmpty
          ? const ['Budget tip', 'Open trips', 'Share on WhatsApp', 'Safety tips']
          : suggestions,
    ));
  }

  Future<void> clearChat() async {
    chat = [];
    await _save();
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

  Future<void> toggleStayWishlist(String id) async {
    if (!savedStayIds.add(id)) savedStayIds.remove(id);
    await _save();
  }

  Future<void> toggleSpotWishlist(String id) async {
    if (!savedSpotIds.add(id)) savedSpotIds.remove(id);
    await _save();
  }

  Future<void> toggleVolunteerWishlist(String id) async {
    if (!savedVolunteerIds.add(id)) savedVolunteerIds.remove(id);
    await _save();
  }

  Future<void> waveBuddy(String id) async {
    wavedBuddyIds.add(id);
    await _save();
  }

  Future<void> requestJoin(String code) async {
    requestedJoinCodes.add(code.toUpperCase());
    await _save();
  }

  void setPendingJoinCode(String? code) {
    pendingJoinCode = code?.toUpperCase();
    notifyListeners();
  }

  void clearPendingJoinCode() {
    pendingJoinCode = null;
    notifyListeners();
  }

  bool isStaySaved(String id) => savedStayIds.contains(id);
  bool isSpotSaved(String id) => savedSpotIds.contains(id);
  bool isVolunteerSaved(String id) => savedVolunteerIds.contains(id);
  bool hasWaved(String id) => wavedBuddyIds.contains(id);
  bool hasRequestedJoin(String code) => requestedJoinCodes.contains(code.toUpperCase());

  /// Publishes a confirmed trip as an Open Trip with a shareable join URL.
  Future<TripPlan> publishOpenTrip(TripPlan trip, {int seats = 2}) async {
    final code = trip.joinCode ??
        '${trip.to.replaceAll(RegExp(r'[^A-Za-z]'), '').toUpperCase().padRight(3, 'X').substring(0, 3)}'
            '${trip.id.hashCode.abs() % 1000}';
    trip
      ..openToStrangers = true
      ..lookingForBuddies = true
      ..joinCode = code
      ..openSeats = seats
      ..confirmed = true;
    await upsertTrip(trip);
    return trip;
  }
}
