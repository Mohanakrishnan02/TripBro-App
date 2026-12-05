# TripBro

**Tickets, Stays & Trails — Sorted by Bro.**

Flutter app for Android **and** iPhone: transit links (IRCTC / ConfirmTkt / redBus / flights), spots, stays, food, local rentals, permit alerts, day-wise itinerary, Bro Share cost split, BroBot AI, WhatsApp Sync, and open-trip join links.

## Download (phone testing)

### Android (install APK now)

1. Open this release on your phone: **[TripBro v1.0.1](https://github.com/Mohanakrishnan02/TripBro-App/releases/latest)**
2. Download **`TripBro-v1.0.1.apk`**
3. Allow install from browser / unknown sources when prompted
4. Open TripBro → demo OTP is always **`123456`**

### iPhone

Apple does **not** allow installing a raw IPA from GitHub the way Android installs an APK. Options:

| Path | How |
| --- | --- |
| **Xcode (device)** | Connect iPhone → open `ios/Runner.xcworkspace` → select your Team → Run |
| **TestFlight** | Archive a signed IPA with an Apple Developer account, then invite testers |
| **Quick check** | Use the same Flutter codebase on a Mac with full Xcode: `flutter run -d <iphone>` |

This repo ships a full **`ios/`** project (deep links `tripbro://`, WhatsApp queries, associated domains for `tripbro.app`) so App Store / TestFlight builds are ready once signing is set up.

## Requirements

- Flutter **3.50+** (Dart 3.14+)
- Android SDK **or** full Xcode (for iPhone builds)

## Run

```bash
flutter pub get
flutter run                 # Android / iOS device or emulator
flutter run -d chrome       # web
flutter test
```

### Release builds

```bash
flutter build apk --release          # Android → build/app/outputs/flutter-apk/app-release.apk
flutter build ipa                    # iPhone (needs Xcode + Apple signing)
```

## Demo sign-in

1. Enter any valid Indian mobile (`6–9` + 9 digits)
2. OTP is always **`123456`** (demo mode until the TripBro API is connected)
3. Set your name and optional SOS contact

## What’s included

| Tab | What you get |
| --- | --- |
| **Plan** | Details → Tickets → Spots → Stay → Food → Rentals → Summary (budget cap, hostel filters, Bro Impact) |
| **Discover** | Bro Circle buddies · Bro Impact skill-for-stay · Wishlist · Open trips |
| **Trips** | Drafts / Upcoming / Past, resume drafts, PDF + WhatsApp share |
| **Me** | Profile, emergency hub (112 / 139 / 1033 / 1363), WhatsApp Sync, language, wipe data |

**Coverage:** pan-India plus international budget favourites (Kathmandu, Bangkok, Colombo, Dubai).

**Stranger trips:** publish `https://tripbro.app/join/CODE` or `tripbro://join/CODE`, share it, others request a seat from Discover → Open trips.

**BroBot AI + WhatsApp Sync:** floating BroBot chat (offline AI). Me → WhatsApp Sync sends Bro Share, day plans, join URLs and SOS from the same Hive data.

## Notes

- TripBro **does not book** tickets or stays — it opens pre-filled booking links.
- Costs are estimates only.
- Real SMS OTP / Google sign-in need the TripBro backend.
