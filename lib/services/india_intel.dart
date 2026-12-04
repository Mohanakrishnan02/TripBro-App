import 'package:intl/intl.dart';

import '../models/models.dart';

class EmergencyNumber {
  final String label;
  final String number;
  final String hint;
  const EmergencyNumber(this.label, this.number, this.hint);
}

class IndiaIntel {
  static const emergency = <EmergencyNumber>[
    EmergencyNumber('All-in-one emergency', '112', 'Police, ambulance, fire'),
    EmergencyNumber('RailMadad', '139', 'Railway security, medical, complaints'),
    EmergencyNumber('NHAI helpline', '1033', 'Highway breakdown, towing, accidents'),
    EmergencyNumber('Tourist helpline', '1363', 'Ministry of Tourism, 24x7'),
  ];

  /// Train booking-window reminder: ARP opens 60 days before travel;
  /// Tatkal opens the day before at 10:00 (AC) / 11:00 (non-AC).
  static String? trainWindowNote(TripPlan plan) {
    if (plan.mode != TravelMode.train) return null;
    final f = DateFormat('d MMM');
    final opens = plan.start.subtract(const Duration(days: 60));
    final tatkal = plan.start.subtract(const Duration(days: 1));
    final today = DateTime.now();
    final arpLine = opens.isAfter(today)
        ? 'Regular booking opens on ${f.format(opens)} (60 days before travel).'
        : 'Regular booking window is already open (60 days before travel).';
    return '$arpLine Tatkal opens on ${f.format(tatkal)} at 10:00 AM (AC) / 11:00 AM (Non-AC).';
  }

  static const languages = ['English', 'தமிழ் (Tamil)', 'हिन्दी (Hindi)', 'తెలుగు (Telugu)', 'ಕನ್ನಡ (Kannada)', 'മലയാളം (Malayalam)'];
}
