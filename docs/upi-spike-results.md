# UPI handoff spike: results

## Round 1: 4 Dec 2026, Ananth's phone

Raw-QR link each time. **Every attempt was cancelled at the PIN screen**, so no
money moved. (The log says "Went through" because the answers recorded that the
handoff worked, not that a payment was made.)

| App | QR | Amount | Reached PIN screen with amount? | What the app returned on cancel |
|---|---|---|---|---|
| GPay | Personal | ₹200 in QR | Yes | `RESULT_CANCELED`, no data |
| Paytm | Personal (Paytm QR with `mode`, `orgid`, `cust`) | ₹1 added by spike | Yes | `RESULT_OK`, `Status=FAILURE`, `txnId=null` |
| Paytm | Personal | ₹200 in QR | Yes | `RESULT_OK`, `Status=FAILURE`, `txnId=null` |
| Paytm | Merchant (GPay business QR, `mc=5945`, `tr`, `aid`) | ₹1,500 added by spike | Yes | `RESULT_OK`, `Status=FAILURE`, `txnId=null` |
| PhonePe | – | – | – | Not installed on this phone |

### Findings

- **The handoff reaches the PIN screen.** In all 4 attempts the app opened with
  the payee and amount filled in, and no app refused or warned before the PIN.
  This includes a merchant QR with the amount added by the spike.
- **On cancel, the returned data was consistent with what happened.** GPay sent
  "cancelled" and Paytm sent `FAILURE`. Round 1 doesn't show whether success is
  reported correctly, because no payment was completed.
- **Not yet known:** whether payments are declined *after* the PIN. The "U16 /
  risk threshold" declines that developers report happen at that point. Testing
  that needs real ₹1 payments.
- **Detection bug:** the app didn't detect the installed UPI apps (app_version
  was blank). Fixed in 0248c26. Apps are now found both by package name and by a
  `upi://pay` probe.

## Round 2: 4 Dec 2026, real ₹1, new APK (detection fixed)

Personal QR (GPay, `@okicici`, `aid`), no amount in QR, ₹1 added by the spike, raw link.

| App | Version | Result | Returned |
|---|---|---|---|
| GPay | 359.1.1 | Refused / warned | `RESULT_CANCELED`, no data |
| Paytm (×2) | 10.86.13 | Refused / warned | `RESULT_CANCELED`, no data |
| PhonePe | 26.11.13.0 | Would not open the link (`ActivityNotFound` with package set) | – |

- Real payments from Bucklog to a personal QR were refused by both apps:
  GPay said the maximum limit for this payee was reached, and Paytm Protect
  warned the payment might be stopped. Switching to the minimal link didn't help.
- The same friend received ₹1 when paid from GPay's own scanner, so the account
  is fine. The block is on payments started by another app.
- A charity QR got as far as the PIN, then failed after the PIN was entered.
- This matches developer reports that GPay, PhonePe and Paytm block or limit
  intent-launched payments to personal / small payees as an anti-fraud rule.
- A refusal comes back exactly like the user backing out (`RESULT_CANCELED`, no
  data), so the app can't tell the two apart.
- PhonePe is installed and detected, but doesn't answer a `upi://pay` intent
  aimed at its package. It isn't set up on this phone, which explains it.

### Verdict so far

The link handoff doesn't work for personal QRs and small payees, which is a lot
of day-to-day UPI use. The plan's fallback becomes the main path for them:
Bucklog records the payment, copies the UPI ID, opens the UPI app with no link,
and the user pays there (re-scan or paste the UPI ID), then confirms on return.
Round 3 checks whether proper shop QRs still work with the link.

## Still to test (pay ₹1 for real)

