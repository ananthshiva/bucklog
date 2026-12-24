import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/format/dates.dart';
import '../../core/money/money.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/common.dart';
import '../../services/pdf/pdf_text.dart';
import 'domain/import_plan.dart';
import 'domain/statement.dart';
import 'import_service.dart';

final importServiceProvider = Provider(
  (ref) => ImportService(ref.watch(paymentsRepoProvider), pdfText: readPdfText),
);

/// More new expenses than this and they skip Pending's "Add details" by
/// default: a year of history shouldn't bury today's payments.
const _askForDetailsUpTo = 30;

/// Settings → Import statement: pick a Paytm, PhonePe or Google Pay export,
/// review what it holds, add the expenses.
class ImportScreen extends ConsumerStatefulWidget {
  const ImportScreen({super.key, this.statement});

  /// Opens straight to the review of this statement (screenshots, tests).
  final ParsedStatement? statement;

  @override
  ConsumerState<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends ConsumerState<ImportScreen> {
  String? _busy;
  ParsedStatement? _statement;
  ImportPlan? _plan;
  bool _askForDetails = true;

  @override
  void initState() {
    super.initState();
    final s = widget.statement;
    if (s != null) {
      _busy = 'Reading…';
      WidgetsBinding.instance.addPostFrameCallback((_) => _review(s));
    }
  }

  Future<void> _review(ParsedStatement statement) async {
    final plan = await ref.read(importServiceProvider).plan(statement);
    if (!mounted) return;
    setState(() {
      _busy = null;
      _statement = statement;
      _plan = plan;
      _askForDetails = plan.items.where((i) => i.kind == ImportKind.add).length <= _askForDetailsUpTo;
    });
  }

  Future<void> _pick() async {
    final file = await FilePicker.pickFile(dialogTitle: 'Pick a statement');
    if (file == null || !mounted) return;
    setState(() => _busy = 'Reading ${file.name}…');
    final messenger = ScaffoldMessenger.of(context);
    final service = ref.read(importServiceProvider);
    try {
      final bytes = await file.xFile.readAsBytes();
      ParsedStatement? statement;
      String? password;
      var wrong = false;
      while (statement == null) {
        try {
          statement = await service.read(bytes, file.name, password: password);
        } on StatementPasswordException catch (e) {
          wrong = e.wrong;
          if (!mounted) return;
          setState(() => _busy = null);
          password = await showDialog<String>(
            context: context,
            builder: (_) => _PdfPasswordDialog(wrong: wrong),
          );
          if (password == null || !mounted) return;
          setState(() => _busy = 'Reading ${file.name}…');
        }
      }
      await _review(statement);
    } on StatementFormatException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      messenger.showSnackBar(const SnackBar(content: Text('This file couldn\'t be read.')));
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  Future<void> _apply() async {
    final plan = _plan, statement = _statement;
    if (plan == null || statement == null) return;
    setState(() => _busy = 'Adding expenses…');
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      final r = await ref.read(importServiceProvider).apply(plan, statement.source, askForDetails: _askForDetails);
      final parts = [
        if (r.added > 0) 'Added ${_plural(r.added, 'expense')}',
        if (r.confirmed > 0) 'confirmed ${_plural(r.confirmed, 'pending payment')}',
        if (r.redated > 0) 'corrected ${_plural(r.redated, 'date')}',
      ];
      messenger.showSnackBar(
        SnackBar(content: Text(parts.isEmpty ? 'Nothing to add' : _capitalise(parts.join(', ')))),
      );
      navigator.pop();
    } catch (e) {
      messenger.showSnackBar(const SnackBar(content: Text('Import failed. Nothing was added.')));
      if (mounted) setState(() => _busy = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final plan = _plan;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Import statement'),
        actions: [
          if (plan != null && _busy == null)
            TextButton(onPressed: _pick, child: const Text('Other file')),
        ],
      ),
      body: _busy != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: Space.lg),
                  Text(_busy!, style: context.text.bodyMedium),
                ],
              ),
            )
          : plan == null
              ? _Intro(onPick: _pick)
              : _Review(
                  statement: _statement!,
                  plan: plan,
                  askForDetails: _askForDetails,
                  onAskForDetails: (v) => setState(() => _askForDetails = v),
                  onChanged: () => setState(() {}),
                ),
      bottomNavigationBar: plan == null || _busy != null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, Space.lg),
                child: FilledButton(
                  onPressed: plan.selected.isEmpty ? null : _apply,
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                  child: Text(_buttonLabel(plan)),
                ),
              ),
            ),
    );
  }
}

