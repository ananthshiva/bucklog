// Renders the main screens with demo data to PNGs, for design review.
//   flutter test tool/screenshots --update-goldens
// Output: tool/screenshots/out/*.png
import 'dart:io';

import 'package:bucklog/app/app.dart';
import 'package:bucklog/app/providers.dart';
import 'package:bucklog/app/router.dart';
import 'package:bucklog/core/db/database.dart';
import 'package:bucklog/features/import/domain/statement.dart';
import 'package:bucklog/features/import/import_screen.dart';
import 'package:bucklog/features/pay/confirm_sheet.dart';
import 'package:bucklog/features/pay/domain/upi_qr.dart';
import 'package:bucklog/features/pay/payment_screen.dart';
import 'package:bucklog/services/camera/camera_session.dart';
import 'package:bucklog/services/storage/photo_store.dart';
import 'package:bucklog/services/upi/upi_apps.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'demo_data.dart';

class FakeCamera implements CameraSession {
  @override
  double get aspectRatio => 3 / 4;
  @override
  Widget buildPreview() => const DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF6E5B4A), Color(0xFF2C2420), Color(0xFF4F3D31)],
      ),
    ),
  );
  @override
  Future<void> dispose() async {}
  @override
  Future<void> start() async {}
  @override
  Future<String> takePicture() async => throw UnimplementedError();
}

