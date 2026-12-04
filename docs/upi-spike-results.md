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

## Still to test (pay ₹1 for real, to a friend or a shop you trust)

- GPay and Paytm: personal QR, and merchant QR with the amount added
- What each app returns after a successful payment
- BHIM and PhonePe (need a phone that has them)
- A dynamic merchant QR with the amount in it, and a signed QR (`sign=`)
