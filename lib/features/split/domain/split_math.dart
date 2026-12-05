/// Bill split maths. Plain Dart, no Flutter.
///
/// People are counted individually: [SplitInput.named] people are one each,
/// and everyone else in the headcount is interchangeable. Each item's price
/// is divided equally among the people who had it. Whatever lies between the
/// items and the bill total (tax, service charge, a discount, a misread line
/// the person accepted) is shared in proportion to each person's items. Every
/// amount is whole paise, rows add up to the total exactly, and the leftover
/// paise from rounding go to whoever paid.
library;

import 'package:collection/collection.dart';

class BillItem {
  const BillItem({required this.name, required this.pricePaise, this.qty = 1});

  final String name;
  final int qty;

  /// Line total (qty × rate), not the rate.
  final int pricePaise;

  BillItem copyWith({String? name, int? qty, int? pricePaise}) =>
      BillItem(name: name ?? this.name, qty: qty ?? this.qty, pricePaise: pricePaise ?? this.pricePaise);

  @override
  bool operator ==(Object other) =>
      other is BillItem && other.name == name && other.qty == qty && other.pricePaise == pricePaise;

  @override
  int get hashCode => Object.hash(name, qty, pricePaise);

  @override
  String toString() => 'BillItem($name ×$qty $pricePaise)';
}

/// Bill lines as read: items plus charges and the printed total.
class BillLines {
  const BillLines({
    this.items = const [],
    this.taxPaise = 0,
    this.servicePaise = 0,
    this.totalPaise,
  });

  final List<BillItem> items;
  final int taxPaise;
  final int servicePaise;

  /// The printed total, when one was found.
  final int? totalPaise;

  int get itemsPaise => items.fold(0, (s, i) => s + i.pricePaise);
  int get computedTotalPaise => itemsPaise + taxPaise + servicePaise;

  /// The amount to split: the printed total, or items plus charges.
  int get effectiveTotalPaise => totalPaise ?? computedTotalPaise;

  /// Items plus charges minus the printed total; 0 when there is no total
  /// or no items to compare it with.
  int get mismatchPaise => totalPaise == null || items.isEmpty ? 0 : computedTotalPaise - totalPaise!;

  /// "Items + charges must equal the total within ₹1" (Architecture Plan).
  bool get hasMismatch => mismatchPaise.abs() > 100;

  BillLines copyWith({List<BillItem>? items, int? taxPaise, int? servicePaise, int? Function()? totalPaise}) =>
      BillLines(
        items: items ?? this.items,
        taxPaise: taxPaise ?? this.taxPaise,
        servicePaise: servicePaise ?? this.servicePaise,
        totalPaise: totalPaise == null ? this.totalPaise : totalPaise(),
      );
}

/// Who had an item.
enum EaterRule {
  everyone,
  named,
  everyoneExcept;

  static EaterRule parse(String s) => switch (s) {
    'named' => named,
    'everyone_except' => everyoneExcept,
    _ => everyone,
  };
}

class ItemEaters {
  const ItemEaters.everyone() : rule = EaterRule.everyone, people = const {};
  const ItemEaters(this.rule, this.people);

  final EaterRule rule;

  /// Keys of named people; meaning depends on [rule].
  final Set<String> people;

  @override
  bool operator ==(Object other) =>
      other is ItemEaters && other.rule == rule && const SetEquality<String>().equals(other.people, people);

  @override
  int get hashCode => Object.hash(rule, const SetEquality<String>().hash(people));
}

class SplitPerson {
  const SplitPerson(this.key, this.label);
  final String key;
  final String label;

  @override
  bool operator ==(Object other) => other is SplitPerson && other.key == key && other.label == label;

  @override
  int get hashCode => Object.hash(key, label);
}

/// Who paid the bill.
sealed class Payer {
  const Payer();
}

class PaidByMe extends Payer {
  const PaidByMe();
}

/// Someone else paid. [personKey] is set when they are one of the named
/// people, so the rounding paise land on their row.
class PaidByOther extends Payer {
  const PaidByOther({this.name, this.personKey});
  final String? name;
  final String? personKey;
}

class SplitInput {
  const SplitInput({
    required this.items,
    required this.totalPaise,
    required this.headcount,
    this.named = const [],
    this.eaters = const {},
    this.meKey,
    this.payer = const PaidByMe(),
  });

  final List<BillItem> items;
  final int totalPaise;

  /// Everyone at the table, the person using the app included.
  final int headcount;
  final List<SplitPerson> named;

  /// By item index; an item without an entry was had by everyone.
  final Map<int, ItemEaters> eaters;

  /// The named person who is the user, or null when the user is one of
  /// "everyone else".
  final String? meKey;
  final Payer payer;

  /// The smallest headcount that fits the named people and the user.
  int get minHeadcount => named.length + (meKey == null ? 1 : 0);
}

class SplitRow {
  const SplitRow({
    required this.key,
    required this.label,
    required this.count,
    required this.amountEachPaise,
    required this.isMe,
    required this.basis,
    required this.itemIndexes,
  });

  /// A named person's key, [meKey] or [restKey].
  final String key;
  final String label;
  final int count;
  final int amountEachPaise;
  final bool isMe;

  /// "Pizza, Coke + tax", for the share text.
  final String basis;

  /// Items this row had a part of.
  final List<int> itemIndexes;

  int get totalPaise => amountEachPaise * count;

  static const meKey = '_me';
  static const restKey = '_rest';
}

