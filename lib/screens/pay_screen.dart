import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/attempt_log.dart';
import '../domain/upi_qr.dart';
import '../services/qr_png.dart';
import '../services/upi_launcher.dart';
import 'confirm_sheet.dart';

class PayScreen extends StatefulWidget {
  const PayScreen({super.key, required this.qr, required this.installed});
  final UpiQr qr;
  final List<InstalledUpiApp> installed;

  @override
  State<PayScreen> createState() => _PayScreenState();
}

class _PayScreenState extends State<PayScreen> {
  final _amount = TextEditingController();
  final _launcher = UpiLauncher();
  final _log = AttemptLog();
  String _variant = 'raw';
  bool _plain = false;
  bool _imageWithAmount = false;
  bool _busy = false;

  UpiQr get qr => widget.qr;

  @override
  void initState() {
    super.initState();
    if (qr.hasAmount) _amount.text = formatPaise(qr.amountPaise!);
    _amount.addListener(() => setState(() {}));
  }

  int? get _paise =>
      qr.hasAmount ? qr.amountPaise : parseRupeesToPaise(_amount.text);

  static const _variants = {
    'raw': 'Raw QR (spec)',
    'minimal': 'Minimal link',
    'minimal_mc': 'Minimal + mc',
    'no_amount': 'No amount (type it in the app)',
    'mode02': 'Raw + mode=02 (QR)',
    'app_scheme': 'App-specific scheme',
  };

  String? get _link {
    try {
      switch (_variant) {
        case 'minimal':
          return qr.buildMinimalLink(amountPaise: _paise);
        case 'minimal_mc':
          return qr.buildMinimalLink(amountPaise: _paise, keepMc: true);
        case 'no_amount':
          return qr.raw;
        case 'mode02':
          final l = qr.buildLink(amountPaise: _paise);
          return qr.params.containsKey('mode') ? l : '$l&mode=02&purpose=00';
        default: // raw, app_scheme
          return qr.buildLink(amountPaise: _paise);
      }
    } on UpiQrException {
      return null;
    }
  }

  /// For the app-specific variant, swap upi://pay for the app's own scheme.
  String? _linkFor(UpiTarget target) {
    final l = _link;
    if (l == null || _variant != 'app_scheme') return l;
    final scheme = switch (target.name) {
      'GPay' => 'tez://upi/pay',
      'PhonePe' => 'phonepe://pay',
      'Paytm' => 'paytmmp://pay',
      _ => null,
    };
    if (scheme == null) return l;
    return l.replaceFirst(RegExp(r'^upi://pay', caseSensitive: false), scheme);
  }

