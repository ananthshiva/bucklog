# Bucklog privacy policy

_Last updated: 30 December 2026_

Bucklog keeps your payments on your phone. It has no account, no ads and no
analytics of its own, and there is no Bucklog server: the developer never
receives your data.

## What Bucklog stores on your phone

| What | Where |
|---|---|
| Payments, payees, UPI IDs, tags, notes, budgets, splits and settings | A database encrypted with a key held in the Android Keystore |
| The place of a payment (if you allow location) | The same encrypted database |
| Photos of payments and bills | Bucklog's private app storage, not your gallery |

Android's automatic cloud backup is turned off. Uninstalling Bucklog, or
clearing its data, deletes everything above.

Bucklog never sees your UPI PIN or bank login and never moves money. You always
pay in your own UPI app. It does not read your contacts, SMS or notifications.

## When data leaves your phone

- **When you share it.** Backups (encrypted with your password), CSV exports
  (not encrypted, and they include places) and shared splits go only where you
  send them.
- **When you pay.** The amount or UPI ID is copied to the clipboard so you can
  paste it in your UPI app.
- **Bill scanning.** Google ML Kit scans and reads bills on the phone. It sends
  Google device and app details, an installation identifier, and performance and
  usage statistics. See [ML Kit's data
  disclosure](https://developers.google.com/ml-kit/android-data-disclosure).
- **AI bill splitting.** Off unless the build was set up with a Firebase
  project; the APKs under Releases are not. In a build that has it, the bill's
  text and the instruction you type go to Google's Gemini API, with Firebase App
  Check verifying the app. Google handles them under the [Gemini API
  terms](https://ai.google.dev/gemini-api/terms); on the free tier it may use
  them to improve its products, and people may review them. Leave out anything
  sensitive.
- **The Insights map.** Map images come from OpenStreetMap's servers, which see
  your IP address and the area you are viewing. See the [OSMF privacy
  policy](https://osmfoundation.org/wiki/Privacy_Policy).

## Permissions

Camera (photos of payments and bills) and location (the place of a payment) are
optional, and Bucklog works without them. Internet is used only for the items
above.

## Questions

[Open an issue](https://github.com/ananthshiva/bucklog/issues). Issues are
public, so don't include payment details, UPI IDs or statements.
