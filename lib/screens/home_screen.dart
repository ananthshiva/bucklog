import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../data/attempt_log.dart';
import '../domain/upi_qr.dart';
import '../services/upi_launcher.dart';
import 'confirm_sheet.dart';
import 'log_screen.dart';
import 'pay_screen.dart';
import 'scan_screen.dart';
import 'scanner_probe_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _launcher = UpiLauncher();
  final _log = AttemptLog();
  List<InstalledUpiApp>? _apps;
  List<Attempt> _attempts = [];
  String? _detectError;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _load();
    // Architecture Plan, handoff step 6: on every start, ask about any
    // payment still pending from an earlier session.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _checkCaptured();
      await _askAboutPending();
    });
    _lifecycle = AppLifecycleListener(onResume: _checkCaptured);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  /// If another app (e.g. Dhyan Pay) sent the spike a upi:// link, show it.
  Future<void> _checkCaptured() async {
    final c = await _launcher.takeCapturedLink();
    if (c == null || !mounted) return;
    final open = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Captured a UPI link'),
        content: SelectableText(
          'From: ${c.from.isEmpty ? 'unknown' : c.from}\n\n${c.link}\n\n${c.detail}',
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await Clipboard.setData(
                ClipboardData(text: 'from=${c.from}\n${c.link}\n${c.detail}'),
              );
              if (ctx.mounted) Navigator.pop(ctx, false);
            },
            child: const Text('Copy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Open in Pay screen'),
          ),
        ],
      ),
    );
    if (open == true) await _open(c.link);
  }

  Future<void> _load() async {
    List<InstalledUpiApp> apps;
    try {
      apps = await _launcher.installedApps();
      _detectError = null;
    } catch (e) {
      apps = [];
      _detectError = '$e';
    }
    final attempts = await _log.all();
    if (!mounted) return;
    setState(() {
      _apps = apps;
      _attempts = attempts;
    });
  }

  Future<void> _askAboutPending() async {
    final pending = (await _log.all())
        .where((a) => a.outcome == Outcome.pending)
        .toList();
    for (final a in pending) {
      if (!mounted) return;
      await askDidItGoThrough(context, a, _log, fromEarlierSession: true);
    }
    _load();
  }

  Future<void> _open(String text) async {
    UpiQr qr;
    try {
      qr = UpiQr.parse(text);
    } on UpiQrException catch (e) {
      _snack(e.message);
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PayScreen(qr: qr, installed: _apps ?? const []),
      ),
    );
    _load();
  }

  Future<void> _scanLive() async {
    final text = await Navigator.of(context)
        .push<String>(MaterialPageRoute(builder: (_) => const ScanScreen()));
    if (text != null) await _open(text);
  }

  Future<void> _scanGallery() async {
    final img = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (img == null) return;
    final controller = MobileScannerController(autoStart: false);
    try {
      final capture = await controller.analyzeImage(
        img.path,
        formats: [BarcodeFormat.qrCode],
      );
      final value = capture?.barcodes
          .map((b) => b.rawValue)
          .whereType<String>()
          .firstOrNull;
      if (value == null) {
        _snack('No QR code found in that image');
      } else {
        await _open(value);
      }
    } catch (e) {
      _snack('Could not read the image: $e');
    } finally {
      controller.dispose();
    }
  }

  Future<void> _paste() async {
    final clip = (await Clipboard.getData('text/plain'))?.text ?? '';
    if (!mounted) return;
    final ctl = TextEditingController(
      text: clip.startsWith('upi://') ? clip : '',
    );
    final text = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Paste a UPI link'),
        content: TextField(
          controller: ctl,
          maxLines: 4,
          decoration: const InputDecoration(hintText: 'upi://pay?pa=...'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, ctl.text),
            child: const Text('Open'),
          ),
        ],
      ),
    );
    if (text != null && text.trim().isNotEmpty) await _open(text);
  }

  void _snack(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final apps = _apps;
    return Scaffold(
      appBar: AppBar(title: const Text('Bucklog UPI spike')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Scan a UPI QR, then open it in each UPI app with the amount filled in. '
              'Pay ₹1, come back, and record what happened.',
              style: t.bodyMedium,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _scanLive,
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text('Scan QR'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _scanGallery,
                    icon: const Icon(Icons.photo),
                    label: const Text('From gallery'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _paste,
                    icon: const Icon(Icons.link),
                    label: const Text('Paste link'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () async {
                await Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => const LogScreen()));
                _load();
              },
              icon: const Icon(Icons.table_chart),
              label: Text('Test matrix and log (${_attempts.length})'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ScannerProbeScreen()),
              ),
              icon: const Icon(Icons.travel_explore),
              label: const Text('Scanner probe: open a UPI app\'s own scanner'),
            ),
            const SizedBox(height: 24),
            Text('UPI apps on this phone', style: t.titleMedium),
            const SizedBox(height: 4),
            if (apps == null)
              const LinearProgressIndicator()
            else ...[
              for (final target in UpiTarget.all)
                _appRow(
                  target,
                  apps.where((a) => a.package == target.package).firstOrNull,
                ),
              for (final other in apps.where(
                (a) => UpiTarget.all.every((t) => t.package != a.package),
              ))
                ListTile(
                  dense: true,
                  leading: const Icon(Icons.apps),
                  title: Text(other.label),
                  subtitle: Text('${other.package}  ${other.version}'),
                ),
              if (_detectError != null)
                Text('Detection failed: $_detectError', style: t.bodySmall),
              if (apps.isEmpty)
                Text(
                  'No app answers upi:// links. Check the <queries> entry in the manifest.',
                  style: t.bodySmall,
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _appRow(UpiTarget target, InstalledUpiApp? found) => ListTile(
    dense: true,
    leading: Icon(
      found != null ? Icons.check_circle : Icons.cancel,
      color: found != null ? Colors.green : Colors.grey,
    ),
    title: Text(target.name),
    subtitle: Text(
      found == null
          ? 'Not found on this phone'
          : 'Installed · v${found.version}'
                '${found.opensUpiLinks ? '' : ' · did not answer the upi://pay probe'}',
    ),
  );
}
