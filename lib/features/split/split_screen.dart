import 'dart:async';
import 'dart:developer' as dev;
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/format/dates.dart';
import '../../core/money/money.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/amount_text.dart';
import '../../core/widgets/common.dart';
import '../../services/ai/ai_split_service.dart';
import 'domain/ai_contract.dart';
import 'domain/bill_text.dart';
import 'split_controller.dart';
import 'split_review.dart';
import 'widgets/split_sheets.dart';

const aiPrivacyLine = 'Bill text and your instruction are sent to Google\'s Gemini to work out the split. Google handles them under its own terms.';

/// Split a bill: snap it, check the items, say who had what, review.
/// Opened for a payment (Split this) or on its own (Split a bill).
class SplitScreen extends ConsumerStatefulWidget {
  const SplitScreen({super.key, this.paymentId});
  final int? paymentId;

  @override
  ConsumerState<SplitScreen> createState() => _SplitScreenState();
}

class _SplitScreenState extends ConsumerState<SplitScreen> {
  SplitController? _c;
  String? _busy;

  /// The photo was imported into the store but the split isn't saved yet.
  String? _uncommittedPhoto;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final now = ref.read(clockProvider)();
    final id = widget.paymentId;
    SplitController c;
    if (id == null) {
      c = SplitController(now: now);
    } else {
      final p = await ref.read(paymentsRepoProvider).get(id);
      if (!mounted) return;
      c = SplitController(now: p?.paidAt ?? now, paymentId: p?.id, paymentAmountPaise: p?.amountPaise, paymentTitle: p?.payeeName);
    }
    c.addListener(_changed);
    setState(() => _c = c);
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _c?.removeListener(_changed);
    _c?.dispose();
    final orphan = _uncommittedPhoto;
    if (orphan != null) unawaited(ref.read(photoStoreProvider).delete(orphan));
    super.dispose();
  }

  bool _back() {
    final c = _c;
    if (c == null || _busy != null) return _busy == null;
    switch (c.step) {
      case SplitStep.bill:
        return true;
      case SplitStep.items:
        c.go(SplitStep.bill);
      case SplitStep.instruction:
        c.go(SplitStep.items);
      case SplitStep.review:
        c.go(SplitStep.instruction);
    }
    return false;
  }

  // -------------------------------------------------------------- reading

  Future<void> _scan() async {
    try {
      final path = await ref.read(billReaderProvider).scan();
      if (path != null) await _read(path);
    } on PlatformException catch (e, st) {
      dev.log('Document scanner failed', error: e, stackTrace: st, name: 'bucklog.split');
      _snack('The scanner couldn\'t open. Choose a photo instead.');
    }
  }

  Future<void> _pick() async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (file != null) await _read(file.path);
  }

  Future<void> _read(String source) async {
    final c = _c!;
    setState(() => _busy = 'Reading the bill…');
    try {
      final rows = await ref.read(billReaderProvider).readText(source);
      final stored = await ref.read(photoStoreProvider).importPhoto(source);
      if (_uncommittedPhoto != null) unawaited(ref.read(photoStoreProvider).delete(_uncommittedPhoto!));
      _uncommittedPhoto = stored;
      var lines = parseBillLines(rows);
      if (rows.isNotEmpty) {
        final ai = await _aiIfAllowed();
        if (ai != null) {
          if (mounted) setState(() => _busy = 'Sorting out items and charges…');
          try {
            final read = await ai.readBill(rows);
            if (read.items.isNotEmpty) lines = read;
          } on AiUnavailable catch (e) {
            dev.log('AI bill reading unavailable: $e', name: 'bucklog.split');
          }
        }
      }
      if (!mounted) return;
      c.setBill(photoPath: stored, rows: rows, lines: lines);
      if (rows.isEmpty) _snack('No text found on that photo. Add the items yourself.');
      c.go(SplitStep.items);
    } catch (e, st) {
      dev.log('Reading the bill failed', error: e, stackTrace: st, name: 'bucklog.split');
      _snack('That photo couldn\'t be read. Try again or add the items yourself.');
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  /// The AI service when it's set up and today's cap allows one more split.
  /// Counts at most once per split.
  Future<AiSplitService?> _aiIfAllowed() async {
    final c = _c!;
    final AiSplitService ai;
    try {
      ai = await ref.read(aiSplitServiceProvider.future);
    } catch (_) {
      c.setAi(AiState.notSetUp);
      return null;
    }
    if (!ai.isConfigured) {
      c.setAi(AiState.notSetUp);
      return null;
    }
    if (!c.aiCounted) {
      final n = await ref.read(settingsRepoProvider).takeAiSplit(now: ref.read(clockProvider)());
      if (n == null) {
        c.setAi(AiState.capped);
        return null;
      }
      c.aiCounted = true;
    }
    return ai;
  }

  Future<void> _workItOut() async {
    final c = _c!;
    FocusScope.of(context).unfocus();
    c.setAi(AiState.working);
    final ai = await _aiIfAllowed();
    if (ai == null) return;
    try {
      final answer = await ai.split(items: c.lines.items, instruction: c.instruction, followUp: c.followUps);
      if (!mounted) return;
      switch (answer) {
        case AiNeedsClarification(:final question):
          // Up to three follow-ups; then the person finishes by hand.
          if (c.followUps.length >= 3) {
            c.setAi(AiState.failed, 'The AI is still unsure. Finish the split by hand.');
          } else {
            c.askBack(question);
          }
        case AiSplitPlan():
          c.applyPlan(answer);
      }
    } on AiUnavailable catch (e) {
      if (mounted) c.setAi(AiState.failed, e.reason);
    }
  }

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  void _saved() => _uncommittedPhoto = null;

  // ----------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final c = _c;
    final step = c?.step ?? SplitStep.bill;
    return PopScope(
      canPop: c == null || (step == SplitStep.bill && _busy == null),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(switch (step) {
            SplitStep.bill => 'Split a bill',
            SplitStep.items => 'Check the items',
            SplitStep.instruction => 'Who had what?',
            SplitStep.review => 'Review the split',
          }),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(4),
            child: _StepBar(step: step),
          ),
        ),
        body: c == null
            ? const Center(child: CircularProgressIndicator())
            : Stack(
                children: [
                  AnimatedSwitcher(
                    duration: Motion.medium,
                    child: KeyedSubtree(
                      key: ValueKey(step),
                      child: switch (step) {
                        SplitStep.bill => _BillStep(c: c, onScan: _scan, onPick: _pick),
                        SplitStep.items => _ItemsStep(c: c),
                        SplitStep.instruction => _InstructionStep(c: c, onWorkItOut: _workItOut),
                        SplitStep.review => SplitReview(c: c, onSaved: _saved),
                      },
                    ),
                  ),
                  if (_busy != null) _Busy(label: _busy!),
                ],
              ),
      ),
    );
  }
}

