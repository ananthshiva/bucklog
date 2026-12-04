import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/data/payments_repository.dart';
import '../core/data/settings_repository.dart';
import '../core/data/split_repository.dart';
import '../core/data/tags_repository.dart';
import '../core/db/database.dart';
import '../core/domain/budget.dart';
import '../core/domain/models.dart';
import '../services/ai/ai_split_service.dart';
import '../services/ai/firebase_ai_split_service.dart';
import '../services/camera/camera_session.dart';
import '../services/location/location_service.dart';
import '../services/ocr/bill_reader.dart';
import '../services/storage/photo_store.dart';
import '../services/upi/payment_handoff.dart';
import '../services/upi/upi_apps.dart';

// ------------------------------------------------------------ infrastructure
// Overridden in main() once the encrypted database is open, and in tests.

final databaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('databaseProvider must be overridden'),
);

final photoStoreProvider = Provider<PhotoStore>(
  (ref) => throw UnimplementedError('photoStoreProvider must be overridden'),
);

/// The clock, so tests and previews can fix "now".
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Makes the live camera for the photo panel.
final cameraSessionFactoryProvider = Provider<CameraSession Function()>(
  (ref) => DeviceCameraSession.new,
);

final locationServiceProvider = Provider((ref) => const LocationService());
final upiPlatformProvider = Provider((ref) => const UpiPlatform());
final billReaderProvider = Provider<BillReader>((ref) => const MlKitBillReader());

/// Set up on first use, so Firebase costs nothing until someone splits.
final aiSplitServiceProvider = FutureProvider<AiSplitService>((ref) => createAiSplitService());

final handoffPolicyProvider = Provider(
  (ref) => HandoffPolicy(ref.watch(upiPlatformProvider)),
);

// --------------------------------------------------------------- repositories

final paymentsRepoProvider = Provider(
  (ref) => PaymentsRepository(
    ref.watch(databaseProvider),
    clock: ref.watch(clockProvider),
  ),
);
final tagsRepoProvider = Provider(
  (ref) => TagsRepository(ref.watch(databaseProvider)),
);
final splitRepoProvider = Provider(
  (ref) => SplitRepository(
    ref.watch(databaseProvider),
    ref.watch(paymentsRepoProvider),
    clock: ref.watch(clockProvider),
  ),
);
final settingsRepoProvider = Provider(
  (ref) => SettingsRepository(ref.watch(databaseProvider)),
);

// ---------------------------------------------------------------------- state

final settingsProvider = StreamProvider<AppSettings>(
  (ref) => ref.watch(settingsRepoProvider).watch(),
);

final activeTagsProvider = StreamProvider<List<Tag>>(
  (ref) => ref.watch(tagsRepoProvider).watchActive(),
);

final allTagsProvider = StreamProvider<List<Tag>>(
  (ref) => ref.watch(tagsRepoProvider).watchAll(),
);

final installedUpiAppsProvider = FutureProvider<List<UpiApp>>(
  (ref) => ref.watch(upiPlatformProvider).installedApps(),
);

/// The budget period containing today.
final currentPeriodProvider = Provider<BudgetPeriod>((ref) {
  final startDay = ref.watch(
    settingsProvider.select((s) => s.value?.budgetStartDay ?? 1),
  );
  return BudgetPeriod.containing(ref.watch(clockProvider)(), startDay: startDay);
});

final ledgerProvider = StreamProvider.family<SpendLedger, BudgetPeriod>(
  (ref, period) => ref.watch(paymentsRepoProvider).watchLedger(period),
);

final pendingProvider = StreamProvider<List<PendingItem>>(
  (ref) => ref.watch(paymentsRepoProvider).watchPending(),
);

final recentPaymentsProvider = StreamProvider<List<Payment>>(
  (ref) => ref.watch(paymentsRepoProvider).watchRecent(limit: 6),
);

final paymentProvider = StreamProvider.family<Payment?, int>(
  (ref, id) => ref.watch(paymentsRepoProvider).watchPayment(id),
);

final refundsProvider = StreamProvider.family<List<Payment>, int>(
  (ref, id) => ref.watch(paymentsRepoProvider).watchRefundsOf(id),
);

final confirmedCountProvider = StreamProvider<int>(
  (ref) => ref.watch(paymentsRepoProvider).watchConfirmedCount(),
);

/// Spend and limit per budgeted tag for the current period.
class TagBudget {
  const TagBudget(this.tag, this.spentPaise);
  final Tag tag;
  final int spentPaise;

  int get limitPaise => tag.monthlyLimitPaise ?? 0;
  BudgetLevel get level =>
      budgetLevel(spentPaise: spentPaise, limitPaise: tag.monthlyLimitPaise);
}

final currentBudgetsProvider = Provider<AsyncValue<List<TagBudget>>>((ref) {
  final period = ref.watch(currentPeriodProvider);
  final ledger = ref.watch(ledgerProvider(period));
  final tags = ref.watch(activeTagsProvider);
  if (ledger.hasError) return AsyncError(ledger.error!, ledger.stackTrace!);
  if (tags.hasError) return AsyncError(tags.error!, tags.stackTrace!);
  if (!ledger.hasValue || !tags.hasValue) return const AsyncLoading();
  final byTag = ledger.requireValue.byTag();
  return AsyncData([
    for (final t in tags.requireValue)
      if (t.hasBudget) TagBudget(t, byTag[t.id] ?? 0),
  ]);
});

/// Splits with money to collect or to pay, newest first.
final openSplitsProvider = StreamProvider<List<OpenSplit>>(
  (ref) => ref.watch(splitRepoProvider).watchOpen(),
);

final splitBillProvider = StreamProvider.family<SavedSplit?, int>(
  (ref, billId) => ref.watch(splitRepoProvider).watchBill(billId),
);

final billIdForPaymentProvider = StreamProvider.family<int?, int>(
  (ref, paymentId) => ref.watch(splitRepoProvider).watchBillIdForPayment(paymentId),
);
