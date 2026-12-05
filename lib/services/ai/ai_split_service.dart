import '../../features/split/domain/ai_contract.dart';
import '../../features/split/domain/split_math.dart';

/// Every AI call in the app goes through this, so the Firebase
/// implementation can be swapped (e.g. for a Cloudflare Worker) without
/// touching the split screens.
abstract interface class AiSplitService {
  /// False when the app was built without AI configuration.
  bool get isConfigured;

  /// Labels bill lines as items, tax, service charge and total.
  Future<BillLines> readBill(List<String> lines);

  /// Works out who had what from [instruction]. [followUp] carries earlier
  /// questions and answers when the model asked for clarification.
  Future<AiSplitAnswer> split({
    required List<BillItem> items,
    required String instruction,
    List<({String question, String answer})> followUp = const [],
  });
}

/// The AI couldn't be used: not configured, offline, timed out or refused.
/// Splitting carries on by hand.
class AiUnavailable implements Exception {
  const AiUnavailable(this.reason);
  final String reason;
  @override
  String toString() => reason;
}

/// Used when the build has no AI configuration.
class NoAiSplitService implements AiSplitService {
  const NoAiSplitService();

  @override
  bool get isConfigured => false;

  @override
  Future<BillLines> readBill(List<String> lines) async =>
      throw const AiUnavailable('AI splitting isn\'t set up in this build.');

  @override
  Future<AiSplitAnswer> split({
    required List<BillItem> items,
    required String instruction,
    List<({String question, String answer})> followUp = const [],
  }) async => throw const AiUnavailable('AI splitting isn\'t set up in this build.');
}