class _StepBar extends StatelessWidget {
  const _StepBar({required this.step});
  final SplitStep step;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: Space.page),
    child: Row(
      children: [
        for (final s in SplitStep.values) ...[
          Expanded(
            child: AnimatedContainer(
              duration: Motion.medium,
              height: 4,
              decoration: BoxDecoration(
                color: s.index <= step.index ? context.scheme.primary : context.colors.line,
                borderRadius: Radii.pill,
              ),
            ),
          ),
          if (s != SplitStep.values.last) const SizedBox(width: 4),
        ],
      ],
    ),
  );
}

class _Busy extends StatelessWidget {
  const _Busy({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: ColoredBox(
      color: context.colors.paper.withValues(alpha: 0.92),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: Space.lg),
            Text(label, style: context.text.titleMedium),
          ],
        ),
      ),
    ),
  );
}

// ------------------------------------------------------------------- bill

class _BillStep extends StatelessWidget {
  const _BillStep({required this.c, required this.onScan, required this.onPick});
  final SplitController c;
  final VoidCallback onScan, onPick;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ListView(
      padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, Space.xxxl),
      children: [
        if (c.fromPayment)
          Padding(
            padding: const EdgeInsets.only(bottom: Space.lg),
            child: SurfaceCard(
              color: colors.hero,
              borderColor: Colors.transparent,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Splitting', style: context.text.labelLarge?.copyWith(color: colors.onHeroMuted)),
                  const SizedBox(height: Space.xs),
                  AmountText(c.totalPaise, style: context.text.headlineMedium, color: colors.onHero),
                  Text(
                    '${c.title} · ${formatDayTime(c.paidAt)}',
                    style: context.text.bodyMedium?.copyWith(color: colors.onHeroMuted),
                  ),
                ],
              ),
            ),
          ),
        _BigChoice(
          icon: Icons.document_scanner_outlined,
          title: 'Scan the bill',
          subtitle: 'Crops and straightens it, then reads the items',
          primary: true,
          onTap: onScan,
        ),
        const SizedBox(height: Space.md),
        _BigChoice(
          icon: Icons.photo_library_outlined,
          title: 'Choose a photo of the bill',
          subtitle: 'From your gallery',
          onTap: onPick,
        ),
        const SizedBox(height: Space.md),
        _BigChoice(
          icon: Icons.edit_note_rounded,
          title: c.fromPayment ? 'No bill? Split the amount' : 'No bill? Type the total',
          subtitle: 'Add items yourself if you want them shared differently',
          onTap: () {
            c.startByHand();
            c.go(SplitStep.items);
          },
        ),
        const SizedBox(height: Space.xxl),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.lock_outline_rounded, size: 18, color: colors.inkMuted),
            const SizedBox(width: Space.sm),
            Expanded(
              child: Text(
                'The bill is read on this phone. Only its text is sent to AI if you ask it to work out the split.',
                style: context.text.bodySmall?.copyWith(color: colors.inkMuted),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _BigChoice extends StatelessWidget {
  const _BigChoice({required this.icon, required this.title, required this.subtitle, required this.onTap, this.primary = false});
  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final s = context.scheme;
    return SurfaceCard(
      onTap: onTap,
      color: primary ? s.primaryContainer : null,
      borderColor: primary ? Colors.transparent : null,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: primary ? s.primary : context.colors.sunken,
              borderRadius: BorderRadius.circular(Radii.md),
            ),
            child: Icon(icon, color: primary ? s.onPrimary : context.colors.ink),
          ),
          const SizedBox(width: Space.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.text.titleMedium?.copyWith(color: primary ? s.onPrimaryContainer : null)),
                const SizedBox(height: 2),
                Text(subtitle, style: context.text.bodySmall?.copyWith(color: context.colors.inkMuted)),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: context.colors.inkFaint),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ items

class _ItemsStep extends StatelessWidget {
  const _ItemsStep({required this.c});
  final SplitController c;

  Future<void> _editItem(BuildContext context, int? index) async {
    final r = await showItemSheet(context, item: index == null ? null : c.lines.items[index]);
    switch (r) {
      case ItemSaved(:final item):
        index == null ? c.addItem(item) : c.updateItem(index, item);
      case ItemDeleted():
        if (index != null) c.removeItem(index);
      case null:
        break;
    }
  }

  Future<void> _editMoney(BuildContext context, String title, int? value, void Function(int?) set, {bool allowEmpty = false, String? help}) async {
    final r = await showMoneySheet(context, title: title, initial: value, allowEmpty: allowEmpty, help: help);
    if (r != null) set(r.paise);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = c.lines;
    final total = c.totalPaise;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, Space.xxl),
            children: [
              Row(
                children: [
                  if (c.photoPath != null) ...[
                    GestureDetector(
                      onTap: () => _showPhoto(context, c.photoPath!),
                      child: PhotoThumb(path: c.photoPath!, size: 56),
                    ),
                    const SizedBox(width: Space.md),
                  ],
                  Expanded(
                    child: TextFormField(
                      initialValue: c.title,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(labelText: 'What was it?', hintText: 'Dinner at Toit'),
                      onChanged: c.setTitle,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Space.lg),
              if (l.hasMismatch && !c.mismatchAccepted)
                Padding(
                  padding: const EdgeInsets.only(bottom: Space.lg),
                  child: SurfaceCard(
                    color: colors.warningSoft,
                    borderColor: Colors.transparent,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.error_outline_rounded, color: colors.warning),
                            const SizedBox(width: Space.sm),
                            Expanded(child: Text('These don\'t add up', style: context.text.titleSmall)),
                          ],
                        ),
                        const SizedBox(height: Space.xs),
                        Text(
                          'Items and charges come to ${formatRupees(l.computedTotalPaise, alwaysPaise: true)}, '
                          'but the bill says ${formatRupees(l.totalPaise!, alwaysPaise: true)}. '
                          'A line was probably misread: tap it to fix it.',
                          style: context.text.bodyMedium,
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: c.acceptMismatch,
                            child: Text('Split ${formatRupees(l.totalPaise!)} anyway'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              SectionHeader(
                title: 'Items',
                padding: const EdgeInsets.fromLTRB(Space.xs, 0, Space.xs, Space.sm),
                trailing: Text('${l.items.length}', style: context.text.labelLarge?.copyWith(color: colors.inkMuted)),
              ),
              SurfaceCard(
                padding: const EdgeInsets.symmetric(vertical: Space.xs),
                child: Column(
                  children: [
                    if (l.items.isEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, Space.xs),
                        child: Text(
                          'No items. That\'s fine for an equal split; add them if people had different things.',
                          style: context.text.bodyMedium?.copyWith(color: colors.inkMuted),
                        ),
                      ),
                    for (var i = 0; i < l.items.length; i++)
                      ListTile(
                        title: Text(l.items[i].name),
                        subtitle: l.items[i].qty > 1 ? Text('× ${l.items[i].qty}') : null,
                        trailing: AmountText(l.items[i].pricePaise, style: context.text.titleSmall),
                        onTap: () => _editItem(context, i),
                      ),
                    ListTile(
                      leading: Icon(Icons.add_rounded, color: context.scheme.primary),
                      title: Text('Add an item', style: TextStyle(color: context.scheme.primary)),
                      onTap: () => _editItem(context, null),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Space.lg),
              SurfaceCard(
                padding: const EdgeInsets.symmetric(vertical: Space.xs),
                child: Column(
                  children: [
                    _MoneyRow(
                      label: 'Tax',
                      paise: l.taxPaise,
                      onTap: () => _editMoney(context, 'Tax', l.taxPaise, (v) => c.setCharges(taxPaise: v ?? 0), allowEmpty: true, help: 'GST, VAT and cess together'),
                    ),
                    _MoneyRow(
                      label: 'Service and other charges',
                      paise: l.servicePaise,
                      onTap: () => _editMoney(
                        context,
                        'Service and other charges',
                        l.servicePaise,
                        (v) => c.setCharges(servicePaise: v ?? 0),
                        allowEmpty: true,
                        help: 'Less any discount',
                      ),
                    ),
                    const Divider(indent: Space.lg, endIndent: Space.lg),
                    _MoneyRow(
                      label: 'Bill total',
                      paise: total,
                      strong: true,
                      onTap: () => _editMoney(
                        context,
                        'Bill total',
                        l.totalPaise ?? (total == 0 ? null : total),
                        (v) => c.setCharges(totalPaise: () => v),
                        allowEmpty: true,
                        help: 'The amount printed at the bottom. Leave empty to use items plus charges.',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        _BottomBar(
          child: FilledButton(
            onPressed: total > 0 && (!l.hasMismatch || c.mismatchAccepted) ? () => c.go(SplitStep.instruction) : null,
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            child: Text(total > 0 ? 'Next: who had what' : 'Add the total to continue'),
          ),
        ),
      ],
    );
  }

  void _showPhoto(BuildContext context, String path) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (context) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white),
        body: Center(child: InteractiveViewer(maxScale: 5, child: Image.file(File(path)))),
      ),
    ),
  );
}

class _MoneyRow extends StatelessWidget {
  const _MoneyRow({required this.label, required this.paise, required this.onTap, this.strong = false});
  final String label;
  final int paise;
  final VoidCallback onTap;
  final bool strong;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(label, style: strong ? context.text.titleMedium : null),
    trailing: AmountText(paise, style: strong ? context.text.titleMedium : context.text.bodyLarge),
    onTap: onTap,
  );
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.colors.paper,
      border: Border(top: BorderSide(color: context.colors.line)),
    ),
    child: SafeArea(
      top: false,
      child: Padding(padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, Space.md), child: child),
    ),
  );
}

// ------------------------------------------------------------ instruction

class _InstructionStep extends StatefulWidget {
  const _InstructionStep({required this.c, required this.onWorkItOut});
  final SplitController c;
  final VoidCallback onWorkItOut;

  @override
  State<_InstructionStep> createState() => _InstructionStepState();
}

class _InstructionStepState extends State<_InstructionStep> {
  late final _text = TextEditingController(text: widget.c.instruction);
  final _answer = TextEditingController();

  static const _examples = ['Split equally', '4 of us, Rahul didn\'t drink', 'Shreya only had the pizza'];

  @override
  void dispose() {
    _text.dispose();
    _answer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    final colors = context.colors;
    final working = c.ai == AiState.working;
    final unavailable = c.ai == AiState.notSetUp || c.ai == AiState.capped;
    final question = c.clarification;
    final canAsk = !working && !unavailable && (question == null ? _text.text.trim().isNotEmpty : _answer.text.trim().isNotEmpty);

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(Space.lg, Space.xl, Space.lg, Space.xxl),
            children: [
              Text(
                'Say it the way you would to a friend. Hinglish is fine.',
                style: context.text.bodyLarge?.copyWith(color: colors.inkMuted),
              ),
              const SizedBox(height: Space.lg),
              TextField(
                controller: _text,
                enabled: !working,
                minLines: 3,
                maxLines: 6,
                maxLength: 400,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: '12 of us. Rahul didn\'t drink. Shreya only had the pizza. Split the rest equally.',
                  hintMaxLines: 3,
                ),
                onChanged: (s) {
                  c.setInstruction(s);
                  setState(() {});
                },
              ),
              Wrap(
                spacing: Space.sm,
                runSpacing: Space.sm,
                children: [
                  for (final e in _examples)
                    ActionChip(
                      label: Text(e),
                      onPressed: working
                          ? null
                          : () {
                              _text.text = e;
                              c.setInstruction(e);
                              setState(() {});
                            },
                    ),
                ],
              ),
              if (question != null) ...[
                const SizedBox(height: Space.xl),
                SurfaceCard(
                  color: colors.infoSoft,
                  borderColor: Colors.transparent,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.help_outline_rounded, color: colors.info),
                          const SizedBox(width: Space.sm),
                          Expanded(child: Text(question, style: context.text.titleSmall)),
                        ],
                      ),
                      const SizedBox(height: Space.md),
                      TextField(
                        controller: _answer,
                        autofocus: true,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(hintText: 'Your answer'),
                        onChanged: (_) => setState(() {}),
                      ),
                    ],
                  ),
                ),
              ],
              if (c.ai case AiState.notSetUp || AiState.capped || AiState.failed) ...[
                const SizedBox(height: Space.xl),
                SurfaceCard(
                  color: colors.sunken,
                  borderColor: Colors.transparent,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline_rounded, color: colors.inkMuted),
                      const SizedBox(width: Space.md),
                      Expanded(
                        child: Text(switch (c.ai) {
                          AiState.notSetUp => 'AI splitting isn\'t set up in this build. Split it yourself: it takes a few taps.',
                          AiState.capped => 'You\'ve used today\'s 20 AI splits. You can still split it yourself.',
                          _ => '${c.aiProblem ?? 'The AI couldn\'t be reached.'} You can split it yourself instead.',
                        }, style: context.text.bodyMedium),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: Space.xl),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.auto_awesome_outlined, size: 18, color: colors.inkMuted),
                  const SizedBox(width: Space.sm),
                  Expanded(child: Text(aiPrivacyLine, style: context.text.bodySmall?.copyWith(color: colors.inkMuted))),
                ],
              ),
            ],
          ),
        ),
        _BottomBar(
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: working ? null : c.startManual,
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                  child: const Text('Split it myself'),
                ),
              ),
              const SizedBox(width: Space.md),
              Expanded(
                child: FilledButton(
                  onPressed: canAsk
                      ? () {
                          if (question != null) {
                            c.answer(_answer.text);
                            _answer.clear();
                          }
                          widget.onWorkItOut();
                        }
                      : null,
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                  child: working
                      ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                      : Text(question != null ? 'Send answer' : 'Work it out'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
