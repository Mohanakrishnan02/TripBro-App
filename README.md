# TripBro

**Tickets, Stays & Trails — Sorted by Bro.**

Flutter app for planning domestic India trips offline: transit links (IRCTC / ConfirmTkt / redBus / flights), spots, stays, food, local rentals, permit alerts, day-wise itinerary, Bro Share cost split, and WhatsApp PDF share.

## Requirements

- Flutter **3.50+** (Dart 3.14+)
- Android SDK (for phone/emulator) or Chrome (for web)

## Run

```bash
flutter pub get
flutter run                 # picks a connected device
flutter run -d chrome       # web
flutter test
```

## Demo sign-in

1. Enter any valid Indian mobile (`6–9` + 9 digits)
2. OTP is always **`123456`** (demo mode until the TripBro API is connected)
3. Set your name and optional SOS contact

## What’s included

| Tab | What you get |
| --- | --- |
| **Plan** | Details → Tickets → Spots → Stay → Food → Rentals → Summary (budget cap, hostel filters, Bro Impact) |
| **Discover** | Bro Circle buddies · Bro Impact skill-for-stay · Wishlist |
| **Trips** | Drafts / Upcoming / Past, resume drafts, PDF + WhatsApp share |
| **Me** | Profile, emergency hub (112 / 139 / 1033 / 1363), language preference, wipe data |

Inspired by patterns from **Volunteer Yatra** (skill-for-stay), **Hostelbird** (hostel filters / vibes), **Travel Buddy** (companions), and **Airbnb / Booking.com** (wishlists, free cancel, budget).

**Coverage:** pan-India (Ooty, Goa, Pondicherry, Madurai, Munnar, Jaipur, Manali, Rishikesh, …) plus international budget favourites (Kathmandu, Bangkok, Colombo, Dubai).

**Stranger trips:** publish a `https://tripbro.app/join/CODE` URL from Plan, share it anywhere, and others request a seat from Discover → Open trips.

**BroBot AI + WhatsApp Sync:** floating BroBot chat answers from your live trips/wishlist (offline AI). Me → WhatsApp Sync sends Bro Share, day plans, join URLs and SOS using the same Hive data.

## Project layout

```
lib/
  main.dart
  core/theme.dart
  data/catalog.dart
  models/models.dart
  screens/          # Plan, Trips, Me, auth
  services/         # deep links, cost, PDF, itinerary, India intel
  state/app_state.dart   # Hive offline store
  widgets/
```

## Notes

- TripBro **does not book** tickets or stays — it opens pre-filled booking links.
- Costs are estimates only.
- Real SMS OTP / Google sign-in need the TripBro backend.
