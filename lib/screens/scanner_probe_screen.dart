import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../services/upi_launcher.dart';

/// Looks for a way to open each UPI app's own QR scanner directly.
/// None of these entry points are documented, so this lists candidates
/// (guessed links, a generic scan action, and exported scanner-looking
/// activities) and lets you try each one.
class ScannerProbeScreen extends StatefulWidget {
  const ScannerProbeScreen({super.key});

  @override
  State<ScannerProbeScreen> createState() => _ScannerProbeScreenState();
}

class _Candidate {
  _Candidate(this.app, this.map);
  final UpiTarget app;
  final Map map;
  String? outcome; // what the user saw

  String get label => switch (map['kind']) {
    'link' => map['uri'] as String,
    'action' => 'action ${map['action']}',
    _ => 'activity ${map['component']}',
  };
}

class _ScannerProbeScreenState extends State<ScannerProbeScreen> {
  static const _ch = MethodChannel('bucklog/upi');
  List<_Candidate>? _items;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final items = <_Candidate>[];
    for (final app in UpiTarget.all) {
      try {
        final list =
            await _ch.invokeListMethod<Map>('probeScanner', {
              'package': app.package,
            }) ??
            const [];
        items.addAll(list.map((m) => _Candidate(app, m)));
      } catch (_) {}
    }
    if (mounted) setState(() => _items = items);
  }

  Future<void> _try(_Candidate c) async {
    String? err;
    try {
      await _ch.invokeMethod('launchProbe', {
        'package': c.app.package,
        'uri': c.map['uri'],
        'component': c.map['component'],
        'action': c.map['action'],
      });
    } on PlatformException catch (e) {
      err = e.message;
    }
    if (!mounted) return;
    if (err != null) {
      setState(() => c.outcome = 'Error: $err');
      return;
    }
    final seen = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text('What opened in ${c.app.name}?'),
        children: [
          for (final o in [
            'Scanner opened',
            'App home opened',
            'Some other screen',
            'Nothing / crashed',
          ])
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, o),
              child: Text(o),
            ),
        ],
      ),
    );
    setState(() => c.outcome = seen);
  }

  String _report() => [
    for (final c in _items ?? <_Candidate>[])
      '${c.app.name}\t${c.label}\tresolves=${c.map['resolves']}\t${c.outcome ?? 'not tried'}',
  ].join('\n');

  @override
  Widget build(BuildContext context) {
    final items = _items;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scanner probe'),
        actions: [
          IconButton(
            tooltip: 'Copy report',
            icon: const Icon(Icons.copy),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: _report()));
              if (context.mounted) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('Report copied')));
              }
            },
          ),
        ],
      ),
      body: items == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(12),
              children: [
                const Text(
                  'Tap Try on each line. Green = Android says the app answers it. '
                  'Then copy the report and send it over.',
                ),
                const SizedBox(height: 8),
                for (final c in items)
                  ListTile(
                    dense: true,
                    leading: Icon(
                      c.map['resolves'] == true
                          ? Icons.check_circle
                          : Icons.cancel,
                      color: c.map['resolves'] == true
                          ? Colors.green
                          : Colors.grey,
                    ),
                    title: Text('${c.app.name}: ${c.label}'),
                    subtitle: c.outcome == null ? null : Text(c.outcome!),
                    trailing: TextButton(
                      onPressed: () => _try(c),
                      child: const Text('Try'),
                    ),
                  ),
              ],
            ),
    );
  }
}
