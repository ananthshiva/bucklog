import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/data/tags_repository.dart';
import '../../core/domain/models.dart';
import '../../core/money/money.dart';
import '../../core/theme/tag_style.dart';
import '../../core/theme/tokens.dart';

/// Create or edit a tag: name, icon, colour, monthly limit, archive.
Future<void> showTagEditor(BuildContext context, WidgetRef ref, {Tag? tag}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => TagEditorSheet(tag: tag),
  );
}

class TagEditorSheet extends ConsumerStatefulWidget {
  const TagEditorSheet({super.key, this.tag});
  final Tag? tag;

  @override
  ConsumerState<TagEditorSheet> createState() => _TagEditorSheetState();
}

class _TagEditorSheetState extends ConsumerState<TagEditorSheet> {
  late final _name = TextEditingController(text: widget.tag?.name ?? '');
  late final _limit = TextEditingController(
    text: widget.tag?.monthlyLimitPaise == null ? '' : paiseToEditable(widget.tag!.monthlyLimitPaise!),
  );
  late int _color = widget.tag?.color ?? tagColors.first;
  late String _icon = widget.tag?.icon ?? 'other';
  String? _error;
  bool _saving = false;

  bool get _isNew => widget.tag == null;

  @override
  void dispose() {
    _name.dispose();
    _limit.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Give the tag a name');
      return;
    }
    final limitText = _limit.text.trim();
    final limit = limitText.isEmpty ? null : parseRupeesToPaise(limitText);
    if (limitText.isNotEmpty && limit == null) {
      setState(() => _error = 'The limit should be an amount like 6000');
      return;
    }
    setState(() => _saving = true);
    final repo = ref.read(tagsRepoProvider);
    try {
      if (_isNew) {
        await repo.create(name: name, color: _color, icon: _icon, monthlyLimitPaise: limit);
      } else {
        await repo.update(
          widget.tag!.copyWith(
            name: name,
            color: _color,
            icon: _icon,
            monthlyLimitPaise: () => limit == 0 ? null : limit,
          ),
        );
      }
      if (mounted) Navigator.pop(context);
    } on TagNameTakenException catch (e) {
      setState(() {
        _saving = false;
        _error = e.toString();
      });
    }
  }

  Future<void> _archive() async {
    await ref.read(tagsRepoProvider).setArchived(widget.tag!.id, true);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        Space.xxl,
        0,
        Space.xxl,
        Space.xxl + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(_isNew ? 'New tag' : 'Edit tag', style: context.text.headlineSmall),
            const SizedBox(height: Space.lg),
            Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: tagTint(context, _color),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(tagIcon(_icon), color: tagColor(context, _color), size: 28),
                ),
                const SizedBox(width: Space.md),
                Expanded(
                  child: TextField(
                    controller: _name,
                    autofocus: _isNew,
                    maxLength: 40,
                    textCapitalization: TextCapitalization.words,
                    onChanged: (_) {
                      if (_error != null) setState(() => _error = null);
                    },
                    decoration: const InputDecoration(labelText: 'Name', counterText: ''),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Space.lg),
            TextField(
              controller: _limit,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Monthly budget',
                hintText: 'No limit',
                prefixText: '₹',
                helperText: 'Warns at 80% and when a payment goes over. Never blocks paying.',
                helperMaxLines: 2,
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: Space.sm),
              Text(_error!, style: context.text.bodySmall?.copyWith(color: c.danger)),
            ],
            const SizedBox(height: Space.lg),
            Text('Colour', style: context.text.titleSmall),
            const SizedBox(height: Space.sm),
            Wrap(
              spacing: Space.sm,
              runSpacing: Space.sm,
              children: [
                for (final col in tagColors)
                  Semantics(
                    button: true,
                    selected: col == _color,
                    label: 'Colour',
                    child: GestureDetector(
                      onTap: () => setState(() => _color = col),
                      child: AnimatedContainer(
                        duration: Motion.fast,
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: tagColor(context, col),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: col == _color ? c.ink : Colors.transparent,
                            width: 3,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: Space.lg),
            Text('Icon', style: context.text.titleSmall),
            const SizedBox(height: Space.sm),
            Wrap(
              spacing: Space.sm,
              runSpacing: Space.sm,
              children: [
                for (final e in tagIcons.entries)
                  Semantics(
                    button: true,
                    selected: e.key == _icon,
                    label: e.key,
                    child: InkWell(
                      onTap: () => setState(() => _icon = e.key),
                      borderRadius: BorderRadius.circular(12),
                      child: AnimatedContainer(
                        duration: Motion.fast,
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: e.key == _icon ? tagTint(context, _color) : c.sunken,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: e.key == _icon ? tagColor(context, _color) : Colors.transparent,
                            width: 1.5,
                          ),
                        ),
                        child: Icon(
                          e.value,
                          size: 22,
                          color: e.key == _icon ? tagColor(context, _color) : c.inkMuted,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: Space.xl),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_isNew ? 'Create tag' : 'Save'),
            ),
            if (!_isNew) ...[
              const SizedBox(height: Space.xs),
              TextButton(
                onPressed: _archive,
                style: TextButton.styleFrom(foregroundColor: c.danger),
                child: const Text('Archive tag'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
