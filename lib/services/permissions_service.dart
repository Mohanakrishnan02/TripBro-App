import 'package:flutter_contacts/flutter_contacts.dart' hide PermissionStatus;
import 'package:permission_handler/permission_handler.dart';

/// Runtime access TripBro needs before home: location, contacts, phone, SMS.
class PermissionsService {
  static const needed = <Permission>[
    Permission.locationWhenInUse,
    Permission.contacts,
    Permission.phone,
    Permission.sms,
  ];

  static Future<Map<Permission, PermissionStatus>> current() async {
    final out = <Permission, PermissionStatus>{};
    for (final p in needed) {
      out[p] = await p.status;
    }
    return out;
  }

  static Future<Map<Permission, PermissionStatus>> requestAll() async {
    final out = <Permission, PermissionStatus>{};
    for (final p in needed) {
      out[p] = await p.request();
    }
    return out;
  }

  static String label(Permission p) => switch (p) {
        Permission.locationWhenInUse || Permission.location => 'Location',
        Permission.contacts => 'Contacts',
        Permission.phone => 'Phone / call',
        Permission.sms => 'SMS',
        _ => p.toString(),
      };

  static String reason(Permission p) => switch (p) {
        Permission.locationWhenInUse || Permission.location =>
          'Show budget places near you and set your starting city automatically.',
        Permission.contacts => 'Pick your SOS contact from the phonebook in one tap.',
        Permission.phone => 'Call your SOS contact and India emergency numbers (112) quickly.',
        Permission.sms => 'Send an SOS text to your emergency contact when you need help.',
        _ => 'Needed for TripBro safety and trip features.',
      };

  /// Opens the system contact picker; returns (name, 10-digit phone) or null.
  static Future<(String name, String phone)?> pickSosContact() async {
    await Permission.contacts.request();
    try {
      final contact = await FlutterContacts.native.showPicker(
        properties: {ContactProperty.phone},
      );
      if (contact == null) return null;
      final name = (contact.displayName ?? '').trim();
      if (contact.phones.isEmpty) {
        return (name.isEmpty ? 'SOS contact' : name, '');
      }
      final digits = contact.phones.first.number.replaceAll(RegExp(r'\D'), '');
      final local = digits.length >= 10 ? digits.substring(digits.length - 10) : digits;
      return (name.isEmpty ? 'SOS contact' : name, local);
    } catch (_) {
      return null;
    }
  }
}
