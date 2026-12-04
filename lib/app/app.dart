import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../features/pay/pay_flow.dart';
import 'providers.dart';
import 'router.dart';

class BucklogApp extends ConsumerStatefulWidget {
  const BucklogApp({super.key, this.router, this.askAboutEarlierPayments = true});

  /// Injected in tests; built on first use otherwise.
  final GoRouter? router;
  final bool askAboutEarlierPayments;

  @override
  ConsumerState<BucklogApp> createState() => _BucklogAppState();
}

class _BucklogAppState extends ConsumerState<BucklogApp> {
  late final GoRouter _router = widget.router ?? buildRouter();

  @override
  void initState() {
    super.initState();
    if (widget.askAboutEarlierPayments) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _askAboutEarlierPayment());
    }
  }

  /// "On every app start, show any payment still pending from an earlier
  /// session" (Architecture Plan, handoff step 6). Asks about the newest one;
  /// the rest wait in Pending on Home.
  Future<void> _askAboutEarlierPayment() async {
    final unconfirmed = await ref.read(paymentsRepoProvider).unconfirmed();
    final context = rootNavigatorKey.currentContext;
    if (unconfirmed.isEmpty || context == null || !context.mounted) return;
    await resolveUnconfirmed(context, ref, unconfirmed.first, fromEarlier: true);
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
      locale: const Locale('en', 'IN'),
      supportedLocales: const [Locale('en', 'IN'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
    );
  }
}
