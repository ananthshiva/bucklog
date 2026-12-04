import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/common.dart';
import '../../../services/camera/camera_session.dart';

/// The payment screen's photo panel: a live camera view with one shutter
/// button; once taken, the photo with Retake. Optionally a gallery button
/// (recording past payments).
///
/// The photo is optional and never blocks paying.
class CameraPanel extends ConsumerStatefulWidget {
  const CameraPanel({
    super.key,
    required this.photoPath,
    required this.onPhoto,
    this.allowGallery = false,
  });

  /// Current photo (in the photo store), or null.
  final String? photoPath;

  /// Called with the stored photo's path, or null when removed for a retake.
  final ValueChanged<String?> onPhoto;
  final bool allowGallery;

  @override
  ConsumerState<CameraPanel> createState() => _CameraPanelState();
}

enum _State { idle, starting, live, busy, denied, unavailable }

class _CameraPanelState extends ConsumerState<CameraPanel> with WidgetsBindingObserver {
  CameraSession? _session;
  _State _state = _State.idle;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.photoPath == null) _start();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _session?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The camera must be released while another app (the UPI app) runs.
    if (state == AppLifecycleState.inactive || state == AppLifecycleState.paused) {
      _stop();
    } else if (state == AppLifecycleState.resumed &&
        widget.photoPath == null &&
        _state == _State.idle) {
      _start();
    }
  }

  Future<void> _start() async {
    if (_state == _State.starting || _state == _State.live) return;
    setState(() => _state = _State.starting);
    final session = ref.read(cameraSessionFactoryProvider)();
    try {
      await session.start();
      if (!mounted) {
        await session.dispose();
        return;
      }
      _session = session;
      setState(() => _state = _State.live);
    } on CameraSessionException catch (e) {
      await session.dispose();
      if (!mounted) return;
      setState(
        () => _state = e.failure == CameraFailure.denied ? _State.denied : _State.unavailable,
      );
    }
  }

  Future<void> _stop() async {
    final s = _session;
    _session = null;
    if (mounted && (_state == _State.live || _state == _State.starting)) {
      setState(() => _state = _State.idle);
    }
    await s?.dispose();
  }

  Future<void> _shoot() async {
    final s = _session;
    if (s == null || _state != _State.live) return;
    HapticFeedback.mediumImpact();
    setState(() => _state = _State.busy);
    try {
      final temp = await s.takePicture();
      final stored = await ref.read(photoStoreProvider).importPhoto(temp);
      await _stop();
      widget.onPhoto(stored);
    } catch (_) {
      if (!mounted) return;
      setState(() => _state = _State.live);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Couldn\'t take the photo. Try again.')),
      );
    }
  }

  Future<void> _fromGallery() async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (file == null || !mounted) return;
    final stored = await ref.read(photoStoreProvider).importPhoto(file.path);
    await _stop();
    widget.onPhoto(stored);
  }

  void _retake() {
    widget.onPhoto(null);
    _start();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final photo = widget.photoPath;
    return ClipRRect(
      borderRadius: BorderRadius.circular(Radii.lg),
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: c.ink),
            if (photo != null)
              Image.file(
                File(photo),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              )
            else if (_state == _State.live || _state == _State.busy)
              _CoverPreview(session: _session!)
            else
              _Placeholder(
                state: _state,
                onEnable: _start,
              ),
            // Controls
            Positioned(
              left: Space.md,
              right: Space.md,
              bottom: Space.md,
              child: Row(
                children: [
                  if (widget.allowGallery && photo == null)
                    _PanelButton(
                      icon: Icons.photo_library_outlined,
                      label: 'Gallery',
                      onTap: _fromGallery,
                    )
                  else
                    const SizedBox(width: 48),
                  const Spacer(),
                  if (photo == null)
                    _Shutter(
                      enabled: _state == _State.live,
                      busy: _state == _State.busy,
                      onTap: _shoot,
                    )
                  else
                    _PanelButton(
                      icon: Icons.refresh_rounded,
                      label: 'Retake',
                      onTap: _retake,
                      wide: true,
                    ),
                  const Spacer(),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            if (photo == null)
              Positioned(
                top: Space.md,
                left: Space.md,
                child: StatusPill(
                  label: 'Photo · optional',
                  color: Colors.white,
                  background: Colors.black.withValues(alpha: 0.45),
                  icon: Icons.photo_camera_outlined,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CoverPreview extends StatelessWidget {
  const _CoverPreview({required this.session});
  final CameraSession session;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.cover,
      clipBehavior: Clip.hardEdge,
      child: SizedBox(
        width: 300,
        height: 300 / session.aspectRatio,
        child: session.buildPreview(),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.state, required this.onEnable});
  final _State state;
  final VoidCallback onEnable;

  @override
  Widget build(BuildContext context) {
    final (icon, text) = switch (state) {
      _State.denied => (Icons.no_photography_outlined, 'Camera access is off'),
      _State.unavailable => (Icons.no_photography_outlined, 'Camera unavailable'),
      _ => (Icons.photo_camera_outlined, 'Starting camera…'),
    };
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white60, size: 32),
          const SizedBox(height: Space.sm),
          Text(text, style: context.text.bodyMedium?.copyWith(color: Colors.white70)),
          if (state == _State.denied || state == _State.idle) ...[
            const SizedBox(height: Space.xs),
            TextButton(
              onPressed: onEnable,
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              child: Text(state == _State.denied ? 'Allow camera' : 'Start camera'),
            ),
          ],
        ],
      ),
    );
  }
}

class _Shutter extends StatelessWidget {
  const _Shutter({required this.enabled, required this.busy, required this.onTap});
  final bool enabled, busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Take photo',
      enabled: enabled,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: AnimatedOpacity(
          duration: Motion.fast,
          opacity: enabled || busy ? 1 : 0.4,
          child: Container(
            width: 64,
            height: 64,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
            ),
            child: busy
                ? const Padding(
                    padding: EdgeInsets.all(14),
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                  )
                : const DecoratedBox(
                    decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  ),
          ),
        ),
      ),
    );
  }
}

class _PanelButton extends StatelessWidget {
  const _PanelButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.wide = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final style = FilledButton.styleFrom(
      backgroundColor: Colors.black.withValues(alpha: 0.5),
      foregroundColor: Colors.white,
      minimumSize: const Size(48, 44),
      padding: EdgeInsets.symmetric(horizontal: wide ? 18 : 12),
      shape: const StadiumBorder(),
    );
    return wide
        ? FilledButton.icon(
            onPressed: onTap,
            style: style,
            icon: Icon(icon, size: 18),
            label: Text(label),
          )
        : Tooltip(
            message: label,
            child: FilledButton(
              onPressed: onTap,
              style: style,
              child: Icon(icon, size: 20, semanticLabel: label),
            ),
          );
  }
}
