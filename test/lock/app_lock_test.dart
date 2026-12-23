import 'package:bucklog/app/app.dart';
import 'package:bucklog/app/providers.dart';
import 'package:bucklog/core/data/settings_repository.dart';
import 'package:bucklog/features/lock/app_lock.dart';
import 'package:bucklog/services/security/device_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

class _FakeAuth extends DeviceAuth {
  _FakeAuth(this.outcomes);

  /// One per prompt, in order.
  final List<AuthOutcome> outcomes;
  int prompts = 0;

  @override
  Future<AuthOutcome> authenticate(String reason) async => outcomes[prompts++];
}

const _lockText = 'Bucklog is locked';

void main() {
  var now = DateTime(2026, 1, 1, 12);

  Future<void> launch(WidgetTester tester, _FakeAuth auth, {bool appLock = true}) async {
    now = DateTime(2026, 1, 1, 12);
    final router = GoRouter(
      routes: [GoRoute(path: '/', builder: (_, _) => const Text('home'))],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWith((ref) => Stream.value(AppSettings(appLock: appLock))),
          deviceAuthProvider.overrideWithValue(auth),
          clockProvider.overrideWithValue(() => now),
        ],
        child: BucklogApp(router: router, askAboutEarlierPayments: false, showOnboarding: false),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('opens after the launch prompt succeeds', (tester) async {
    final auth = _FakeAuth([AuthOutcome.ok]);
    await launch(tester, auth);
    expect(auth.prompts, 1);
    expect(find.text(_lockText), findsNothing);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('stays locked when cancelled, then opens from the Unlock button', (tester) async {
    final auth = _FakeAuth([AuthOutcome.cancelled, AuthOutcome.ok]);
    await launch(tester, auth);
    expect(auth.prompts, 1);
    expect(find.text(_lockText), findsOneWidget);
    expect(find.text('home'), findsNothing);

    await tester.tap(find.text('Unlock'));
    await tester.pumpAndSettle();
    expect(find.text(_lockText), findsNothing);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('locks again after five minutes away and opens again', (tester) async {
    final auth = _FakeAuth([AuthOutcome.ok, AuthOutcome.cancelled, AuthOutcome.ok]);
    await launch(tester, auth);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    now = now.add(lockAfter);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text(_lockText), findsOneWidget);

    await tester.tap(find.text('Unlock'));
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('never prompts when the lock is off', (tester) async {
    final auth = _FakeAuth([]);
    await launch(tester, auth, appLock: false);
    expect(auth.prompts, 0);
    expect(find.text('home'), findsOneWidget);
  });
}
