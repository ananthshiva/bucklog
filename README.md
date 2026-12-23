# Bucklog

Android app (Flutter) that sits in front of your UPI apps: tap Pay with UPI, type
the amount, scan and pay in your own UPI app, and Bucklog remembers what the payment was for (tags, note, photo,
place). Budgets per tag, a Pending list for anything unexplained, analysis by tag
and merchant, and bill splitting. All data stays on the phone.

Specs: *Bucklog: Product Spec* and *Bucklog: Architecture Plan*. UPI handoff spike
findings: [docs/upi-spike-results.md](docs/upi-spike-results.md) (the spike app
itself is in git history before this rewrite).

## Layout

```
lib/
  app/        bootstrap (encrypted DB), router, tab shell, providers
  core/       theme + design tokens, shared widgets, money, domain rules, db, repositories
  features/   pay, home, pending, history, budgets, settings, insights, split
  services/   upi (apps + swappable handoff), camera, location, storage
```

Screens read Riverpod providers; repositories own the Drift database; domain
rules (money, budgets, QR parsing, tag suggestion, CSV) are plain Dart with tests.

## UPI handoff

`services/upi/payment_handoff.dart` holds the handoff as a strategy:

- **LinkHandoff** (default): the raw QR as a `upi://pay` link, only `am` (and
  `cu`) added when the QR has no amount.
- **OpenAppHandoff**: copies the UPI ID and opens the UPI app; the person pays
  there ("Pay inside GPay instead" on the payment screen).

`HandoffPolicy` picks one; change it there when the handoff tests settle. The
payment is saved as Pending before the UPI app opens, and Bucklog always asks
"Did it go through?" when the person comes back. The UPI app's own result is
never trusted.

## Data

SQLite via Drift, encrypted with SQLite3 Multiple Ciphers (`hooks` in
`pubspec.yaml`). The random 32-byte key is kept by flutter_secure_storage
(Android Keystore). Photos are JPEGs in app-private storage. Android auto-backup
is off. After changing `lib/core/db/tables.dart`, run
`dart run build_runner build` and commit `database.g.dart`.

## Building

Pull requests run analyze and tests. Every push to `main`, and **Actions → Build
APK → Run workflow** on any branch, also builds signed release APKs for
side-loading and publishes them under **Releases** as `v<version>-<run
number>`: a full release from `main`, a pre-release from other branches. The
version comes from `pubspec.yaml`. Open the newest release and install `app-arm64-v8a-release.apk` (the right one for
almost every phone; `armeabi-v7a` is for old 32-bit phones).

APKs are signed with one permanent key, so a new build installs over the old one
and keeps its data. The build reads it from two repository secrets:
`SIGNING_KEY_BASE64` (the PKCS12 keystore, base64, key alias `bucklog`) and
`SIGNING_KEY_PASSWORD`. Keep a copy of the key outside GitHub: secrets can't be
read back, and without the key updates need an uninstall. Local release builds
use the debug key.

## Screenshots for design review

`flutter test tool/screenshots --update-goldens` renders the main screens with
demo data into `tool/screenshots/out/`.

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