  Map<String, bool> _canShare = {};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_canShare.isEmpty) _checkShare();
  }

  Future<void> _checkShare() async {
    final m = <String, bool>{};
    for (final t in UpiTarget.all) {
      try {
        m[t.name] = await _launcher.canShareImage(t);
      } catch (_) {
        m[t.name] = false;
      }
    }
    if (mounted) setState(() => _canShare = m);
  }

  Future<void> _pay(
    UpiTarget target, {
    bool openOnly = false,
    bool shareImage = false,
    bool cameraStyle = false,
    String? sharePackage,
  }) async {
    final imageText = _imageWithAmount ? (_link ?? qr.raw) : qr.raw;
    final link = (shareImage || sharePackage != null)
        ? imageText
        : _linkFor(target);
    if (link == null || _busy) return;
    setState(() => _busy = true);
    final installed = widget.installed
        .where((a) => a.package == target.package)
        .firstOrNull;
    final a = Attempt(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      at: DateTime.now(),
      app: target.name,
      appVersion: installed?.version ?? '',
      merchant: qr.isMerchant,
      signed: qr.isSigned,
      amountInQr: qr.hasAmount,
      amountPaise: _paise ?? 0,
      variant: (shareImage && _imageWithAmount)
          ? 'share_image+amount'
          : sharePackage != null
          ? 'share_image_to:${sharePackage.isEmpty ? 'share_sheet' : sharePackage}'
          : cameraStyle
          ? 'camera_style:$_variant'
          : shareImage
          ? 'share_image'
          : openOnly
          ? 'open_app'
          : (_plain ? '$_variant+plain' : _variant),
      link: link,
      rawQr: qr.raw,
    );
    // Saved as pending before leaving, so it survives the app being killed.
    await _log.save(a);
    if (sharePackage != null) {
      a.result = await _launcher.sharePngTo(
        await writeQrPng(imageText),
        sharePackage,
      );
    } else if (cameraStyle) {
      a.result = await _launcher.launchLikeCamera(link);
    } else if (shareImage) {
      // Hand the UPI app the QR as a picture: it reads it like a scan.
      await Clipboard.setData(ClipboardData(text: formatPaise(_paise ?? 0)));
      a.result = await _launcher.shareImage(
        await writeQrPng(imageText),
        target,
      );
    } else if (openOnly) {
      // Fallback path: copy the UPI ID, open the app, user pays inside it.
      await Clipboard.setData(ClipboardData(text: qr.payeeVpa));
      // Paytm: go straight to its scanner (found by the scanner probe).
      if (target.name == 'Paytm') {
        a.result = await _launcher.launchPlain(
          'paytmmp://cash_wallet?featuretype=scanner',
          target,
        );
        if (a.result!.error != null) a.result = await _launcher.openApp(target);
      } else {
        a.result = await _launcher.openApp(target);
      }
    } else {
      a.result = _plain
          ? await _launcher.launchPlain(link, target)
          : await _launcher.launch(link, target);
    }
    await _log.save(a);
    if (!mounted) return;
    setState(() => _busy = false);
    await askDidItGoThrough(context, a, _log);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${target.name}: ${a.outcome.label} · ${a.result!.summary}',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final link = _link;
    return Scaffold(
      appBar: AppBar(title: const Text('Pay')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(qr.payeeName ?? qr.payeeVpa, style: t.headlineSmall),
          Text(qr.payeeVpa, style: t.bodyMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              Chip(label: Text(qr.isMerchant ? 'Merchant QR' : 'Personal QR')),
              if (qr.merchantCode != null)
                Chip(label: Text('mc ${qr.merchantCode}')),
              if (qr.isSigned) const Chip(label: Text('Signed')),
              if (qr.txnRef != null) Chip(label: Text('tr ${qr.txnRef}')),
              Chip(
                label: Text(qr.hasAmount ? 'Amount in QR' : 'No amount in QR'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _amount,
            readOnly: qr.hasAmount,
            autofocus: !qr.hasAmount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            ],
            style: t.headlineMedium,
            decoration: InputDecoration(
              prefixText: '₹ ',
              labelText: 'Amount',
              helperText: qr.hasAmount
                  ? 'Fixed by the QR'
                  : 'Use ₹1 for the test matrix',
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Text('Link sent to the UPI app', style: t.titleSmall),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final e in _variants.entries)
                ChoiceChip(
                  label: Text(e.value),
                  selected: _variant == e.key,
                  onSelected: (_) => setState(() => _variant = e.key),
                ),
            ],
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Plain launch (no result back)'),
            subtitle: const Text(
              'Opens the link like a browser would, so the UPI app can\'t see Bucklog called it',
            ),
            value: _plain,
            onChanged: (v) => setState(() => _plain = v),
          ),
          const SizedBox(height: 6),
          SelectableText(
            link ?? 'Enter an amount',
            style: t.bodySmall?.copyWith(fontFamily: 'monospace'),
          ),
          const SizedBox(height: 16),
          Text('Open in', style: t.titleSmall),
          const SizedBox(height: 6),
          for (final target in UpiTarget.all) _payButton(target),
          const SizedBox(height: 12),
          Text('Or share the QR as an image to', style: t.titleSmall),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Put the amount in the QR image'),
            subtitle: const Text(
              'Uses the selected link (with am) instead of the QR as scanned',
            ),
            value: _imageWithAmount,
            onChanged: (v) => setState(() => _imageWithAmount = v),
          ),
          Text(
            'The QR is sent unchanged, as a picture, like sharing it from the gallery. '
            'Type the amount in the UPI app if it asks (it\'s copied).',
            style: t.bodySmall,
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final target in UpiTarget.all)
                OutlinedButton(
                  onPressed: _busy
                      ? null
                      : () => _pay(target, shareImage: true),
                  child: Text(
                    '${target.name}${_canShare[target.name] == true ? '' : ' (no share target)'}',
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text('Like the phone camera', style: t.titleSmall),
          Text(
            'Camera style sends the selected link with no target app and no result, exactly as a camera app does. '
            'Lens / share sheet send the QR picture, so Lens or another scanner reads it.',
            style: t.bodySmall,
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              FilledButton.tonal(
                onPressed: _busy || _link == null
                    ? null
                    : () => _pay(
                        const UpiTarget('Camera style', null),
                        cameraStyle: true,
                      ),
                child: const Text('Camera style'),
              ),
              OutlinedButton(
                onPressed: _busy
                    ? null
                    : () => _pay(
                        const UpiTarget('Google Lens', null),
                        sharePackage: 'com.google.ar.lens',
                      ),
                child: const Text('Lens app'),
              ),
              OutlinedButton(
                onPressed: _busy
                    ? null
                    : () => _pay(
                        const UpiTarget('Google app (Lens)', null),
                        sharePackage: 'com.google.android.googlequicksearchbox',
                      ),
                child: const Text('Google app (Lens)'),
              ),
              OutlinedButton(
                onPressed: _busy
                    ? null
                    : () => _pay(
                        const UpiTarget('Share sheet', null),
                        sharePackage: '',
                      ),
                child: const Text('Share sheet…'),
              ),
            ],
          ),
          const SizedBox(height: 4),
          OutlinedButton.icon(
            onPressed: link == null || _busy
                ? null
                : () => _pay(UpiTarget.chooser),
            icon: const Icon(Icons.more_horiz),
            label: const Text('Android chooser (any UPI app)'),
          ),
        ],
      ),
    );
  }

  Widget _payButton(UpiTarget target) {
    final installed = widget.installed.any((a) => a.package == target.package);
    final enabled = _link != null && !_busy;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Expanded(
            child: FilledButton.tonal(
              onPressed: enabled ? () => _pay(target) : null,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              child: Text(
                installed
                    ? 'Pay with ${target.name}'
                    : '${target.name} (not detected, try anyway)',
              ),
            ),
          ),
          const SizedBox(width: 6),
          // Fallback: open the app without a link; UPI ID is copied.
          OutlinedButton(
            onPressed: enabled ? () => _pay(target, openOnly: true) : null,
            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
            child: const Text('Open app'),
          ),
        ],
      ),
    );
  }
}
