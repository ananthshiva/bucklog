import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/bootstrap.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final boot = await bootstrap();
  runApp(
    switch (boot) {
      BootReady(:final overrides) => ProviderScope(
        overrides: overrides,
        child: const BucklogApp(),
      ),
      BootFailed(:final error) => BootErrorApp(error: error),
    },
  );
}
