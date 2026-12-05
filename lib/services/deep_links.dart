import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/catalog.dart';

/// Builds pre-filled booking links. TripBro never books for you — it opens the
/// right site/app with your route and date already filled in.
class DeepLinks {
  static String _slug(String s) => s.toLowerCase().trim().replaceAll(RegExp(r'[^a-z0-9]+'), '-');

  static Uri confirmTkt(String from, String to, DateTime date) {
    final f = Catalog.cityByName(from)?.stationCode;
    final t = Catalog.cityByName(to)?.stationCode;
    if (f == null || t == null) return irctc();
    final d = DateFormat('yyyyMMdd').format(date);
    return Uri.parse('https://www.confirmtkt.com/rbooking-d/trains/from/$f/to/$t/date/$d');
  }

  static Uri irctc() => Uri.parse('https://www.irctc.co.in/nget/train-search');

  static Uri redBus(String from, String to, DateTime date) {
    final d = DateFormat('dd-MMM-yyyy').format(date);
    return Uri.parse(
      'https://www.redbus.in/bus-tickets/${_slug(from)}-to-${_slug(to)}?fromCityName=${Uri.encodeComponent(from)}&toCityName=${Uri.encodeComponent(to)}&onward=$d',
    );
  }

  static Uri flights(String from, String to, DateTime date) {
    final d = DateFormat('yyyy-MM-dd').format(date);
    return Uri.parse('https://www.google.com/travel/flights?q=${Uri.encodeComponent('Flights from $from to $to on $d')}');
  }

  static Uri hotels(String city, DateTime start, DateTime end) {
    final s = DateFormat('yyyy-MM-dd').format(start);
    final e = DateFormat('yyyy-MM-dd').format(end);
    return Uri.parse('https://www.google.com/travel/hotels?q=${Uri.encodeComponent('Hotels in $city $s to $e')}');
  }

  static Uri mapsSearch(String query) =>
      Uri.parse('https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(query)}');

  static Uri mapsRoute(String from, String to) => Uri.parse(
      'https://www.google.com/maps/dir/?api=1&origin=${Uri.encodeComponent(from)}&destination=${Uri.encodeComponent(to)}&travelmode=driving');

  static Uri tel(String number) => Uri(scheme: 'tel', path: number);

  /// Normalizes an Indian / E.164 mobile into digits for `wa.me` / `tel:`.
  /// Returns null when the value is empty or not a plausible phone.
  static String? normalizeWhatsAppPhone(String? raw) {
    if (raw == null) return null;
    var d = raw.replaceAll(RegExp(r'\D'), '');
    if (d.isEmpty) return null;
    if (d.startsWith('00')) d = d.substring(2);
    if (d.length == 11 && d.startsWith('0')) d = d.substring(1);
    if (d.length == 10) d = '91$d';
    if (d.length < 10 || d.length > 15) return null;
    return d;
  }

  static Uri whatsapp(String text, {String? phone}) {
    final p = normalizeWhatsAppPhone(phone) ?? '';
    // Empty phone opens the WhatsApp contact picker with pre-filled text.
    return Uri.parse('https://wa.me/$p?text=${Uri.encodeComponent(text)}');
  }

  /// Public stranger-trip join link (posted on WhatsApp / Instagram / forums).
  static Uri tripJoin(String code) => Uri.parse('https://tripbro.app/join/${code.toUpperCase()}');

  static String? parseJoinCode(String raw) {
    final fromUrl = RegExp(r'join/([A-Za-z0-9]+)', caseSensitive: false).firstMatch(raw);
    if (fromUrl != null) return fromUrl.group(1)!.toUpperCase();
    final cleaned = raw.trim().toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    return cleaned.isEmpty ? null : cleaned;
  }

  static Future<void> open(BuildContext context, Uri uri) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok) messenger.showSnackBar(SnackBar(content: Text('Could not open ${uri.scheme}:// link')));
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('Nothing on this device can open that link')));
    }
  }
}
