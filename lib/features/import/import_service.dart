import 'dart:typed_data';

import '../../core/data/payments_repository.dart';
import '../../core/domain/models.dart';
import 'domain/import_plan.dart';
import 'domain/statement.dart';
import 'domain/statement_reader.dart';

/// Reads a statement, matches it against Bucklog, and applies what the
/// person chose on the review screen.
class ImportService {
  ImportService(this._payments, {required PdfTextReader pdfText}) : _pdfText = pdfText; // ignore: prefer_initializing_formals

  final PaymentsRepository _payments;
  final PdfTextReader _pdfText;

  Future<ParsedStatement> read(Uint8List bytes, String fileName, {String? password}) =>
      readStatement(bytes, fileName, pdfText: _pdfText, password: password);

  Future<ImportPlan> plan(ParsedStatement statement) async {
    final expenses = statement.entries.where((e) => e.direction == EntryDirection.debit).toList();
    var existing = const <Payment>[];
    if (expenses.isNotEmpty) {
      final times = expenses.map((e) => e.at).toList()..sort();
      existing = await _payments.importCandidates(
        times.first.subtract(const Duration(days: 1)),
        times.last.add(const Duration(days: 2)),
      );
    }
    final keys = statement.entries.map((e) => e.importKey).toList();
    final known = await _payments.knownImportRefs(keys);
    final imported = await _payments.importedByRef(keys);
    return planImport(statement, existing: existing, knownRefs: known, imported: imported);
  }

  /// Returns how many expenses were added, payments confirmed and dates
  /// corrected.
  Future<({int added, int confirmed, int redated})> apply(
    ImportPlan plan,
    StatementSource source, {
    required bool askForDetails,
  }) async {
    final create = <PaymentDraft>[];
    final confirm = <({int id, String ref})>[];
    final mark = <({int id, String ref})>[];
    final redate = <({int id, DateTime paidAt})>[];
    for (final item in plan.items) {
      final e = item.entry;
      if (item.kind == ImportKind.redate) {
        if (item.selected) redate.add((id: item.matchId!, paidAt: e.at));
        continue;
      }
      if (item.kind == ImportKind.confirm) {
        if (item.selected) confirm.add((id: item.match!.id, ref: e.importKey));
        continue;
      }
      if (!item.selected) {
        // The person agrees it's a payment already in Bucklog: remember the
        // line so the next import of an overlapping statement skips it.
        if (item.match != null) mark.add((id: item.match!.id, ref: e.importKey));
        continue;
      }
      final known = await _payments.knownPayee(vpa: e.payeeVpa, name: e.payeeName);
      create.add(
        PaymentDraft(
          payeeName: known.name ?? e.payeeName,
          payeeVpa: e.payeeVpa,
          amountPaise: e.amountPaise,
          method: PaymentMethod.upi,
          status: PaymentStatus.confirmed,
          paidAt: e.at,
          tagIds: [?known.tagId],
          note: e.note,
          upiApp: source.package,
          handoffMethod: 'import',
          importRef: e.importKey,
          detailsDismissed: !askForDetails,
        ),
      );
    }
    await _payments.applyImport(create: create, confirm: confirm, mark: mark, redate: redate);
    return (added: create.length, confirmed: confirm.length, redated: redate.length);
  }
}
