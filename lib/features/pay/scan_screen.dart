import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart' hide GeoPoint;

import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../core/theme/tokens.dart';
import 'domain/upi_qr.dart';
import 'payment_screen.dart';

/// What the scanner is for.
enum ScanPurpose {
  /// Scan and pay: opens the payment screen.
  pay,

  /// Fill in a payee without paying (recording a past payment): returns the
  /// [UpiQr] to the caller.
  pick,
}

/// Full-screen QR scanner with a viewfinder, torch, gallery and "type a UPI
/// ID" escape hatch.
class ScanScreen extends ConsumerStatefulWidget {
  const ScanScreen({
    super.key,
    this.purpose = ScanPurpose.pay,
    this.payBack,
    this.openGallery = false,
  });

  final ScanPurpose purpose;

  /// Set when scanning to pay someone back for a split share.
  final PayBack? payBack;

  /// Go straight to the photo picker (Home's "QR from photo").
  final bool openGallery;

  @override
  ConsumerState<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends ConsumerState<ScanScreen> {
  late final MobileScannerController _controller = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
    autoStart: !widget.openGallery,
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  bool _handled = false;
  String? _hint;
  Timer? _hintTimer;

  @override
  void initState() {
    super.initState();
    if (widget.openGallery) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _pickFromGallery(popIfCancelled: true));
    }
  }

  @override
  void dispose() {
    _hintTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _showHint(String text) {
    _hintTimer?.cancel();
    setState(() => _hint = text);
    _hintTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _hint = null);
    });
  }

  void _onDetect(BarcodeCapture capture) {
    if (_handled) return;
    for (final b in capture.barcodes) {
      final raw = b.rawValue;
      if (raw == null) continue;
      try {
        _accept(UpiQr.parse(raw));
        return;
      } on UpiQrException catch (e) {
        _showHint(e.message);
      }
    }
  }

  Future<void> _pickFromGallery({bool popIfCancelled = false}) async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (!mounted) return;
    if (file == null) {
      if (popIfCancelled) context.pop();
      return;
    }
    final capture = await _controller.analyzeImage(
      file.path,
      formats: const [BarcodeFormat.qrCode],
    );
    if (!mounted) return;
    final raw = capture?.barcodes.map((b) => b.rawValue).nonNulls.firstOrNull;
    if (raw == null) {
      _showHint('No QR code found in that photo');
      if (widget.openGallery) await _controller.start();
      return;
    }
    try {
      _accept(UpiQr.parse(raw));
    } on UpiQrException catch (e) {
      _showHint(e.message);
      if (widget.openGallery) await _controller.start();
    }
  }

  void _accept(UpiQr qr) {
    if (_handled) return;
    _handled = true;
    HapticFeedback.mediumImpact();
    if (widget.purpose == ScanPurpose.pick) {
      context.pop(qr);
      return;
    }
    // Location is captured silently at the moment of the scan.
    final location = ref.read(locationServiceProvider).capture();
    context.pushReplacement(
      Routes.pay,
      extra: PaymentScreenArgs.pay(qr: qr, location: location, payBack: widget.payBack),
    );
  }

  Future<void> _typeUpiId() async {
    final qr = await showModalBottomSheet<UpiQr>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _UpiIdSheet(),
    );
    if (qr != null && mounted) _accept(qr);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            MobileScanner(
              controller: _controller,
              onDetect: _onDetect,
              errorBuilder: (context, error) => _CameraError(
                error: error,
                onGallery: _pickFromGallery,
                onType: _typeUpiId,
              ),
              placeholderBuilder: (_) => const ColoredBox(color: Colors.black),
            ),
            const _Viewfinder(),
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(Space.sm),
                    child: Row(
                      children: [
                        _GlassButton(
                          icon: Icons.close_rounded,
                          tooltip: 'Close',
                          onPressed: () => context.pop(),
                        ),
                        const Spacer(),
                        ValueListenableBuilder(
                          valueListenable: _controller,
                          builder: (context, state, _) => _GlassButton(
                            icon: state.torchState == TorchState.on
                                ? Icons.flashlight_on_rounded
                                : Icons.flashlight_off_rounded,
                            tooltip: 'Torch',
                            onPressed: state.torchState == TorchState.unavailable
                                ? null
                                : _controller.toggleTorch,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Space.lg),
                  Text(
                    widget.purpose == ScanPurpose.pay
                        ? 'Scan any UPI QR'
                        : 'Scan the payee\'s QR',
                    style: context.text.titleLarge?.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: Space.xs),
                  Text(
                    widget.purpose == ScanPurpose.pay
                        ? 'You\'ll pay in your own UPI app'
                        : 'Nothing is paid; this just fills in the payee',
                    style: context.text.bodyMedium?.copyWith(color: Colors.white70),
                  ),
                  const Spacer(),
                  AnimatedSwitcher(
                    duration: Motion.medium,
                    child: _hint == null
                        ? const SizedBox(height: 40)
                        : Container(
                            key: ValueKey(_hint),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.7),
                              borderRadius: Radii.pill,
                            ),
                            child: Text(
                              _hint!,
                              style: context.text.bodyMedium?.copyWith(color: Colors.white),
                            ),
                          ),
                  ),
                  const SizedBox(height: Space.lg),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.xl),
                    child: Row(
                      children: [
                        Expanded(
                          child: _GlassPill(
                            icon: Icons.photo_library_outlined,
                            label: 'From photo',
                            onPressed: _pickFromGallery,
                          ),
                        ),
                        const SizedBox(width: Space.md),
                        Expanded(
                          child: _GlassPill(
                            icon: Icons.alternate_email_rounded,
                            label: 'Type UPI ID',
                            onPressed: _typeUpiId,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Viewfinder extends StatelessWidget {
  const _Viewfinder();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final side = (box.maxWidth * 0.68).clamp(200.0, 320.0);
        final rect = Rect.fromCenter(
          center: Offset(box.maxWidth / 2, box.maxHeight * 0.46),
          width: side,
          height: side,
        );
        return IgnorePointer(
          child: CustomPaint(
            size: Size(box.maxWidth, box.maxHeight),
            painter: _ViewfinderPainter(rect, context.scheme.primary),
          ),
        );
      },
    );
  }
}

class _ViewfinderPainter extends CustomPainter {
  _ViewfinderPainter(this.window, this.accent);
  final Rect window;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final rr = RRect.fromRectAndRadius(window, const Radius.circular(28));
    final scrim = Path()
      ..addRect(Offset.zero & size)
      ..addRRect(rr)
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(scrim, Paint()..color = Colors.black.withValues(alpha: 0.55));

    final corner = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    const len = 34.0;
    const r = 28.0;
    final l = window.left, t = window.top, rt = window.right, b = window.bottom;
    canvas
      ..drawPath(
        Path()
          ..moveTo(l, t + len)
          ..lineTo(l, t + r)
          ..arcToPoint(Offset(l + r, t), radius: const Radius.circular(r))
          ..lineTo(l + len, t),
        corner,
      )
      ..drawPath(
        Path()
          ..moveTo(rt - len, t)
          ..lineTo(rt - r, t)
          ..arcToPoint(Offset(rt, t + r), radius: const Radius.circular(r))
          ..lineTo(rt, t + len),
        corner,
      )
      ..drawPath(
        Path()
          ..moveTo(rt, b - len)
          ..lineTo(rt, b - r)
          ..arcToPoint(Offset(rt - r, b), radius: const Radius.circular(r))
          ..lineTo(rt - len, b),
        corner,
      )
      ..drawPath(
        Path()
          ..moveTo(l + len, b)
          ..lineTo(l + r, b)
          ..arcToPoint(Offset(l, b - r), radius: const Radius.circular(r))
          ..lineTo(l, b - len),
        corner,
      );
  }

  @override
  bool shouldRepaint(_ViewfinderPainter old) => old.window != window || old.accent != accent;
}

