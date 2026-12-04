import 'package:bucklog/features/split/domain/ai_contract.dart';
import 'package:bucklog/features/split/domain/split_math.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads the contract and drops what does not fit', () {
    final a = parseAiSplit({
      'headcount': 12,
      'people': [
        {'key': 'P1', 'label': 'Rahul'},
        {'key': 'P2', 'label': 'Shreya'},
        {'key': 'P2', 'label': 'Dup'},
        {'key': '_me', 'label': 'Sneaky'},
      ],
      'assignments': [
        {'item': 'I1', 'to': 'named', 'people': ['P2']},
        {'item': 'I3', 'to': 'everyone_except', 'people': ['P1', 'P9']},
        {'item': 'I2', 'to': 'everyone'},
        {'item': 'I9', 'to': 'everyone'},
        {'item': 'I1', 'to': 'everyone'},
      ],
      'needs_clarification': null,
    }, itemCount: 3);
    a as AiSplitPlan;
    expect(a.people, const [SplitPerson('P1', 'Rahul'), SplitPerson('P2', 'Shreya')]);
    expect(a.headcount, 12);
    expect(a.eaters, {
      0: const ItemEaters(EaterRule.named, {'P2'}),
      1: const ItemEaters.everyone(),
      2: const ItemEaters(EaterRule.everyoneExcept, {'P1'}),
    });
  });

  test('a clarification question wins', () {
    final a = parseAiSplit({'needs_clarification': 'Who is Ravi?', 'people': []}, itemCount: 1);
    expect((a as AiNeedsClarification).question, 'Who is Ravi?');
  });

  test('headcount too small for the people is raised, silly ones dropped', () {
    final a = parseAiSplit({
      'headcount': 1,
      'people': [
        {'key': 'P1', 'label': 'A'},
        {'key': 'P2', 'label': 'B'},
      ],
    }, itemCount: 0) as AiSplitPlan;
    expect(a.headcount, 3);
    final b = parseAiSplit({'headcount': 5000}, itemCount: 0) as AiSplitPlan;
    expect(b.headcount, isNull);
  });

  test('bill reading in rupees becomes paise', () {
    final b = parseAiBill({
      'items': [
        {'name': 'Paneer Tikka', 'qty': 1, 'amount': 280.5},
        {'name': '', 'qty': 1, 'amount': 10},
        {'name': 'Free', 'qty': 1, 'amount': 0},
      ],
      'tax': 36.5,
      'service_charge': 10,
      'other_charges': 0,
      'discount': 2,
      'total': 325,
    });
    expect(b.items, const [BillItem(name: 'Paneer Tikka', pricePaise: 28050)]);
    expect(b.taxPaise, 3650);
    expect(b.servicePaise, 800);
    expect(b.totalPaise, 32500);
  });
}
