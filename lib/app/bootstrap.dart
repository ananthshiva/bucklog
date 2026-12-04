import 'dart:io';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../core/data/payments_repository.dart';
import '../core/db/database.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/tokens.dart';
import '../services/storage/database_key.dart';
import '../services/storage/photo_store.dart';
import 'providers.dart';

sealed class BootResult {
  const BootResult();
}

class BootReady extends BootResult {
  const BootReady(this.overrides);
  final List<Override> overrides;
}

class BootFailed extends BootResult {
  const BootFailed(this.error);
  final Object error;
}

/// Opens the encrypted database and the photo store, and tidies up
/// payments deleted in an earlier session (past their undo window).
Future<BootResult> bootstrap() async {
  try {
    final support = await getApplicationSupportDirectory();
    final dbFile = File(p.join(support.path, 'bucklog.db'));
    final key = await const DatabaseKeyStore().loadOrCreate(
      hasDatabase: await dbFile.exists(),
    );
    final db = AppDatabase.encrypted(dbFile, key);
    final photos = PhotoStore(Directory(p.join(support.path, 'photos')));

    final orphans = await PaymentsRepository(db).purgeDeleted(
      before: DateTime.now().subtract(const Duration(minutes: 1)),
    );
    await photos.deleteAll(orphans);

    return BootReady([
      databaseProvider.overrideWithValue(db),
      photoStoreProvider.overrideWithValue(photos),
    ]);
  } catch (e) {
    return BootFailed(e);
  }
}

/// Shown when the database can't be opened (for example, its key is gone
/// after a phone restore). Nothing is deleted automatically.
class BootErrorApp extends StatelessWidget {
  const BootErrorApp({super.key, required this.error});
  final Object error;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: Builder(
        builder: (context) => Scaffold(
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(Space.xxl),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.lock_outline_rounded, size: 48, color: context.colors.warning),
                  const SizedBox(height: Space.lg),
                  Text('Bucklog can\'t open your data', style: context.text.headlineMedium),
                  const SizedBox(height: Space.sm),
                  Text(
                    error is DatabaseKeyMissing
                        ? 'The key that unlocks your payments on this phone is missing. '
                              'This can happen after restoring the phone from a backup. '
                              'Your data has not been deleted. If you have a Bucklog backup file, '
                              'you can restore it after reinstalling.'
                        : 'Something went wrong while opening your payments. '
                              'Your data has not been deleted. Close Bucklog and try again.',
                    style: context.text.bodyLarge?.copyWith(color: context.colors.inkMuted),
                  ),
                  const SizedBox(height: Space.lg),
                  SelectableText(
                    '$error',
                    style: context.text.bodySmall?.copyWith(color: context.colors.inkFaint),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
