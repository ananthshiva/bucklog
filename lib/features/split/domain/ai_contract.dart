/// The AI split contract (Architecture Plan): the app sends the checked bill
/// items and the person's instruction; the model answers in a fixed JSON
/// shape saying who had what. The app does all the arithmetic and treats
/// the answer as untrusted input: anything that doesn't fit is dropped.
library;

import 'split_math.dart';

sealed class AiSplitAnswer {
  const AiSplitAnswer();
}

/// The model couldn't tell from the instruction; ask the person this.
class AiNeedsClarification extends AiSplitAnswer {
  const AiNeedsClarification(this.question);
  final String question;
}

class AiSplitPlan extends AiSplitAnswer {
  const AiSplitPlan({
    required this.people,
    required this.eaters,
    this.headcount,
    this.meKey,
    this.payerKey,
    this.payerIsMe,
  });

  /// Named exceptions only.
  final List<SplitPerson> people;

  /// By item index.
  final Map<int, ItemEaters> eaters;

  /// Null when the instruction gave none; the app asks with a counter.
  final int? headcount;

  /// Set when the person named themselves ("I only had the soup").
  final String? meKey;

  /// Set when the instruction says which named person paid.
  final String? payerKey;
  final bool? payerIsMe;
}

/// Items are sent as I1..In.
String itemId(int index) => 'I${index + 1}';

int? _itemIndex(Object? id, int itemCount) {
  if (id is! String) return null;
  final m = RegExp(r'^I(\d+)$').firstMatch(id.trim());
  final n = m == null ? null : int.tryParse(m.group(1)!);
  if (n == null || n < 1 || n > itemCount) return null;
  return n - 1;
}

const maxHeadcount = 200;

/// Reads the model's JSON. Throws [FormatException] when it isn't the
/// contract at all; otherwise keeps what makes sense.
AiSplitAnswer parseAiSplit(Object? json, {required int itemCount}) {
  if (json is! Map) throw const FormatException('Not an object');
  final question = json['needs_clarification'];
  if (question is String && question.trim().isNotEmpty) {
    return AiNeedsClarification(question.trim());
  }

  final people = <SplitPerson>[];
  final keys = <String>{};
  final labels = <String>{};
  String? meKey;
  for (final p in (json['people'] as List?) ?? const []) {
    if (p is! Map) continue;
    final key = p['key'];
    final label = p['label'];
    if (key is! String || label is! String) continue;
    final k = key.trim();
    final l = label.trim();
    if (k.isEmpty || l.isEmpty || keys.contains(k) || labels.contains(l.toLowerCase())) continue;
    if (k.startsWith('_')) continue; // reserved for the app's own rows
    keys.add(k);
    labels.add(l.toLowerCase());
    final isMe = p['is_me'] == true;
    if (isMe && meKey == null) meKey = k;
    people.add(SplitPerson(k, isMe ? 'You' : _cap(l, 40)));
  }

  final eaters = <int, ItemEaters>{};
  for (final a in (json['assignments'] as List?) ?? const []) {
    if (a is! Map) continue;
    final index = _itemIndex(a['item'], itemCount);
    if (index == null || eaters.containsKey(index)) continue;
    final rule = EaterRule.parse('${a['to']}');
    final listed = {
      for (final k in (a['people'] as List?) ?? const [])
        if (k is String && keys.contains(k.trim())) k.trim(),
    };
    if (rule != EaterRule.everyone && listed.isEmpty) {
      // "named" with nobody, or "everyone except" nobody: both mean everyone
      // would be a guess for the first, so only the second is kept.
      if (rule == EaterRule.everyoneExcept) eaters[index] = const ItemEaters.everyone();
      continue;
    }
    eaters[index] = rule == EaterRule.everyone ? const ItemEaters.everyone() : ItemEaters(rule, listed);
  }

  final hc = json['headcount'];
  int? headcount;
  if (hc is num && hc == hc.roundToDouble() && hc >= 1 && hc <= maxHeadcount) headcount = hc.toInt();
  if (headcount != null && headcount < people.length + (meKey == null ? 1 : 0)) {
    headcount = people.length + (meKey == null ? 1 : 0);
  }

  final paidBy = json['paid_by'];
  String? payerKey;
  bool? payerIsMe;
  if (paidBy == 'me') {
    payerIsMe = true;
  } else if (paidBy is String && keys.contains(paidBy)) {
    payerKey = paidBy;
    payerIsMe = paidBy == meKey;
  }

  return AiSplitPlan(
    people: people,
    eaters: eaters,
    headcount: headcount,
    meKey: meKey,
    payerKey: payerKey,
    payerIsMe: payerIsMe,
  );
}

/// Reads the model's bill-reading JSON into lines. Prices are rupees with
/// up to two decimals in the reply, which models get right more often than
/// paise.
BillLines parseAiBill(Object? json) {
  if (json is! Map) throw const FormatException('Not an object');
  int paise(Object? v) => v is num && v.isFinite && v >= 0 && v < 1e7 ? (v * 100).round() : 0;
  final items = <BillItem>[
    for (final i in (json['items'] as List?) ?? const [])
      if (i is Map && i['name'] is String && (i['name'] as String).trim().isNotEmpty && paise(i['amount']) > 0)
        BillItem(
          name: _cap((i['name'] as String).trim(), 60),
          qty: i['qty'] is num && (i['qty'] as num) >= 1 && (i['qty'] as num) < 1000 ? (i['qty'] as num).round() : 1,
          pricePaise: paise(i['amount']),
        ),
  ];
  final total = json['total'];
  return BillLines(
    items: items,
    taxPaise: paise(json['tax']),
    servicePaise: (paise(json['service_charge']) + paise(json['other_charges'])) - paise(json['discount']),
    totalPaise: total is num && total > 0 ? paise(total) : null,
  );
}

String _cap(String s, int n) => s.length <= n ? s : s.substring(0, n);
