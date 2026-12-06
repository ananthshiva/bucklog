import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../core/data/settings_repository.dart';
import '../../core/theme/tokens.dart';
import '../../services/security/device_auth.dart';
import '../home/home_screen.dart' show BucklogWordmark;
import '../lock/app_lock.dart';

/// First launch: what Bucklog is, how paying works, and two choices
/// (photo panel, app lock). Three pages, skippable.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pages = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await ref.read(settingsRepoProvider).setOnboarded();
    if (mounted) context.go(Routes.home);
  }

  void _next() {
    if (_page == 2) {
      _finish();
    } else {
      _pages.nextPage(duration: Motion.slow, curve: Motion.emphasized);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.page, Space.md, Space.sm, 0),
              child: Row(
                children: [
                  const BucklogWordmark(),
                  const Spacer(),
                  Visibility.maintain(
                    visible: _page < 2,
                    child: TextButton(onPressed: _finish, child: const Text('Skip')),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pages,
                onPageChanged: (p) => setState(() => _page = p),
                children: const [_Welcome(), _HowItWorks(), _Choices()],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.page, 0, Space.page, Space.lg),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < 3; i++)
                        AnimatedContainer(
                          duration: Motion.medium,
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: i == _page ? 22 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: i == _page ? context.scheme.primary : c.line,
                            borderRadius: Radii.pill,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: Space.lg),
                  FilledButton(
                    onPressed: _next,
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                    child: Text(_page == 2 ? 'Start using Bucklog' : 'Next'),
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

class _Page extends StatelessWidget {
  const _Page({required this.art, required this.title, required this.body, this.extra});
  final Widget art;
  final String title, body;
  final Widget? extra;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(Space.xxl, Space.xxxl, Space.xxl, Space.lg),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        art,
        const SizedBox(height: Space.xxxl),
        Text(title, style: context.text.displaySmall),
        const SizedBox(height: Space.md),
        Text(body, style: context.text.bodyLarge?.copyWith(color: context.colors.inkMuted)),
        if (extra != null) ...[const SizedBox(height: Space.xl), extra!],
      ],
    ),
  );
}

class _Welcome extends StatelessWidget {
  const _Welcome();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return _Page(
      art: Container(
        padding: const EdgeInsets.all(Space.xl),
        decoration: BoxDecoration(color: c.hero, borderRadius: BorderRadius.circular(Radii.xl)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('₹340 to Sharma Store', style: context.text.titleMedium?.copyWith(color: c.onHero)),
            const SizedBox(height: Space.xs),
            Text(
              'Groceries · "Atta, dal, oil" · Indiranagar',
              style: context.text.bodyMedium?.copyWith(color: c.onHeroMuted),
            ),
          ],
        ),
      ),
      title: 'Every rupee,\nexplained.',
      body:
          'UPI apps tell you who you paid. Bucklog remembers what it was for: a tag, a note, '
          'a photo and the place, so a month later it still makes sense.',
    );
  }
}

class _HowItWorks extends StatelessWidget {
  const _HowItWorks();

  @override
  Widget build(BuildContext context) {
    Widget step(IconData icon, String title, String text) => Padding(
      padding: const EdgeInsets.only(bottom: Space.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: context.scheme.primaryContainer, shape: BoxShape.circle),
            child: Icon(icon, color: context.scheme.onPrimaryContainer),
          ),
          const SizedBox(width: Space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.text.titleMedium),
                Text(text, style: context.text.bodyMedium?.copyWith(color: context.colors.inkMuted)),
              ],
            ),
          ),
        ],
      ),
    );
    return _Page(
      art: const SizedBox.shrink(),
      title: 'Pay the way\nyou already do.',
      body: 'Bucklog never touches your money or your PIN.',
      extra: Column(
        children: [
          step(Icons.currency_rupee_rounded, 'Pay with UPI in Bucklog', 'Type the amount, pick a tag. Everything else is optional.'),
          step(Icons.account_balance_wallet_outlined, 'Scan and pay in your UPI app', 'GPay, PhonePe or Paytm opens. Scan the QR there and enter your PIN.'),
          step(Icons.check_circle_outline_rounded, 'Say if it went through', 'Only confirmed payments count. Anything unanswered waits in Needs you.'),
        ],
      ),
    );
  }
}

class _Choices extends ConsumerWidget {
  const _Choices();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider).value ?? const AppSettings();
    final repo = ref.read(settingsRepoProvider);
    return _Page(
      art: const SizedBox.shrink(),
      title: 'Yours alone.',
      body:
          'No account, no sign-up. Your payments stay on this phone, encrypted. '
          'Only bill text you choose to split is sent to AI, and nothing is kept there.',
      extra: Material(
        color: context.colors.card,
        shape: RoundedRectangleBorder(borderRadius: Radii.card, side: BorderSide(color: context.colors.line)),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            SwitchListTile(
              secondary: const Icon(Icons.photo_camera_outlined),
              title: const Text('Photo on payment screen'),
              subtitle: const Text('Snap the bill or item as you pay'),
              value: s.photoOnPayment,
              onChanged: repo.setPhotoOnPayment,
            ),
            SwitchListTile(
              secondary: const Icon(Icons.lock_outline_rounded),
              title: const Text('App lock'),
              subtitle: const Text('Recommended: fingerprint, face or phone PIN'),
              value: s.appLock,
              onChanged: (on) async {
                final r = await ref.read(deviceAuthProvider).authenticate(on ? 'Turn on app lock' : 'Turn off app lock');
                if (r == AuthOutcome.ok) await repo.setAppLock(on);
              },
            ),
          ],
        ),
      ),
    );
  }
}
