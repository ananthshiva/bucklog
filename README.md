# Bucklog

Android app (Flutter) that sits in front of your UPI apps: scan a QR, pay in your
own UPI app, and Bucklog remembers what the payment was for (tags, note, photo,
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

Every push to `main` and every pull request runs **Actions → Build APK**
(analyze, test, release APK signed with the debug key for side-loading). Download
the `bucklog-apk` artifact from the run.

## Screenshots for design review

`flutter test tool/screenshots --update-goldens` renders the main screens with
demo data into `tool/screenshots/out/`.