String _plural(int n, String word) => '$n $word${n == 1 ? '' : 's'}';
String _capitalise(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

String _buttonLabel(ImportPlan plan) {
  final confirm = plan.selected.where((i) => i.kind == ImportKind.confirm).length;
  final redate = plan.selected.where((i) => i.kind == ImportKind.redate).length;
  final add = plan.selected.length - confirm - redate;
  final parts = [
    if (add > 0) 'add $add',
    if (confirm > 0) 'confirm $confirm',
    if (redate > 0) 'fix $redate ${redate == 1 ? 'date' : 'dates'}',
  ];
  if (parts.isEmpty) return 'Nothing selected';
  if (parts.length == 1 && add > 0) return 'Add ${_plural(add, 'expense')}';
  if (parts.length == 1 && confirm > 0) return 'Confirm ${_plural(confirm, 'payment')}';
  return _capitalise(parts.join(', '));
}

class _Intro extends StatelessWidget {
  const _Intro({required this.onPick});
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget how(String app, String steps) => Padding(
      padding: const EdgeInsets.only(bottom: Space.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(app, style: context.text.titleSmall),
          const SizedBox(height: 2),
          Text(steps, style: context.text.bodyMedium?.copyWith(color: c.inkMuted)),
        ],
      ),
    );
    return ListView(
      padding: const EdgeInsets.all(Space.page),
      children: [
        Text(
          'Add the payments from your UPI app\'s history. Only money you paid becomes an expense. '
          'Payments already in Bucklog are recognised, and ones waiting in Pending are confirmed.',
          style: context.text.bodyLarge,
        ),
        const SizedBox(height: Space.xl),
        SurfaceCard(
          child: Padding(
            padding: const EdgeInsets.all(Space.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Getting a statement', style: context.text.titleMedium),
                const SizedBox(height: Space.md),
                how('Paytm', 'Balance & History → Download Statement. Excel works best; PDF works too.'),
                how('PhonePe', 'History → Download Statement. You get a PDF by e-mail or in the app.'),
                how('Google Pay', 'The statement PDF from the app, or takeout.google.com with only "Google Pay" chosen. Import the .zip as it is.'),
                Text(
                  'The file is read on this phone and never leaves it.',
                  style: context.text.bodySmall?.copyWith(color: c.inkMuted),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Space.xl),
        FilledButton.icon(
          onPressed: onPick,
          icon: const Icon(Icons.upload_file_rounded),
          label: const Text('Choose file'),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
        ),
      ],
    );
  }
}

class _Review extends StatelessWidget {
  const _Review({
    required this.statement,
    required this.plan,
    required this.askForDetails,
    required this.onAskForDetails,
    required this.onChanged,
  });

  final ParsedStatement statement;
  final ImportPlan plan;
  final bool askForDetails;
  final ValueChanged<bool> onAskForDetails;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final confirm = plan.items.where((i) => i.kind == ImportKind.confirm).toList();
    final redate = plan.items.where((i) => i.kind == ImportKind.redate).toList();
    final add = plan.items.where((i) => i.kind == ImportKind.add).toList();
    final recorded = plan.items
        .where((i) => i.kind == ImportKind.recorded || i.kind == ImportKind.maybeRecorded)
        .toList();
    final left = [
      if (plan.alreadyImported > 0) '${plan.alreadyImported} imported before',
      if (plan.received > 0) '${plan.received} money received',
      if (plan.notCompleted > 0) '${plan.notCompleted} failed or pending',
    ];
    final times = statement.entries.map((e) => e.at).toList()..sort();

    final rows = <Widget>[
      Padding(
        padding: const EdgeInsets.fromLTRB(Space.page, Space.sm, Space.page, Space.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${statement.source.label} · ${statement.format}'
              '${times.isEmpty ? '' : ' · ${formatShortDate(times.first)} – ${formatShortDate(times.last)}'}',
              style: context.text.titleMedium,
            ),
            const SizedBox(height: Space.xs),
            Text(
              '${_plural(statement.entries.length, 'line')} in the file.'
              '${left.isEmpty ? '' : ' Left out: ${left.join(', ')}.'}',
              style: context.text.bodyMedium?.copyWith(color: c.inkMuted),
            ),
            if (statement.unreadable > 0) ...[
              const SizedBox(height: Space.sm),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.warning_amber_rounded, size: 18, color: c.warning),
                  const SizedBox(width: Space.xs),
                  Expanded(
                    child: Text(
                      'About ${_plural(statement.unreadable, 'payment')} in this file couldn\'t be read, so '
                      '${statement.unreadable == 1 ? 'it isn\'t' : 'they aren\'t'} listed here.',
                      style: context.text.bodyMedium?.copyWith(color: c.warning),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
      if (plan.items.isEmpty)
        const EmptyState(
          compact: true,
          icon: Icons.task_alt_rounded,
          title: 'Nothing new',
          message: 'Every payment in this file is already in Bucklog.',
        ),
      if (redate.isNotEmpty)
        ..._section(
          context,
          'Dates to correct',
          'Imported before with the wrong date. Ticked ones get the statement\'s date.',
          redate,
        ),
      if (confirm.isNotEmpty)
        ..._section(
          context,
          'Confirms payments in Pending',
          'The statement shows these went through.',
          confirm,
        ),
      if (add.isNotEmpty)
        ..._section(context, 'New expenses', null, add, selectAll: true),
      if (recorded.isNotEmpty)
        ..._section(
          context,
          'Probably already in Bucklog',
          'Same amount, recorded around the same time. Tick one to add it anyway.',
          recorded,
        ),
      if (add.isNotEmpty || recorded.isNotEmpty)
        SwitchListTile(
          value: askForDetails,
          onChanged: onAskForDetails,
          contentPadding: const EdgeInsets.symmetric(horizontal: Space.page),
          title: const Text('Ask me to tag new ones'),
          subtitle: const Text('Untagged expenses go to Pending → Add details. Ones paid to a payee you\'ve tagged before get that tag.'),
        ),
      const SizedBox(height: Space.xxxl),
    ];
    return ListView(children: rows);
  }

  List<Widget> _section(
    BuildContext context,
    String title,
    String? hint,
    List<ImportItem> items, {
    bool selectAll = false,
  }) {
    final all = items.every((i) => i.selected);
    return [
      SectionHeader(
        title: title,
        trailing: selectAll
            ? TextButton(
                onPressed: () {
                  for (final i in items) {
                    i.selected = !all;
                  }
                  onChanged();
                },
                child: Text(all ? 'Select none' : 'Select all'),
              )
            : CountBadge(count: items.length),
      ),
      if (hint != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.page, 0, Space.page, Space.sm),
          child: Text(hint, style: context.text.bodySmall?.copyWith(color: context.colors.inkMuted)),
        ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.lg),
        child: SurfaceCard(
          child: Column(
            children: [
              for (final (n, i) in items.indexed) ...[
                if (n > 0) Divider(height: 1, color: context.colors.line),
                _ItemTile(item: i, onChanged: onChanged),
              ],
            ],
          ),
        ),
      ),
    ];
  }
}

class _ItemTile extends StatelessWidget {
  const _ItemTile({required this.item, required this.onChanged});
  final ImportItem item;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final e = item.entry;
    final m = item.match;
    final when = e.hasTime ? formatDayTime(e.at) : formatDay(e.at);
    final detail = switch (item.kind) {
      ImportKind.add => when,
      ImportKind.redate => '$when · now dated ${formatShortDate(item.oldDate!)}',
      ImportKind.confirm => '$when · ${m!.isPending ? 'waiting in Pending' : 'you marked it as not paid'}',
      ImportKind.recorded || ImportKind.maybeRecorded =>
        '$when · you recorded ${formatRupees(m!.amountPaise)} to ${m.payeeName}, ${formatTime(m.paidAt)}',
    };
    return CheckboxListTile(
      value: item.selected,
      onChanged: (v) {
        item.selected = v ?? false;
        onChanged();
      },
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: const EdgeInsets.only(left: Space.xs, right: Space.lg),
      title: Row(
        children: [
          Expanded(
            child: Text(
              item.kind == ImportKind.confirm ? m!.payeeName : e.payeeName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: Space.sm),
          Text(formatRupees(e.amountPaise), style: context.text.titleSmall),
        ],
      ),
      subtitle: Text(detail, maxLines: 2, overflow: TextOverflow.ellipsis),
    );
  }
}

class _PdfPasswordDialog extends StatefulWidget {
  const _PdfPasswordDialog({required this.wrong});
  final bool wrong;

  @override
  State<_PdfPasswordDialog> createState() => _PdfPasswordDialogState();
}

class _PdfPasswordDialogState extends State<_PdfPasswordDialog> {
  final _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('This PDF is locked'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Enter the password the app gave you for this statement.'),
        const SizedBox(height: Space.md),
        TextField(
          controller: _c,
          autofocus: true,
          obscureText: true,
          decoration: InputDecoration(
            labelText: 'Password',
            errorText: widget.wrong ? 'That password didn\'t open it' : null,
          ),
          onSubmitted: (v) => Navigator.pop(context, v),
        ),
      ],
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
      TextButton(onPressed: () => Navigator.pop(context, _c.text), child: const Text('Open')),
    ],
  );
}
