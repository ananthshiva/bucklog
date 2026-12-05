import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/money/money.dart';
import '../../../core/theme/tokens.dart';
import '../domain/split_math.dart';

/// Result of the item sheet: an edited item, or a request to delete it.
sealed class ItemEdit {
  const ItemEdit();
}

class ItemSaved extends ItemEdit {
  const ItemSaved(this.item);
  final BillItem item;
}

class ItemDeleted extends ItemEdit {
  const ItemDeleted();
}

final _moneyInput = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))];

class _SheetFrame extends StatelessWidget {
  const _SheetFrame({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(Space.xxl, 0, Space.xxl, Space.xxl + MediaQuery.viewInsetsOf(context).bottom),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: context.text.titleLarge),
        const SizedBox(height: Space.lg),
        ...children,
      ],
    ),
  );
}

Future<ItemEdit?> showItemSheet(BuildContext context, {BillItem? item}) {
  final name = TextEditingController(text: item?.name ?? '');
  final qty = TextEditingController(text: '${item?.qty ?? 1}');
  final price = TextEditingController(text: item == null ? '' : paiseToEditable(item.pricePaise));
  return showModalBottomSheet<ItemEdit>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) {
        final paise = parseRupeesToPaise(price.text);
        final q = int.tryParse(qty.text) ?? 0;
        final valid = name.text.trim().isNotEmpty && paise != null && paise > 0 && q >= 1;
        return _SheetFrame(
          title: item == null ? 'Add an item' : 'Edit item',
          children: [
            TextField(
              controller: name,
              autofocus: item == null,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Item'),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: Space.md),
            Row(
              children: [
                SizedBox(
                  width: 96,
                  child: TextField(
                    controller: qty,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(labelText: 'Qty'),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: Space.md),
                Expanded(
                  child: TextField(
                    controller: price,
                    autofocus: item != null,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: _moneyInput,
                    decoration: const InputDecoration(labelText: 'Amount for the line', prefixText: '₹ '),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Space.xl),
            Row(
              children: [
                if (item != null)
                  TextButton.icon(
                    onPressed: () => Navigator.pop(context, const ItemDeleted()),
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: const Text('Remove'),
                    style: TextButton.styleFrom(foregroundColor: context.colors.danger),
                  ),
                const Spacer(),
                FilledButton(
                  onPressed: valid
                      ? () => Navigator.pop(
                          context,
                          ItemSaved(BillItem(name: name.text.trim(), qty: q, pricePaise: paise)),
                        )
                      : null,
                  child: const Text('Save'),
                ),
              ],
            ),
          ],
        );
      },
    ),
  );
}

/// Asks for an amount. Returns null when cancelled; `(paise: null)` when
/// [allowEmpty] and the field was cleared.
Future<({int? paise})?> showMoneySheet(
  BuildContext context, {
  required String title,
  int? initial,
  bool allowEmpty = false,
  String? help,
}) {
  final field = TextEditingController(text: initial == null || initial == 0 ? '' : paiseToEditable(initial));
  return showModalBottomSheet<({int? paise})>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) {
        final empty = field.text.trim().isEmpty;
        final paise = parseRupeesToPaise(field.text);
        final valid = (empty && allowEmpty) || (paise != null && paise >= 0);
        return _SheetFrame(
          title: title,
          children: [
            TextField(
              controller: field,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: _moneyInput,
              decoration: InputDecoration(prefixText: '₹ ', helperText: help, helperMaxLines: 2),
              style: context.text.headlineSmall,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: Space.xl),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                onPressed: valid ? () => Navigator.pop(context, (paise: empty ? null : paise)) : null,
                child: const Text('Done'),
              ),
            ),
          ],
        );
      },
    ),
  );
}

/// Asks for a name; [validate] returns an error message or null.
Future<String?> showNameSheet(
  BuildContext context, {
  required String title,
  String initial = '',
  String? Function(String)? validate,
}) {
  final field = TextEditingController(text: initial);
  String? error;
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) {
        void submit() {
          final e = validate?.call(field.text);
          if (e != null) {
            setState(() => error = e);
            return;
          }
          Navigator.pop(context, field.text.trim());
        }

        return _SheetFrame(
          title: title,
          children: [
            TextField(
              controller: field,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: 'Name', errorText: error),
              onSubmitted: (_) => submit(),
              onChanged: (_) {
                if (error != null) setState(() => error = null);
              },
            ),
            const SizedBox(height: Space.xl),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(onPressed: submit, child: const Text('Done')),
            ),
          ],
        );
      },
    ),
  );
}

/// Who had an item: each named person, and everyone else as one switch.
Future<({Set<String> named, bool rest})?> showEatersSheet(
  BuildContext context, {
  required BillItem item,
  required List<SplitPerson> people,
  required int restCount,
  required Set<String> named,
  required bool rest,
}) {
  var chosen = {...named};
  var restOn = rest;
  return showModalBottomSheet<({Set<String> named, bool rest})>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) {
        final anyone = chosen.isNotEmpty || (restOn && restCount > 0);
        final eaters = chosen.length + (restOn ? restCount : 0);
        return _SheetFrame(
          title: 'Who had ${item.name}?',
          children: [
            Text(
              anyone
                  ? '${formatRupees(item.pricePaise)} shared by $eaters ${eaters == 1 ? 'person' : 'people'}'
                  : 'Pick at least one person',
              style: context.text.bodyMedium?.copyWith(color: anyone ? context.colors.inkMuted : context.colors.danger),
            ),
            const SizedBox(height: Space.sm),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final p in people)
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(p.label),
                      value: chosen.contains(p.key),
                      onChanged: (v) => setState(() => v == true ? chosen.add(p.key) : chosen.remove(p.key)),
                    ),
                  if (restCount > 0)
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('Everyone else ($restCount)'),
                      value: restOn,
                      onChanged: (v) => setState(() => restOn = v ?? false),
                    ),
                ],
              ),
            ),
            const SizedBox(height: Space.lg),
            Row(
              children: [
                TextButton(
                  onPressed: () => setState(() {
                    chosen = people.map((p) => p.key).toSet();
                    restOn = true;
                  }),
                  child: const Text('Everyone'),
                ),
                const Spacer(),
                FilledButton(
                  onPressed: anyone ? () => Navigator.pop(context, (named: chosen, rest: restOn)) : null,
                  child: const Text('Done'),
                ),
              ],
            ),
          ],
        );
      },
    ),
  );
}