- A real shop QR (a store's GPay/PhonePe/Paytm business QR or soundbox QR) with **Pay with**
- **Open app** fallback on the friend's QR: pay inside the app, come back, confirm

- GPay and Paytm: personal QR, and merchant QR with the amount added
- What each app returns after a successful payment
- BHIM and PhonePe (need a phone that has them)
- A dynamic merchant QR with the amount in it, and a signed QR (`sign=`)

## Round 3: 5 Dec 2026, small shop QR (Raju Roy, `@iob`, `mc=5699`, empty `sign`)

Paytm refused it with the minimal link, mode=02 and the `paytmmp://` scheme.
(The spike's raw link for this QR had a duplicate empty `am=`, but the minimal
link didn't, and it was refused too.)

## Scanner probe: 6 Dec 2026

Looking for a way to open each UPI app's own QR scanner. None of these are documented.

| App | Link | Result |
|---|---|---|
| Paytm | `paytmmp://cash_wallet?featuretype=scanner` | **Scanner opened** |
| Paytm | `paytmmp://scan`, `paytmmp://scan_qr` | Some other screen |
| GPay | `tez://upi/scan`, `gpay://upi/scan`, `tez://upi/qr` | App home (Scan button is one tap away) |
| GPay | `tez://scan`, zxing SCAN action | Not handled |
| PhonePe | all guesses | Not handled (PhonePe not set up on this phone) |

Fallback design: Paytm → open its scanner directly with the link above,
checking first that it still resolves; GPay and PhonePe → open the app's home
screen. In every case the UPI ID is copied first, and the user confirms on return.

## Round 4: 6 Dec 2026, plain launch (startActivity, no result)

Same small shop QR (Raju Roy), Paytm. Plain launch refused it with every link:
raw, minimal, minimal + `mc`, no amount (typed inside Paytm), and the
`paytmmp://` scheme. So neither the launch method, the prefilled amount nor
the link format is the cause. Paytm blocks link-started payments to this payee.

## Final verdict

- The one-tap link handoff fails for personal QRs and unsigned shop stickers,
  in GPay and Paytm, with every link and launch variant tried.
- Still untested: a signed business QR (non-empty `sign`), e.g. a chain store's
  GPay/PhonePe/Paytm Business QR.
- Recommended Pay flow: record the payment, copy the UPI ID, then open the UPI
  app (Paytm straight to its scanner, GPay and PhonePe at home) and ask "Did it go
  through?" on return. Keep the link handoff only for signed QRs, with a manual
  switch to try it on any QR.

## Round 5: 6 Dec 2026, image share and camera-style launch (friend's personal QR, ₹1)

| Route | Result |
|---|---|
| **Share QR image (PNG, ACTION_SEND) to GPay** | **Went through** |
| Share QR image to Paytm | Paytm doesn't accept shared images |
| Share QR image to Google Lens | Didn't go through |
| Camera-style link (implicit VIEW, no package, no result) | Refused |

**Breakthrough:** handing GPay the QR as a picture works where every link
failed, for the same personal QR. GPay reads it like its own scan, so the
payment isn't treated as started by another app. The QR was sent unchanged,
with no amount, and the amount was typed in GPay.

Next: the same with the amount inside the QR image, and on a merchant QR.
- PhonePe: sharing the QR image doesn't work (checked by Ananth, 6 Dec).
- PhonePe: none of the guessed scanner links open its scanner (set up, 6 Dec).

## Solution

| App | Pay route | Taps at the counter |
|---|---|---|
| GPay | Share the QR image to GPay (it reads it like its own scan) | One tap in Bucklog, then PIN |
| Paytm | Open Paytm's scanner (`paytmmp://cash_wallet?featuretype=scanner`), scan again | One extra scan |
| PhonePe | Open PhonePe's home screen, tap Scan, scan again | One extra tap and scan |

In every case Bucklog saves the payment as Pending first, copies the UPI ID and
amount, and asks "Did it go through?" on return. GPay is the recommended default.

## Decision (6 Dec 2026)

Ananth chose one uniform flow for every UPI app instead of per-app routes:
Bucklog has no QR scanner. **Pay with UPI** asks for the amount (payee, tags,
note, photo optional), saves the payment as Pending, copies the amount, and
opens the chosen UPI app's home screen. The person scans and pays there, and
Bucklog asks "Did it go through?" on return.

## Round 6: 6 Dec 2026, links fired from Chrome (the Dhyan Pay / web app idea)

A plain web page opened in Chrome, with the friend's QR and Raju Roy's QR at
₹1, sent `upi://`, Chrome `intent://` links aimed at GPay, Paytm and PhonePe,
and each app's own scheme (`tez://`, `paytmmp://`, `phonepe://`). **None went
through**: same refusals as from the app. Launching from a browser doesn't get
around the block, so the open-the-app flow stays.
