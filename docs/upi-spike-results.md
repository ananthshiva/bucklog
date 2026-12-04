# UPI handoff spike: results

Round 1, 4 Dec 2026, Ananth's phone. Raw-QR link in every case.

| App | QR | Amount | Paid? | What the app returned |
|---|---|---|---|---|
| GPay | Personal | ₹200 in QR | Yes | `RESULT_CANCELED`, no data |
| Paytm | Personal (Paytm QR with `mode`, `orgid`, `cust`) | ₹1 added by spike | Yes | `RESULT_OK`, `Status=FAILURE`, `txnId=null` |
| Paytm | Personal | ₹200 in QR | Yes | `RESULT_OK`, `Status=FAILURE`, `txnId=null` |
| Paytm | Merchant (GPay business QR, `mc=5945`, `tr`, `aid`) | ₹1,500 added by spike | Yes | `RESULT_OK`, `Status=FAILURE`, `txnId=null` |
| PhonePe | – | – | – | Not installed on this phone (launch error expected) |

## Findings

- **Handoff works.** All 4 payments that were tried went through. The amount was
  filled in every time, and no app refused or warned.
- **Appending `am` to a merchant QR worked.** Paytm accepted a GPay business QR
  with `tr` and `aid` plus the amount the spike added.
- **The returned data can't be trusted.** GPay reported "cancelled" for a
  successful payment, and Paytm reported `FAILURE` for all 3 successful payments.
  This confirms the plan: ignore the result and always ask "Did it go through?".
- **Detection bug:** the app didn't detect the installed UPI apps (app_version
  was blank). Fixed in 0248c26. Apps are now found both by package name and by a
  `upi://pay` probe.

## Not tested yet

- GPay with a merchant QR, and with the amount added by the spike
- PhonePe and BHIM (need a phone that has them)
- A dynamic merchant QR with the amount in it, and a signed QR (`sign=`)
