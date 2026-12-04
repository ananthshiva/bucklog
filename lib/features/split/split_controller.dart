import 'package:flutter/foundation.dart';

import '../../core/data/split_repository.dart';
import 'domain/ai_contract.dart';
import 'domain/split_math.dart';

enum SplitStep { bill, items, instruction, review }

/// Where the AI stands for this split.
enum AiState {
  /// Not tried yet.
  idle,
  working,

  /// Answered; the review shows its plan.
  done,

  /// The build has no AI configuration.
  notSetUp,

  /// Today's 20 AI splits are used.
  capped,

  /// Offline, timed out or refused; [SplitController.aiProblem] says which.
  failed,
}

/// The split being worked on, from bill to review. The person is always a
/// named person ([meKey]) internally, so "You" can be left out of an item
/// like anyone else; everyone not named is one interchangeable group.
class SplitController extends ChangeNotifier {
  SplitController({required DateTime now, this.paymentId, this._paymentAmountPaise, String? paymentTitle})
    : paidAt = now,
      title = paymentTitle ?? '';

  static const meKey = 'ME';

  final int? paymentId;
  final int? _paymentAmountPaise;
  DateTime paidAt;

  SplitStep step = SplitStep.bill;
  String title;

  // ------------------------------------------------------------------ bill
  String? photoPath;
  List<String> ocrRows = const [];
  BillLines lines = const BillLines();
  bool mismatchAccepted = false;

  // ----------------------------------------------------------- instruction
  String instruction = '';
  final List<({String question, String answer})> followUps = [];
  String? clarification;
  AiState ai = AiState.idle;
  String? aiProblem;

  /// True once this split has used one of the day's AI splits, so reading
  /// the bill and working out the split count once.
  bool aiCounted = false;

  // ---------------------------------------------------------------- review
  List<SplitPerson> people = const [SplitPerson(meKey, 'You')];
  Map<int, ItemEaters> eaters = const {};
  int headcount = 2;

  /// True when the AI gave a headcount (or the person set one).
  bool headcountKnown = false;
  bool iPaid = true;
  String payerName = '';

  /// Named person who paid, when someone else did and they are named.
  String? payerKey;
  List<int> tagIds = const [];

  bool get fromPayment => paymentId != null;

  /// What gets split: the printed total, items plus charges, or the payment.
  int get totalPaise {
    final printed = lines.totalPaise;
    if (printed != null && printed > 0) return printed;
    final computed = lines.computedTotalPaise;
    if (computed > 0) return computed;
    return _paymentAmountPaise ?? 0;
  }

  List<SplitPerson> get others => people.where((p) => p.key != meKey).toList();
  int get restCount => headcount - people.length;
  int get minHeadcount => people.length;

  void go(SplitStep s) {
    step = s;
    notifyListeners();
  }

  // ------------------------------------------------------------------ bill

  void setBill({required String? photoPath, required List<String> rows, required BillLines lines}) {
    this.photoPath = photoPath;
    ocrRows = rows;
    setLines(lines);
  }

  void setLines(BillLines l) {
    lines = l;
    mismatchAccepted = false;
    // Items changed, so earlier assignments may point at the wrong ones.
    eaters = {
      for (final e in eaters.entries)
        if (e.key < l.items.length) e.key: e.value,
    };
    notifyListeners();
  }

  /// No photo: start from the payment's amount, or nothing.
  void startByHand() {
    final amount = _paymentAmountPaise;
    setLines(BillLines(totalPaise: amount));
  }

  void updateItem(int index, BillItem item) =>
      setLines(lines.copyWith(items: [...lines.items]..[index] = item));

  void addItem(BillItem item) => setLines(lines.copyWith(items: [...lines.items, item]));

  void removeItem(int index) {
    final items = [...lines.items]..removeAt(index);
    // Shift assignments after the removed item down by one.
    final shifted = <int, ItemEaters>{
      for (final e in eaters.entries)
        if (e.key < index) e.key: e.value else if (e.key > index) e.key - 1: e.value,
    };
    eaters = shifted;
    lines = lines.copyWith(items: items);
    mismatchAccepted = false;
    notifyListeners();
  }

  void setCharges({int? taxPaise, int? servicePaise, int? Function()? totalPaise}) =>
      setLines(lines.copyWith(taxPaise: taxPaise, servicePaise: servicePaise, totalPaise: totalPaise));

  void acceptMismatch() {
    mismatchAccepted = true;
    notifyListeners();
  }

  // ----------------------------------------------------------- instruction

  void setInstruction(String s) {
    instruction = s;
  }

  void setAi(AiState s, [String? problem]) {
    ai = s;
    aiProblem = problem;
    notifyListeners();
  }

  void askBack(String question) {
    clarification = question;
    ai = AiState.idle;
    notifyListeners();
  }

  void answer(String text) {
    final q = clarification;
    if (q == null) return;
    followUps.add((question: q, answer: text.trim()));
    clarification = null;
    notifyListeners();
  }