class SplitResult {
  const SplitResult(this.rows, this.totalPaise);
  final List<SplitRow> rows;
  final int totalPaise;

  SplitRow get me => rows.firstWhere((r) => r.isMe);
  int get mySharePaise => me.amountEachPaise;

  /// What the others owe the user when the user paid.
  int get othersPaise => totalPaise - mySharePaise;
}

class SplitInputException implements Exception {
  const SplitInputException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Works out each person's amount. Throws [SplitInputException] when the
/// input can't be split (no people, a total below zero, an item nobody had).
SplitResult computeSplit(SplitInput input) {
  if (input.totalPaise < 0) throw const SplitInputException('The total can\'t be below zero.');
  if (input.headcount < input.minHeadcount || input.headcount < 1) {
    throw SplitInputException('At least ${input.minHeadcount} people are needed.');
  }
  if (input.meKey != null && !input.named.any((p) => p.key == input.meKey)) {
    throw const SplitInputException('You aren\'t one of the people.');
  }
  final keys = input.named.map((p) => p.key).toSet();
  if (keys.length != input.named.length) throw const SplitInputException('Two people share a name.');

  // People in "the rest": everyone not named. The user is one of them when
  // not named, and gets a row of their own.
  final rest = input.headcount - input.named.length;
  final namedShare = {for (final p in input.named) p.key: 0.0};
  var restEach = 0.0;
  final namedItems = {for (final p in input.named) p.key: <int>[]};
  final restItems = <int>[];

  for (var i = 0; i < input.items.length; i++) {
    final item = input.items[i];
    final e = input.eaters[i] ?? const ItemEaters.everyone();
    final listed = e.people.where(keys.contains).toSet();
    final Set<String> namedEaters;
    final bool restEats;
    switch (e.rule) {
      case EaterRule.everyone:
        namedEaters = keys;
        restEats = true;
      case EaterRule.named:
        namedEaters = listed;
        restEats = false;
      case EaterRule.everyoneExcept:
        namedEaters = keys.difference(listed);
        restEats = true;
    }
    final eaterCount = namedEaters.length + (restEats ? rest : 0);
    if (eaterCount == 0) {
      throw SplitInputException('Nobody is down as having ${item.name}.');
    }
    final each = item.pricePaise / eaterCount;
    for (final k in namedEaters) {
      namedShare[k] = namedShare[k]! + each;
      namedItems[k]!.add(i);
    }
    if (restEats && rest > 0) {
      restEach += each;
      restItems.add(i);
    }
  }

  final itemsTotal = input.items.fold<int>(0, (s, i) => s + i.pricePaise);
  final charges = input.totalPaise - itemsTotal;

  // Scale item shares up (or down) to the total. With no items at all the
  // total is shared equally.
  double scaled(double share) =>
      itemsTotal == 0 ? input.totalPaise / input.headcount : share * input.totalPaise / itemsTotal;

  String basis(List<int> idx) {
    final all = idx.length == input.items.length && input.items.isNotEmpty;
    final what = input.items.isEmpty
        ? 'Equal share'
        : all
        ? 'Share of everything'
        : idx.isEmpty
        ? 'Nothing'
        : idx.map((i) => input.items[i].name).join(', ');
    if (charges == 0 || itemsTotal == 0 || idx.isEmpty) return what;
    return charges > 0 ? '$what + tax & charges' : '$what, less discount';
  }

  final rows = <SplitRow>[];
  for (final p in input.named) {
    rows.add(
      SplitRow(
        key: p.key,
        label: p.label,
        count: 1,
        amountEachPaise: (scaled(namedShare[p.key]!) + 1e-9).floor(),
        isMe: p.key == input.meKey,
        basis: basis(namedItems[p.key]!),
        itemIndexes: namedItems[p.key]!,
      ),
    );
  }
  final restEachPaise = rest > 0 ? (scaled(restEach) + 1e-9).floor() : 0;
  var restCount = rest;
  if (input.meKey == null) {
    rows.insert(
      0,
      SplitRow(
        key: SplitRow.meKey,
        label: 'You',
        count: 1,
        amountEachPaise: restEachPaise,
        isMe: true,
        basis: basis(restItems),
        itemIndexes: restItems,
      ),
    );
    restCount -= 1;
  }
  if (restCount > 0) {
    rows.add(
      SplitRow(
        key: SplitRow.restKey,
        label: 'Everyone else',
        count: restCount,
        amountEachPaise: restEachPaise,
        isMe: false,
        basis: basis(restItems),
        itemIndexes: restItems,
      ),
    );
  }

  // Leftover paise from rounding down go to the payer's row: theirs if they
  // have one to themselves, otherwise the user's.
  final assigned = rows.fold<int>(0, (s, r) => s + r.totalPaise);
  final leftover = input.totalPaise - assigned;
  if (leftover != 0) {
    final payerKey = switch (input.payer) {
      PaidByMe() => rows.firstWhere((r) => r.isMe).key,
      PaidByOther(:final personKey) when personKey != null && keys.contains(personKey) => personKey,
      PaidByOther() => rows.firstWhere((r) => r.isMe).key,
    };
    final i = rows.indexWhere((r) => r.key == payerKey);
    final r = rows[i];
    rows[i] = SplitRow(
      key: r.key,
      label: r.label,
      count: r.count,
      amountEachPaise: r.amountEachPaise + leftover,
      isMe: r.isMe,
      basis: r.basis,
      itemIndexes: r.itemIndexes,
    );
  }
  return SplitResult(List.unmodifiable(rows), input.totalPaise);
}
