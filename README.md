# Bucklog

An Android app (Flutter) that remembers what your UPI payments were for. Tap
**Pay with UPI**, type the amount, then scan and pay in your own UPI app. Bucklog
keeps the tags, note, photo and place.

<p>
  <img src="docs/screenshots/home.png" width="24%" alt="Home: spending this month, payments that need an answer, and budgets">
  <img src="docs/screenshots/pay.png" width="24%" alt="Payment screen: amount, tags and note">
  <img src="docs/screenshots/insights.png" width="24%" alt="Insights: spending by tag">
  <img src="docs/screenshots/split.png" width="24%" alt="A bill split between friends">
</p>

_Screenshots show made-up demo data._

- Monthly budgets per tag, with a warning before you go over
- A Pending list for anything unconfirmed or unexplained
- Insights by tag, merchant, time and place
- Bill splitting, by hand or with AI
- Statement import from Paytm, PhonePe and Google Pay
- App lock, encrypted backup and CSV export

## Install

Download `app-arm64-v8a-release.apk` from the [latest
release](https://github.com/ananthshiva/bucklog/releases/latest) and open it on
your phone. (`armeabi-v7a` is for old 32-bit phones.)

## Privacy

Your payments stay on your phone, in an encrypted database. There is no account,
no ads and no Bucklog server. A few features do contact Google or OpenStreetMap:
[PRIVACY.md](PRIVACY.md) says which, and what they send.

## Layout

```
lib/
  app/        bootstrap (encrypted DB), router, tab shell, providers
  core/       theme + design tokens, shared widgets, money, domain rules, db, repositories
  features/   pay, home, pending, history, budgets, insights, split, import,
              settings, lock, onboarding
  services/   upi (apps + swappable handoff), camera, location, storage, backup,
              ocr, pdf, ai, security
```

Screens read Riverpod providers; repositories own the Drift database; domain
rules (money, budgets, QR parsing, tag suggestion, CSV) are plain Dart with tests.

## UPI handoff

GPay and Paytm refuse payments that another app starts with a `upi://pay` link
for personal and small-shop payees ([test results](docs/upi-spike-results.md)).
So Bucklog saves the payment as Pending, copies the amount (or the UPI ID, when
known) and opens the UPI app's home screen. The person scans and pays there, and
Bucklog asks "Did it go through?" when they come back. The UPI app's own result
is never trusted.

`services/upi/payment_handoff.dart` holds this as a strategy: `OpenAppHandoff` is
used for every payment, and `LinkHandoff` is kept in case links start working.
`HandoffPolicy` picks one.

## Data

SQLite via Drift, encrypted with SQLite3 Multiple Ciphers (`hooks` in
`pubspec.yaml`). The random 32-byte key is kept by flutter_secure_storage
(Android Keystore). Photos are JPEGs in app-private storage. Android auto-backup
is off. After changing `lib/core/db/tables.dart`, run
`dart run build_runner build` and commit `database.g.dart`.

## Building

With Flutter 3.50.1:

```
flutter pub get
flutter test
flutter run
```

Local release builds use the debug key.

Pull requests run analyze and tests. Every push to `main`, and **Actions → Build
APK → Run workflow** on any branch, also builds signed APKs and publishes them
under **Releases** as `v<version>-<run number>`: a full release from `main`, a
pre-release from other branches. The version comes from `pubspec.yaml`.

APKs are signed with one permanent key, so a new build installs over the old one
and keeps its data. The build reads it from two repository secrets:
`SIGNING_KEY_BASE64` (the PKCS12 keystore, base64, key alias `bucklog`) and
`SIGNING_KEY_PASSWORD`. Never commit the keystore, and keep a copy outside
GitHub: secrets can't be read back, and without the key updates need an uninstall.

## Screenshots for design review

`flutter test tool/screenshots --update-goldens` renders the main screens with
demo data into `tool/screenshots/out/`. The README's are copies in
`docs/screenshots/`.

## AI bill splitting (optional)

Bill splitting works without any setup: bills are read on the phone and split
by hand. To let Gemini work out who had what, build with a Firebase project
(Firebase is used only as a gatekeeper to Gemini, with App Check):

1. Create a Firebase project, add the Android app `app.bucklog` with its SHA-256.
2. Enable Firebase AI Logic with the Gemini Developer API.
3. Enable App Check with Play Integrity and enforce it for AI Logic. For debug
   builds, register the debug token the app prints to logcat.
4. Put the Android app's settings in `firebase.json` (keep it out of git):

   ```json
   {
     "FIREBASE_API_KEY": "...",
     "FIREBASE_APP_ID": "1:...:android:...",
     "FIREBASE_PROJECT_ID": "...",
     "FIREBASE_SENDER_ID": "...",
     "GEMINI_MODEL": "gemini-2.5-flash-lite"
   }
   ```

5. `flutter build apk --dart-define-from-file=firebase.json`

AI splits are capped at 20 per device per day; past that, and whenever the AI
can't be reached within 15 seconds, the same review screen is used by hand.

The bill's text and the typed instruction then go to Google. On the Gemini API's
free tier Google may use them to improve its products, so use a paid tier if you
give the build to other people, and tell them.

## Licence

Copyright © 2026 ananthshiva. All rights reserved. The code is public to read, but
no licence is given to reuse, change or distribute it. Parts by others keep their
own licences:

- The Manrope font is under the [SIL Open Font License 1.1](assets/fonts/OFL.txt).
- Packages are listed with their licences in the app under **Settings →
  Open-source licences**. Google ML Kit is closed source, under [Google's
  terms](https://developers.google.com/ml-kit/terms).
- Map data is © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright).

Bucklog is an independent project. It is not affiliated with or endorsed by NPCI,
Google Pay, PhonePe, Paytm or any bank; their names belong to their owners.
