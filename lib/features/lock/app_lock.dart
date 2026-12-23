import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/theme/tokens.dart';
import '../../services/security/device_auth.dart';
import '../home/home_screen.dart' show BucklogWordmark;

final deviceAuthProvider = Provider((ref) => DeviceAuth());
final windowSecurityProvider = Provider((ref) => const WindowSecurity());

/// Locks again after this long in the background (spec: 5 minutes).
const lockAfter = Duration(minutes: 5);

/// Whether the app is locked right now.
class AppLockController extends Notifier<bool> {
  DateTime? _backgroundedAt;
  bool _prompting = false;

  @override
  bool build() => false;

  bool get _enabled => ref.read(settingsProvider).value?.appLock ?? false;

  /// Called once settings have loaded at launch.
  void lockIfEnabled() {
    if (_enabled) state = true;
  }

  void onBackground() {
    _backgroundedAt ??= ref.read(clockProvider)();
  }

  void onForeground() {
    final at = _backgroundedAt;
    _backgroundedAt = null;
    if (at == null || !_enabled || _prompting) return;
    if (ref.read(clockProvider)().difference(at) >= lockAfter) state = true;
  }

  Future<void> unlock() async {
    if (_prompting) return;
    _prompting = true;
    try {
      final r = await ref.read(deviceAuthProvider).authenticate('Unlock Bucklog');
      if (r == AuthOutcome.ok || r == AuthOutcome.unavailable) {
        // If the phone's screen lock was removed, the app lock can't work;
        // don't lock the person out of their own data.
        state = false;
      }
    } finally {
      _prompting = false;
    }
  }
}

final appLockProvider = NotifierProvider<AppLockController, bool>(AppLockController.new);

/// Wraps the whole app: shows the lock screen over it while locked, and keeps
/// the app out of the recent-apps preview while the lock is on.
class AppLockGate extends ConsumerStatefulWidget {
  const AppLockGate({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends ConsumerState<AppLockGate> with WidgetsBindingObserver {
  bool _checkedAtLaunch = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final lock = ref.read(appLockProvider.notifier);
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      lock.onBackground();
    } else if (state == AppLifecycleState.resumed) {
      lock.onForeground();
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    ref.listen(settingsProvider.select((s) => s.value?.appLock), (_, on) {
      ref.read(windowSecurityProvider).setSecure(on ?? false);
    });
    if (!settings.hasValue) return const ColoredBox(color: Palette.paper);
    // Watched before the launch check: otherwise the first build doesn't
    // subscribe, and the lock screen stays up after a successful unlock.
    var locked = ref.watch(appLockProvider);
    if (!_checkedAtLaunch) {
      _checkedAtLaunch = true;
      ref.read(windowSecurityProvider).setSecure(settings.value!.appLock);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(appLockProvider.notifier).lockIfEnabled();
      });
      // The lock itself is set after this frame; cover the app from the start.
      locked = locked || settings.value!.appLock;
    }
    return Stack(
      children: [
        // Kept alive underneath so navigation state survives a lock.
        Offstage(offstage: locked, child: TickerMode(enabled: !locked, child: widget.child)),
        if (locked) const _LockScreen(),
      ],
    );
  }
}

class _LockScreen extends ConsumerStatefulWidget {
  const _LockScreen();

  @override
  ConsumerState<_LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<_LockScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && ref.read(appLockProvider)) ref.read(appLockProvider.notifier).unlock();
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: c.paper,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Space.xxl),
          child: Column(
            children: [
              const Spacer(flex: 2),
              const BucklogWordmark(size: 28),
              const SizedBox(height: Space.xxxl),
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(color: context.scheme.primaryContainer, shape: BoxShape.circle),
                child: Icon(Icons.lock_rounded, size: 32, color: context.scheme.onPrimaryContainer),
              ),
              const SizedBox(height: Space.lg),
              Text('Bucklog is locked', style: context.text.headlineSmall),
              const SizedBox(height: Space.xs),
              Text(
                'Use your fingerprint, face or phone PIN.',
                style: context.text.bodyMedium?.copyWith(color: c.inkMuted),
              ),
              const Spacer(flex: 3),
              FilledButton.icon(
                onPressed: () => ref.read(appLockProvider.notifier).unlock(),
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                icon: const Icon(Icons.fingerprint_rounded),
                label: const Text('Unlock'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
