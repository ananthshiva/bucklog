import 'package:bucklog/features/split/domain/split_math.dart';
import 'package:flutter_test/flutter_test.dart';

int sum(SplitResult r) => r.rows.fold(0, (s, x) => s + x.totalPaise);

void main() {
  test('equal split of a round bill', () {
    final r = computeSplit(const SplitInput(items: [], totalPaise: 120000, headcount: 4));
    expect(r.rows.map((x) => (x.label, x.count, x.amountEachPaise)), [('You', 1, 30000), ('Everyone else', 3, 30000)]);
    expect(r.mySharePaise, 30000);
    expect(r.othersPaise, 90000);
  });

  test('rounding paise go to the payer, totals exact', () {
    final r = computeSplit(const SplitInput(items: [], totalPaise: 100000, headcount: 3));
    expect(sum(r), 100000);
    expect(r.me.amountEachPaise, 33334);
    expect(r.rows.last.amountEachPaise, 33333);

    final other = computeSplit(
      const SplitInput(
        items: [],
        totalPaise: 100000,
        headcount: 3,
        named: [SplitPerson('P1', 'Rahul')],
        payer: PaidByOther(name: 'Rahul', personKey: 'P1'),
      ),
    );
    expect(sum(other), 100000);
    expect(other.rows.firstWhere((x) => x.key == 'P1').amountEachPaise, 33334);
    expect(other.me.amountEachPaise, 33333);
  });

  test('spec example: no drinks for Rahul, pizza only for Shreya, tax in proportion', () {
    const items = [
      BillItem(name: 'Pizza', pricePaise: 60000),
      BillItem(name: 'Pasta', pricePaise: 100000),
      BillItem(name: 'Beer', qty: 10, pricePaise: 300000),
    ];
    final r = computeSplit(
      const SplitInput(
        items: items,
        totalPaise: 483000, // 4600 items + 230 tax (5%)
        headcount: 12,
        named: [SplitPerson('P1', 'Rahul'), SplitPerson('P2', 'Shreya')],
        eaters: {
          0: ItemEaters.everyone(),
          1: ItemEaters(EaterRule.everyoneExcept, {'P2'}),
          2: ItemEaters(EaterRule.everyoneExcept, {'P1', 'P2'}),
        },
      ),
    );
    expect(sum(r), 483000);
    final shreya = r.rows.firstWhere((x) => x.label == 'Shreya');
    // Pizza ₹600 / 12 = ₹50, plus 5% = ₹52.50
    expect(shreya.amountEachPaise, 5250);
    expect(shreya.basis, 'Pizza + tax & charges');
    final rahul = r.rows.firstWhere((x) => x.label == 'Rahul');
    // ₹50 pizza + ₹1000/11 pasta = ₹140.909… × 1.05 = ₹147.95
    expect(rahul.amountEachPaise, 14795);
    final rest = r.rows.firstWhere((x) => x.key == SplitRow.restKey);
    expect(rest.count, 9);
    expect(rest.basis, 'Share of everything + tax & charges');
    expect(r.me.amountEachPaise - rest.amountEachPaise, inInclusiveRange(0, 20));
  });

  test('a named person who is me gets the leftovers when I paid', () {
    final r = computeSplit(
      const SplitInput(
        items: [BillItem(name: 'Soup', pricePaise: 10000), BillItem(name: 'Thali', pricePaise: 90001)],
        totalPaise: 100001,
        headcount: 4,
        named: [SplitPerson('P1', 'You')],
        meKey: 'P1',
        eaters: {0: ItemEaters(EaterRule.named, {'P1'}), 1: ItemEaters(EaterRule.everyoneExcept, {'P1'})},
      ),
    );
    expect(r.rows.length, 2);
    expect(r.me.amountEachPaise, 10001);
    expect(r.rows.last.count, 3);
    expect(sum(r), 100001);
    // 90001 / 3 = 30000.33 → 30000 each, 1 paisa to me.
    expect(r.rows.last.amountEachPaise, 30000);
  });

  test('discounts lower everyone in proportion', () {
    final r = computeSplit(
      const SplitInput(
        items: [BillItem(name: 'A', pricePaise: 30000), BillItem(name: 'B', pricePaise: 10000)],
        totalPaise: 36000,
        headcount: 2,
        named: [SplitPerson('P1', 'Asha')],
        eaters: {0: ItemEaters(EaterRule.named, {'P1'}), 1: ItemEaters(EaterRule.everyoneExcept, {'P1'})},
      ),
    );
    expect(r.rows.firstWhere((x) => x.label == 'Asha').amountEachPaise, 27000);
    expect(r.me.amountEachPaise, 9000);
    expect(r.me.basis, 'B, less discount');
  });

  test('rejects impossible input', () {
    expect(
      () => computeSplit(
        const SplitInput(
          items: [BillItem(name: 'Wine', pricePaise: 100)],
          totalPaise: 100,
          headcount: 2,
          eaters: {0: ItemEaters(EaterRule.named, {})},
        ),
      ),
      throwsA(isA<SplitInputException>()),
    );
    expect(
      () => computeSplit(
        const SplitInput(items: [], totalPaise: 100, headcount: 1, named: [SplitPerson('P1', 'A')]),
      ),
      throwsA(isA<SplitInputException>()),
    );
  });

  test('sums stay exact over many awkward bills', () {
    for (var total = 1; total < 5000; total += 37) {
      for (var hc = 1; hc < 9; hc++) {
        final r = computeSplit(
          SplitInput(
            items: [BillItem(name: 'X', pricePaise: total ~/ 3 + 1), BillItem(name: 'Y', pricePaise: total ~/ 2 + 1)],
            totalPaise: total,
            headcount: hc,
            named: hc > 2 ? const [SplitPerson('P1', 'A')] : const [],
            eaters: hc > 2 ? const {0: ItemEaters(EaterRule.named, {'P1'})} : const {},
          ),
        );
        expect(sum(r), total, reason: 'total $total hc $hc');
        expect(r.rows.every((x) => x.amountEachPaise >= 0), isTrue);
      }
    }
  });
}
