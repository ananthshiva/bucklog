# Bucklog

Android app (Flutter) that sits in front of UPI apps. This repo currently holds
**step 1 of the build order: the UPI handoff spike**, a bare app that scans a UPI
QR and opens GPay, PhonePe, Paytm (and BHIM) with the amount filled in, then
records what comes back. It decides whether the core idea works on real phones.

## What the spike does

- **Scan** a UPI QR with the live camera (`mobile_scanner`), **from the gallery**
  (`image_picker` + ML Kit), or **paste** a `upi://pay` link.
- Parses `pa`, `pn`, `mc`, `am`, `tr`, `sign` and rejects anything that isn't
  `upi://pay` ("This isn't a UPI payment QR").
- Builds the link exactly as the Architecture Plan says: the **raw QR unchanged**;
  only when the QR has no amount, `am` (and `cu=INR` if missing) is appended.
  A second **"Minimal link"** variant (just `pa`, `pn`, `am`, `cu`) is there for
  comparison only.
- Opens the link with `ACTION_VIEW` targeted at each app's package, or the Android
  chooser. Package names: GPay `com.google.android.apps.nbu.paisa.user`,
  PhonePe `com.phonepe.app`, Paytm `net.one97.paytm`, BHIM `in.org.npci.upiapp`.
- Saves the attempt as **Pending before leaving**, then on return records what
  the UPI app sent back (result code and every extra, e.g. `response`,
  `Status`, `txnId`) and asks **Did it go through?** Unanswered attempts are
  asked about again on the next launch.
- **Test matrix** screen: apps × (merchant/personal QR) × (amount in QR / added),
  with a CSV you can copy or share.

The launch uses a small Kotlin `MethodChannel` (`MainActivity.kt`) with
`startActivityForResult` instead of `android_intent_plus`, because the spike
needs to see the returned data. The real app ignores that data (it is
unreliable) and can use `android_intent_plus` as planned.

## Getting the APK

Every push to `main` runs **Actions → Build APK**. Open the latest run and
download the `bucklog-upi-spike-apk` artifact, unzip, and install
`app-release.apk` on the phone (allow installs from unknown sources).

Or build locally: `flutter build apk --release`.

## Running the handoff matrix

From the Architecture Plan's testing strategy. Pay **₹1** each time.

| QR | Amount | GPay | PhonePe | Paytm | BHIM |
|---|---|---|---|---|---|
| Merchant (shop's static QR, `mc` ≠ 0000) | in QR (dynamic QR) | | | | |
| Merchant | not in QR (typed in the spike) | | | | |
| Personal (a friend's QR) | in QR (request a specific amount) | | | | |
| Personal | not in QR | | | | |

For each cell: tap **Pay with …**, see what the UPI app shows (amount
prefilled? locked? warning like "U16 / risk threshold exceeded" or
"payment declined for security reasons"?), pay or back out, return, answer the
sheet, and put any error text in the note. If a combination is refused with
the raw QR, try the **Minimal link** for that cell too.

Then share the CSV from the Test matrix screen.

## Tests

`flutter test` covers QR parsing and link building (`test/upi_qr_test.dart`).