Future<void> loadFonts() async {
  final manrope = FontLoader('Manrope');
  for (final w in [400, 500, 600, 700, 800]) {
    manrope.addFont(rootBundle.load('assets/fonts/Manrope-$w.ttf'));
  }
  await manrope.load();
  final flutterRoot = Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter';
  final icons = FontLoader('MaterialIcons')
    ..addFont(
      Future.value(
        ByteData.sublistView(
          File('$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf').readAsBytesSync(),
        ),
      ),
    );
  await icons.load();
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(loadFonts);

  Future<void> shoot(
    WidgetTester tester,
    String name, {
    required String location,
    bool dark = false,
    Future<void> Function(WidgetTester tester)? then,
  }) async {
    void log(String m) => File('/tmp/shot.log').writeAsStringSync('$name $m\n', mode: FileMode.append);
    log('start');
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final db = AppDatabase.memory();
    final photos = Directory.systemTemp.createTempSync('bucklog_shots');
    await tester.runAsync(() async {
      await seedDemo(db, photos);
      if (dark) {
        await db.into(db.settings).insertOnConflictUpdate(
          SettingsCompanion.insert(key: 'theme_mode', value: 'dark'),
        );
      }
    });

    log('seeded');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          photoStoreProvider.overrideWithValue(PhotoStore(photos)),
          clockProvider.overrideWithValue(() => demoNow),
          cameraSessionFactoryProvider.overrideWithValue(FakeCamera.new),
          installedUpiAppsProvider.overrideWith(
            (ref) async => const [
              UpiApp(package: 'com.google.android.apps.nbu.paisa.user', label: 'Google Pay'),
              UpiApp(package: 'com.phonepe.app', label: 'PhonePe'),
              UpiApp(package: 'net.one97.paytm', label: 'Paytm'),
            ],
          ),
        ],
        child: BucklogApp(
          router: buildRouter(initialLocation: location),
          askAboutEarlierPayments: false,
          showOnboarding: false,
        ),
      ),
    );
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    // Let Image.file decode.
    await tester.runAsync(() async {
      for (final e in find.byType(Image).evaluate()) {
        final img = e.widget as Image;
        await precacheImage(img.image, e);
      }
    });
    await tester.pump(const Duration(milliseconds: 300));
    log('pumped');
    if (then != null) await then(tester);
    await tester.pump(const Duration(seconds: 1));
    await expectLater(find.byType(BucklogApp), matchesGoldenFile('out/$name.png'));
    log('golden');
    await tester.pumpWidget(const SizedBox());
    log('unmounted');
    await tester.pump(const Duration(seconds: 5));
    // The in-memory database is dropped with the test isolate.
    log('closed');
  }

  testWidgets('home', (t) => shoot(t, '01-home', location: '/home'));
  testWidgets('home dark', (t) => shoot(t, '02-home-dark', location: '/home', dark: true));

  final qr = UpiQr.parse('upi://pay?pa=udupi.grand@hdfcbank&pn=Udupi%20Grand&mc=5812&cu=INR');
  testWidgets('pay', (t) => shoot(t, '03-pay', location: '/home', then: (t) async {
    rootNavigatorKey.currentContext!.push('/pay', extra: PaymentScreenArgs.pay(qr: qr, location: Future.value(null)));
    for (var i = 0; i < 5; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
      await t.pump(const Duration(milliseconds: 200));
    }
    await t.enterText(find.byType(TextField).first, '560');
    await t.pump();
    FocusManager.instance.primaryFocus?.unfocus();
    for (var i = 0; i < 3; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
      await t.pump(const Duration(milliseconds: 200));
    }
  }));

  testWidgets('confirm sheet', (t) => shoot(t, '04-did-it-go-through', location: '/home', then: (t) async {
    final ctx = rootNavigatorKey.currentContext!;
    final c = ProviderScope.containerOf(ctx);
    final p = await t.runAsync(() => c.read(paymentsRepoProvider).unconfirmed());
    // ignore: use_build_context_synchronously
    askDidItGoThrough(ctx, payment: p!.first, appName: 'GPay');
    await t.pump(const Duration(milliseconds: 600));
  }));

  testWidgets('history', (t) => shoot(t, '05-history', location: '/history'));
  testWidgets('detail', (t) => shoot(t, '06-payment-detail', location: '/payment/15'));
  testWidgets('budgets', (t) => shoot(t, '07-budgets', location: '/budgets'));
  testWidgets('pending', (t) => shoot(t, '08-pending', location: '/pending'));
  testWidgets('record', (t) => shoot(t, '09-add-payment', location: '/record'));
  testWidgets('settings', (t) => shoot(t, '10-settings', location: '/settings'));
  testWidgets('insights', (t) => shoot(t, '11-insights', location: '/insights'));
  testWidgets('insights merchants', (t) => shoot(t, '12-insights-merchants', location: '/insights', then: (t) async {
    await t.tap(find.text('Merchants'));
    await t.pump(const Duration(seconds: 1));
  }));
  testWidgets('insights over time', (t) => shoot(t, '13-insights-time', location: '/insights', then: (t) async {
    await t.tap(find.text('Over time'));
    await t.pump(const Duration(seconds: 1));
  }));
  testWidgets('backup', (t) => shoot(t, '14-backup', location: '/backup'));
  testWidgets('welcome', (t) => shoot(t, '15-welcome', location: '/welcome'));
  testWidgets('welcome how', (t) => shoot(t, '16-welcome-how', location: '/welcome', then: (t) async {
    await t.tap(find.text('Next'));
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
  }));
  testWidgets('welcome choices', (t) => shoot(t, '17-welcome-choices', location: '/welcome', then: (t) async {
    await t.tap(find.text('Next'));
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
    await t.tap(find.text('Next'));
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
  }));
  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
  }

  testWidgets('import review', (t) => shoot(t, '24-import-review', location: '/settings', then: (t) async {
    DateTime at(int d, int h, int m) => DateTime(2026, 12, d, h, m);
    StatementEntry paid(String name, int rupees, DateTime when, String ref, {String? vpa}) => StatementEntry(
      payeeName: name, payeeVpa: vpa, amountPaise: rupees * 100, at: when,
      direction: EntryDirection.debit, ref: ref,
    );
    final statement = ParsedStatement(
      source: StatementSource.paytm,
      format: 'PDF',
      unreadable: 2,
      entries: [
        paid('SRI LAKSHMI TIFFINS', 340, at(18, 19, 38), '634812000001', vpa: 'lakshmitiffins@okaxis'),
        paid('Chai Point', 120, at(18, 16, 7), '634812000002', vpa: 'chaipoint@icici'),
        paid('Zepto', 412, at(18, 11, 2), '634812000003', vpa: 'zepto@ybl'),
        paid('Ramesh Kumar', 1500, at(17, 21, 40), '634812000004', vpa: 'ramesh.k@okhdfcbank'),
        paid('BESCOM', 1284, at(17, 9, 15), '634812000005', vpa: 'bescom@billdesk'),
        paid('Swiggy', 486, at(15, 21, 33), '634812000006', vpa: 'swiggy@icici'),
        paid('Swiggy', 329, at(14, 13, 5), '634812000007', vpa: 'swiggy@icici'),
        StatementEntry(payeeName: 'Asha', amountPaise: 50000, at: at(16, 9, 0), direction: EntryDirection.credit),
      ],
    );
    rootNavigatorKey.currentState!.push(MaterialPageRoute<void>(builder: (_) => ImportScreen(statement: statement)));
    for (var i = 0; i < 6; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
      await t.pump(const Duration(milliseconds: 200));
    }
  }));
  testWidgets('import intro', (t) => shoot(t, '25-import', location: '/import'));

  testWidgets('split start', (t) => shoot(t, '18-split-start', location: '/split?payment=17'));
  testWidgets('split items', (t) => shoot(t, '19-split-items', location: '/split?payment=17', then: (t) async {
    await t.tap(find.text('No bill? Split the amount'));
    await settle(t);
  }));
  testWidgets('split instruction', (t) => shoot(t, '20-split-instruction', location: '/split?payment=17', then: (t) async {
    await t.tap(find.text('No bill? Split the amount'));
    await settle(t);
    await t.tap(find.text('Next: who had what'));
    await settle(t);
  }));
  testWidgets('split review', (t) => shoot(t, '21-split-review', location: '/split?payment=17', then: (t) async {
    await t.tap(find.text('No bill? Split the amount'));
    await settle(t);
    await t.tap(find.text('Next: who had what'));
    await settle(t);
    await t.tap(find.text('Split it myself'));
    await settle(t);
  }));
  testWidgets('split saved', (t) => shoot(t, '22-split-bill', location: '/splits/1'));
  testWidgets('split to pay', (t) => shoot(t, '23-split-to-pay', location: '/splits/2'));
}
