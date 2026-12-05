/// Tag suggestion for the payment screen (Architecture Plan, QR parsing):
/// the payee's last tag → the merchant category code → none.
library;

/// Merchant category codes (ISO 18245) mapped to starter tag names.
/// Only codes common on Indian UPI merchant QRs are listed; anything else
/// falls through to no suggestion.
const Map<String, String> merchantCodeTagNames = {
  // Groceries
  '5411': 'Groceries', '5422': 'Groceries', '5441': 'Groceries',
  '5451': 'Groceries', '5462': 'Food', '5499': 'Groceries',
  // Food
  '5811': 'Food', '5812': 'Food', '5813': 'Food', '5814': 'Food',
  // Transport
  '4111': 'Transport', '4121': 'Transport', '4131': 'Transport',
  '4789': 'Transport', '5541': 'Transport', '5542': 'Transport',
  '7523': 'Transport', '4784': 'Transport',
  // Shopping
  '5311': 'Shopping', '5331': 'Shopping', '5399': 'Shopping',
  '5611': 'Shopping', '5621': 'Shopping', '5631': 'Shopping',
  '5651': 'Shopping', '5661': 'Shopping', '5691': 'Shopping',
  '5699': 'Shopping', '5732': 'Shopping', '5734': 'Shopping',
  '5945': 'Shopping', '5947': 'Shopping', '5999': 'Shopping',
  '5200': 'Shopping', '5251': 'Shopping', '5712': 'Shopping',
  // Bills
  '4812': 'Bills', '4814': 'Bills', '4899': 'Bills', '4900': 'Bills',
  '6300': 'Bills', '8211': 'Bills', '8220': 'Bills', '8299': 'Bills',
  // Health
  '5912': 'Health', '8011': 'Health', '8021': 'Health', '8062': 'Health',
  '8071': 'Health', '8099': 'Health', '5122': 'Health',
  // Entertainment
  '7832': 'Entertainment', '7841': 'Entertainment', '7922': 'Entertainment',
  '7991': 'Entertainment', '7996': 'Entertainment', '7997': 'Entertainment',
  '5815': 'Entertainment', '5816': 'Entertainment', '5817': 'Entertainment',
};

/// Picks the suggested tag id. [tagIdByName] maps lower-cased names of
/// active tags to ids.
int? suggestTagId({
  required int? payeeLastTagId,
  required String? merchantCode,
  required Map<String, int> tagIdByName,
  required Set<int> activeTagIds,
}) {
  if (payeeLastTagId != null && activeTagIds.contains(payeeLastTagId)) {
    return payeeLastTagId;
  }
  final name = merchantCode == null ? null : merchantCodeTagNames[merchantCode];
  if (name == null) return null;
  return tagIdByName[name.toLowerCase()];
}
