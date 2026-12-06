import 'package:drift/drift.dart';

/// Schema from the Architecture Plan's data model. Money is whole paise.
/// Enums are stored as their names so new values never need a migration.

@DataClassName('PayeeRow')
class Payees extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// UPI ID, lower-cased. Null for cash payees typed by hand.
  TextColumn get vpa => text().nullable().unique()();
  TextColumn get displayName => text()();
  TextColumn get merchantCode => text().nullable()();
  IntColumn get lastTagId =>
      integer().nullable().references(Tags, #id, onDelete: KeyAction.setNull)();
  DateTimeColumn get createdAt => dateTime()();
}

@DataClassName('TagRow')
class Tags extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 40)();
  IntColumn get colour => integer()();
  TextColumn get icon => text()();
  IntColumn get monthlyLimitPaise => integer().nullable()();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

@DataClassName('PaymentRow')
@TableIndex(name: 'payments_paid_at', columns: {#paidAt})
@TableIndex(name: 'payments_status', columns: {#status})
@TableIndex(name: 'payments_refund_of', columns: {#refundOfId})
@TableIndex(name: 'payments_import_ref', columns: {#importRef})
class Payments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get payeeId =>
      integer().nullable().references(Payees, #id, onDelete: KeyAction.setNull)();

  /// The payee's name when the payment was made, so history never changes
  /// if the payee is renamed.
  TextColumn get payeeName => text()();
  IntColumn get amountPaise => integer()();
  IntColumn get mySharePaise => integer()();
  TextColumn get method => text()();
  TextColumn get status => text()();
  DateTimeColumn get paidAt => dateTime()();
  TextColumn get note => text().nullable()();
  RealColumn get lat => real().nullable()();
  RealColumn get lng => real().nullable()();
  TextColumn get placeLabel => text().nullable()();
  TextColumn get photoPath => text().nullable()();
  TextColumn get rawQr => text().nullable()();
  TextColumn get upiApp => text().nullable()();

  /// How the UPI app was opened (link, open_app, …), for later analysis of
  /// which handoff works.
  TextColumn get handoffMethod => text().nullable()();
  IntColumn get refundOfId => integer().nullable().references(
    Payments,
    #id,
    onDelete: KeyAction.cascade,
  )();
  IntColumn get settlesShareId => integer().nullable().references(
    SplitShares,
    #id,
    onDelete: KeyAction.setNull,
  )();
  /// Set on a payment that came from, or was matched to, a line of an
  /// imported statement: the line's UPI reference ("upi:…") or another key.
  /// A line whose key is already here is not imported again.
  TextColumn get importRef => text().nullable()();
  BoolColumn get detailsDismissed =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  /// Set when deleted; the row is purged after the undo window.
  DateTimeColumn get deletedAt => dateTime().nullable()();
}

@DataClassName('PaymentTagRow')
class PaymentTags extends Table {
  IntColumn get paymentId =>
      integer().references(Payments, #id, onDelete: KeyAction.cascade)();
  IntColumn get tagId =>
      integer().references(Tags, #id, onDelete: KeyAction.cascade)();

  /// 0 is the primary tag, used for budgets.
  IntColumn get position => integer()();

  @override
  Set<Column> get primaryKey => {paymentId, tagId};
}

@DataClassName('BillRow')
class Bills extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Null when someone else paid the bill.
  IntColumn get paymentId =>
      integer().nullable().references(Payments, #id, onDelete: KeyAction.setNull)();
  TextColumn get payer => text().withDefault(const Constant('me'))();
  TextColumn get payerName => text().nullable()();
  TextColumn get title => text().nullable()();
  TextColumn get photoPath => text().nullable()();
  TextColumn get ocrText => text().nullable()();
  IntColumn get subtotalPaise => integer().withDefault(const Constant(0))();
  IntColumn get taxPaise => integer().withDefault(const Constant(0))();
  IntColumn get servicePaise => integer().withDefault(const Constant(0))();
  IntColumn get totalPaise => integer()();
  TextColumn get instruction => text().nullable()();
  IntColumn get headcount => integer().withDefault(const Constant(1))();

  /// Items + charges didn't match the total and the person hasn't fixed or
  /// accepted it yet.
  BoolColumn get mismatchOpen => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
}

@DataClassName('BillItemRow')
class BillItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get billId =>
      integer().references(Bills, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();
  IntColumn get qty => integer().withDefault(const Constant(1))();
  IntColumn get pricePaise => integer()();
}

@DataClassName('SplitShareRow')
class SplitShares extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get billId =>
      integer().references(Bills, #id, onDelete: KeyAction.cascade)();

  /// "Rahul", or "Everyone else".
  TextColumn get label => text()();
  IntColumn get count => integer().withDefault(const Constant(1))();
  IntColumn get amountEachPaise => integer()();
  BoolColumn get isMe => boolean().withDefault(const Constant(false))();
  IntColumn get paidCount => integer().withDefault(const Constant(0))();

  /// The items behind this share, for the share text.
  TextColumn get basis => text().nullable()();
}

@DataClassName('SettingRow')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}