class _GlassButton extends StatelessWidget {
  const _GlassButton({required this.icon, required this.tooltip, this.onPressed});
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    style: IconButton.styleFrom(
      backgroundColor: Colors.white.withValues(alpha: 0.16),
      foregroundColor: Colors.white,
      disabledForegroundColor: Colors.white38,
      fixedSize: const Size(48, 48),
    ),
    icon: Icon(icon),
  );
}

class _GlassPill extends StatelessWidget {
  const _GlassPill({required this.icon, required this.label, required this.onPressed});
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    onPressed: onPressed,
    style: FilledButton.styleFrom(
      backgroundColor: Colors.white.withValues(alpha: 0.16),
      foregroundColor: Colors.white,
      minimumSize: const Size.fromHeight(52),
      shape: const StadiumBorder(),
    ),
    icon: Icon(icon, size: 20),
    label: Text(label),
  );
}

class _CameraError extends StatelessWidget {
  const _CameraError({required this.error, required this.onGallery, required this.onType});
  final MobileScannerException error;
  final VoidCallback onGallery;
  final VoidCallback onType;

  @override
  Widget build(BuildContext context) {
    final denied = error.errorCode == MobileScannerErrorCode.permissionDenied;
    return ColoredBox(
      color: Colors.black,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(Space.xxxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.no_photography_outlined, color: Colors.white70, size: 48),
              const SizedBox(height: Space.lg),
              Text(
                denied ? 'Camera access is off' : 'The camera isn\'t available',
                style: context.text.titleLarge?.copyWith(color: Colors.white),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: Space.sm),
              Text(
                denied
                    ? 'Allow camera access in Android settings to scan, or use a photo of the QR or type the UPI ID.'
                    : 'Use a photo of the QR, or type the UPI ID.',
                style: context.text.bodyMedium?.copyWith(color: Colors.white70),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Type UPI ID": for when there's no QR to scan.
class _UpiIdSheet extends StatefulWidget {
  const _UpiIdSheet();

  @override
  State<_UpiIdSheet> createState() => _UpiIdSheetState();
}

class _UpiIdSheetState extends State<_UpiIdSheet> {
  final _vpa = TextEditingController();
  final _name = TextEditingController();
  String? _error;

  static final _vpaPattern = RegExp(r'^[a-zA-Z0-9.\-_]{2,256}@[a-zA-Z][a-zA-Z0-9.\-]{1,64}$');

  void _submit() {
    final vpa = _vpa.text.trim();
    if (!_vpaPattern.hasMatch(vpa)) {
      setState(() => _error = 'Enter a UPI ID like name@bank');
      return;
    }
    final b = StringBuffer('upi://pay?pa=${Uri.encodeQueryComponent(vpa).replaceAll('%40', '@')}');
    final name = _name.text.trim();
    if (name.isNotEmpty) b.write('&pn=${Uri.encodeQueryComponent(name)}');
    Navigator.pop(context, UpiQr.parse(b.toString()));
  }

  @override
  void dispose() {
    _vpa.dispose();
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        Space.xxl,
        0,
        Space.xxl,
        Space.xxl + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Pay a UPI ID', style: context.text.headlineSmall),
          const SizedBox(height: Space.lg),
          TextField(
            controller: _vpa,
            autofocus: true,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: 'UPI ID',
              hintText: 'name@okbank',
              errorText: _error,
            ),
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
          ),
          const SizedBox(height: Space.md),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: const InputDecoration(labelText: 'Name (optional)'),
          ),
          const SizedBox(height: Space.xl),
          FilledButton(onPressed: _submit, child: const Text('Continue')),
        ],
      ),
    );
  }
}
