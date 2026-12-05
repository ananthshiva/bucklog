import 'dart:async';

import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../features/lock/app_lock.dart';
import '../features/pay/pay_flow.dart';
import 'providers.dart';
import 'router.dart';
import 'routes.dart';

class BucklogApp extends ConsumerStatefulWidget {
  const BucklogApp({super.key, this.router, this.askAboutEarlierPayments = true, this.showOnboarding = true});

  /// Injected in tests; built on first use otherwise.
  final GoRouter? router;

  /// Off in tests and the screenshot harness.
  final bool showOnboarding;
  final bool askAboutEarlierPayments;

  @override
  ConsumerState<BucklogApp> createState() => _BucklogAppState();
}

class _BucklogAppState extends ConsumerState<BucklogApp> {
  late final GoRouter _router = widget.router ?? buildRouter();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _onLaunch());
  }

  Future<void> _onLaunch() async {
    final settings = await ref.read(settingsProvider.future);
    if (!mounted) return;
    if (widget.showOnboarding && !settings.onboarded) {
      // Someone who restored a backup or already has payments has seen it.
      if (await ref.read(paymentsRepoProvider).confirmedCount() > 0) {
        await ref.read(settingsRepoProvider).setOnboarded();
      } else {
        _router.go(Routes.welcome);
        return;
      }
    }
    if (widget.askAboutEarlierPayments) await _askAboutEarlierPayment();
  }

  /// "On every app start, show any payment still pending from an earlier
  /// session" (Architecture Plan, handoff step 6). Asks about the newest one;
  /// the rest wait in Pending on Home.
  Future<void> _askAboutEarlierPayment() async {
    await ref.read(settingsProvider.future);
    await _untilUnlocked();
    final unconfirmed = await ref.read(paymentsRepoProvider).unconfirmed();
    final context = rootNavigatorKey.currentContext;
    if (unconfirmed.isEmpty || context == null || !context.mounted) return;
    await resolveUnconfirmed(context, ref, unconfirmed.first, fromEarlier: true);
  }

  Future<void> _untilUnlocked() async {
    // Let the gate apply the launch lock first.
    await WidgetsBinding.instance.endOfFrame;
    if (!ref.read(appLockProvider)) return;
    final done = Completer<void>();
    final sub = ref.listenManual(appLockProvider, (_, locked) {
      if (!locked && !done.isCompleted) done.complete();
    });
    await done.future;
    sub.close();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(settingsProvider.select((s) => s.value?.themeMode)) ?? ThemeMode.system;
    return MaterialApp.router(
      title: 'Bucklog',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      routerConfig: _router,
      builder: (context, child) => AppLockGate(child: child ?? const SizedBox.shrink()),
      locale: const Locale('en', 'IN'),
      supportedLocales: const [Locale('en', 'IN'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
    );
  }
}
