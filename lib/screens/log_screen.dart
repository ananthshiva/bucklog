import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../data/attempt_log.dart';
import '../domain/upi_qr.dart';
import 'confirm_sheet.dart';

/// The UPI handoff test matrix (Architecture Plan, testing strategy):
/// each app × merchant/personal QR × amount in QR / added.
class LogScreen extends StatefulWidget {
  const LogScreen({super.key});

  @override
  State<LogScreen> createState() => _LogScreenState();
}

class _LogScreenState extends State<LogScreen> {
  final _log = AttemptLog();
  List<Attempt> _all = [];

  static const _apps = ['GPay', 'PhonePe', 'Paytm', 'BHIM', 'Chooser'];
  static const _cols = [
    (true, true, 'Merchant\n+ amount'),
    (true, false, 'Merchant\nno amount'),
    (false, true, 'Personal\n+ amount'),
    (false, false, 'Personal\nno amount'),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final all = await _log.all();
    if (mounted) setState(() => _all = all);
  }

  String _cell(String app, bool merchant, bool amountInQr) {
    final hits = _all
        .where(
          (a) =>
              a.app == app &&
              a.merchant == merchant &&
              a.amountInQr == amountInQr &&
              a.variant == 'raw',
        )
        .map((a) => a.outcome.symbol)
        .toList();
    return hits.isEmpty ? '·' : hits.take(4).join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final csv = AttemptLog.toCsv(_all);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test matrix'),
        actions: [
          IconButton(
            tooltip: 'Copy CSV',
            icon: const Icon(Icons.copy),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: csv));
              if (context.mounted) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(const SnackBar(content: Text('CSV copied')));
              }
            },
          ),
          IconButton(
            tooltip: 'Share CSV',
            icon: const Icon(Icons.share),
            onPressed: () => SharePlus.instance.share(
              ShareParams(
                text: csv,
                subject: 'Bucklog UPI handoff results',
                files: [
                  XFile.fromData(
                    Uint8List.fromList(csv.codeUnits),
                    mimeType: 'text/csv',
                    name: 'bucklog_upi_spike.csv',
                  ),
                ],
                fileNameOverrides: ['bucklog_upi_spike.csv'],
              ),
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (v) async {
              if (v == 'clear') {
                await _log.clear();
                _load();
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'clear', child: Text('Clear all')),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Text(
            'Raw-QR attempts, newest first. ✓ went through · ✗ didn\'t · ⚠ refused/warned · ? pending',
            style: t.bodySmall,
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columnSpacing: 16,
              headingRowHeight: 48,
              columns: [
                const DataColumn(label: Text('App')),
                for (final c in _cols)
                  DataColumn(label: Text(c.$3, style: t.labelSmall)),
              ],
              rows: [
                for (final app in _apps)
                  DataRow(
                    cells: [
                      DataCell(Text(app)),
                      for (final c in _cols)
                        DataCell(Text(_cell(app, c.$1, c.$2))),
                    ],
                  ),
              ],
            ),
          ),
          const Divider(height: 32),
          Text('All attempts (${_all.length})', style: t.titleMedium),
          for (final a in _all)
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              leading: CircleAvatar(child: Text(a.outcome.symbol)),
              title: Text(
                '${a.app} · ₹${formatPaise(a.amountPaise)} · ${a.outcome.label}',
              ),
              subtitle: Text(
                '${a.cell}\n${a.result?.summary ?? 'no result yet'}',
              ),
              childrenPadding: const EdgeInsets.only(bottom: 12),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SelectableText(
                  'Time: ${a.at}\nApp version: ${a.appVersion}\nNote: ${a.note}\n'
                  'Link: ${a.link}\nReturned: ${a.result?.toJson()}',
                  style: t.bodySmall?.copyWith(fontFamily: 'monospace'),
                ),
                Row(
                  children: [
                    TextButton(
                      onPressed: () async {
                        await askDidItGoThrough(context, a, _log);
                        _load();
                      },
                      child: const Text('Change answer'),
                    ),
                    TextButton(
                      onPressed: () async {
                        await _log.delete(a.id);
                        _load();
                      },
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              ],
            ),
        ],
      ),
    );
  }
}