  /// Takes the AI's plan into the review.
  void applyPlan(AiSplitPlan plan) {
    final aiMe = plan.meKey;
    final named = <SplitPerson>[const SplitPerson(meKey, 'You')];
    final keyMap = <String, String>{};
    for (final p in plan.people) {
      if (p.key == aiMe) {
        keyMap[p.key] = meKey;
        continue;
      }
      keyMap[p.key] = p.key;
      named.add(p);
    }
    people = named;
    eaters = {
      for (final e in plan.eaters.entries)
        e.key: ItemEaters(e.value.rule, {for (final k in e.value.people) keyMap[k] ?? k}),
    };
    final hc = plan.headcount;
    headcountKnown = hc != null;
    headcount = (hc ?? (people.length + 1)).clamp(people.length, maxHeadcount);
    if (plan.payerIsMe == true) {
      if (!fromPayment) iPaid = true;
    } else if (plan.payerKey != null && !fromPayment) {
      iPaid = false;
      payerKey = keyMap[plan.payerKey];
      payerName = people.firstWhere((p) => p.key == payerKey, orElse: () => const SplitPerson('', '')).label;
    }
    ai = AiState.done;
    step = SplitStep.review;
    notifyListeners();
  }

  /// Split equally, everyone had everything; the person adjusts by hand.
  void startManual() {
    people = const [SplitPerson(meKey, 'You')];
    eaters = const {};
    if (!headcountKnown) headcount = headcount.clamp(2, maxHeadcount);
    step = SplitStep.review;
    notifyListeners();
  }

  // ---------------------------------------------------------------- review

  void setHeadcount(int n) {
    headcount = n.clamp(minHeadcount, maxHeadcount);
    headcountKnown = true;
    notifyListeners();
  }

  String? addPerson(String label) {
    final l = label.trim();
    if (l.isEmpty) return 'Type a name';
    if (people.any((p) => p.label.toLowerCase() == l.toLowerCase()) || l.toLowerCase() == 'you') {
      return '$l is already here';
    }
    var n = people.length;
    String key;
    do {
      key = 'N${n++}';
    } while (people.any((p) => p.key == key));
    people = [...people, SplitPerson(key, l)];
    if (headcount < people.length) headcount = people.length;
    notifyListeners();
    return null;
  }

  String? renamePerson(String key, String label) {
    final l = label.trim();
    if (l.isEmpty) return 'Type a name';
    if (people.any((p) => p.key != key && p.label.toLowerCase() == l.toLowerCase())) return '$l is already here';
    people = [for (final p in people) p.key == key ? SplitPerson(key, l) : p];
    if (payerKey == key) payerName = l;
    notifyListeners();
    return null;
  }

  /// The person joins "everyone else" again.
  void removePerson(String key) {
    if (key == meKey) return;
    people = people.where((p) => p.key != key).toList();
    eaters = {
      for (final e in eaters.entries)
        e.key: switch (e.value.rule) {
          EaterRule.everyone => e.value,
          EaterRule.named when e.value.people.length == 1 && e.value.people.contains(key) =>
            // Nobody named is left on it: the rest had it.
            const ItemEaters(EaterRule.everyoneExcept, {meKey}),
          _ => ItemEaters(e.value.rule, e.value.people.difference({key})),
        },
    };
    if (payerKey == key) payerKey = null;
    notifyListeners();
  }

  /// Who had [index]: named keys plus whether "everyone else" did.
  ({Set<String> named, bool rest}) eatersOf(int index) {
    final e = eaters[index] ?? const ItemEaters.everyone();
    final all = people.map((p) => p.key).toSet();
    return switch (e.rule) {
      EaterRule.everyone => (named: all, rest: true),
      EaterRule.named => (named: e.people.intersection(all), rest: false),
      EaterRule.everyoneExcept => (named: all.difference(e.people), rest: true),
    };
  }

  void setEaters(int index, {required Set<String> named, required bool rest}) {
    final all = people.map((p) => p.key).toSet();
    final ItemEaters e;
    if (rest) {
      final missing = all.difference(named);
      e = missing.isEmpty ? const ItemEaters.everyone() : ItemEaters(EaterRule.everyoneExcept, missing);
    } else {
      e = ItemEaters(EaterRule.named, named.intersection(all));
    }
    eaters = {...eaters, index: e};
    notifyListeners();
  }

  void setPaidByMe(bool me) {
    iPaid = me;
    if (me) payerKey = null;
    notifyListeners();
  }

  void setPayer({String? name, String? key}) {
    payerName = name ?? payerName;
    payerKey = key;
    notifyListeners();
  }

  void setTitle(String t) => title = t;

  void toggleTag(int id) {
    tagIds = tagIds.contains(id) ? (tagIds.toList()..remove(id)) : [...tagIds, id];
    notifyListeners();
  }

  // ----------------------------------------------------------------- maths

  Payer get payer => iPaid ? const PaidByMe() : PaidByOther(name: payerName.trim(), personKey: payerKey);

  SplitInput get input => SplitInput(
    items: lines.items,
    totalPaise: totalPaise,
    headcount: headcount,
    named: people,
    eaters: eaters,
    meKey: meKey,
    payer: payer,
  );

  /// The split as it stands, or why it can't be worked out yet.
  ({SplitResult? result, String? problem}) get preview {
    if (totalPaise <= 0) return (result: null, problem: 'Add the bill total first.');
    try {
      return (result: computeSplit(input), problem: null);
    } on SplitInputException catch (e) {
      return (result: null, problem: e.message);
    }
  }

  SplitDraft draft(SplitResult result) => SplitDraft(
    title: title,
    lines: lines.items.isEmpty && lines.totalPaise == null ? BillLines(totalPaise: totalPaise) : lines,
    result: result,
    headcount: headcount,
    payer: payer,
    paidAt: paidAt,
    paymentId: paymentId,
    photoPath: photoPath,
    ocrText: ocrRows.isEmpty ? null : ocrRows.join('\n'),
    instruction: instruction,
    tagIds: tagIds,
    mismatchAccepted: mismatchAccepted,
  );
}
