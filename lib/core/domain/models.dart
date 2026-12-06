/// Plain Dart entities shared across features. No Flutter, no database types:
/// repositories map database rows to these, and screens only see these.
library;

import 'package:collection/collection.dart';

enum PaymentMethod {
  upi,
  cash,

  /// Someone else paid a bill the person shared in; only their share counts.
  otherPaid;

  static PaymentMethod parse(String s) =>
      PaymentMethod.values.firstWhere((m) => m.name == s, orElse: () => upi);

  String get label => switch (this) {
    PaymentMethod.upi => 'UPI',
    PaymentMethod.cash => 'Cash',
    PaymentMethod.otherPaid => 'Paid by someone else',
  };
}

/// A payment's lifecycle. A Pay with UPI payment is saved as [pending]
/// *before* the UPI app opens, so it survives the app being killed; it becomes
/// [confirmed] only when the person says it went through.
enum PaymentStatus {
  pending,
  confirmed,
  failed;

  static PaymentStatus parse(String s) => PaymentStatus.values.firstWhere(
    (m) => m.name == s,
    orElse: () => pending,
  );
}

class Tag {
  const Tag({
    required this.id,
    required this.name,
    required this.color,
    required this.icon,
    this.monthlyLimitPaise,
    this.archived = false,
    this.sortOrder = 0,
  });

  final int id;
  final String name;

  /// ARGB colour value.
  final int color;

  /// Key into the tag icon set (see `tagIcon` in the UI layer).
  final String icon;
  final int? monthlyLimitPaise;
  final bool archived;
  final int sortOrder;

  bool get hasBudget => (monthlyLimitPaise ?? 0) > 0;

  Tag copyWith({
    String? name,
    int? color,
    String? icon,
    int? Function()? monthlyLimitPaise,
    bool? archived,
    int? sortOrder,
  }) => Tag(
    id: id,
    name: name ?? this.name,
    color: color ?? this.color,
    icon: icon ?? this.icon,
    monthlyLimitPaise: monthlyLimitPaise != null
        ? monthlyLimitPaise()
        : this.monthlyLimitPaise,
    archived: archived ?? this.archived,
    sortOrder: sortOrder ?? this.sortOrder,
  );

  @override
  bool operator ==(Object other) =>
      other is Tag &&
      other.id == id &&
      other.name == name &&
      other.color == color &&
      other.icon == icon &&
      other.monthlyLimitPaise == monthlyLimitPaise &&
      other.archived == archived &&
      other.sortOrder == sortOrder;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    color,
    icon,
    monthlyLimitPaise,
    archived,
    sortOrder,
  );
}

class Payee {
  const Payee({
    required this.id,
    required this.displayName,
    this.vpa,
    this.merchantCode,
    this.lastTagId,
  });

  final int id;

  /// UPI ID. Null for cash payees typed by hand.
  final String? vpa;
  final String displayName;
  final String? merchantCode;
  final int? lastTagId;

  bool get isMerchant => merchantCode != null && merchantCode != '0000';
}

class GeoPoint {
  const GeoPoint(this.lat, this.lng);
  final double lat, lng;

  @override
  bool operator ==(Object other) =>
      other is GeoPoint && other.lat == lat && other.lng == lng;

  @override
  int get hashCode => Object.hash(lat, lng);
}

class Payment {
  const Payment({
    required this.id,
    required this.payeeName,
    required this.amountPaise,
    required this.mySharePaise,
    required this.method,
    required this.status,
    required this.paidAt,
    required this.createdAt,
    required this.updatedAt,
    this.payeeId,
    this.payeeVpa,
    this.tags = const [],
    this.note,
    this.location,
    this.placeLabel,
    this.photoPath,
    this.rawQr,
    this.upiApp,
    this.refundOfId,
    this.settlesShareId,
    this.detailsDismissed = false,
    this.refundedPaise = 0,
    this.importRef,
  });

  final int id;
  final int? payeeId;
  final String payeeName;
  final String? payeeVpa;
  final int amountPaise;

  /// The person's own share. Equals [amountPaise] unless the bill was split.
  final int mySharePaise;
  final PaymentMethod method;
  final PaymentStatus status;
  final DateTime paidAt;

  /// Tags in order; the first is primary and is the one budgets use.
  final List<Tag> tags;
  final String? note;
  final GeoPoint? location;
  final String? placeLabel;

  /// Path of the photo in the app's private photo folder.
  final String? photoPath;
  final String? rawQr;

  /// Package name of the UPI app the payment was handed to.
  final String? upiApp;

  /// Set on a refund: the payment it refunds.
  final int? refundOfId;

  /// Set on a pay-back: the split share it settles.
  final int? settlesShareId;

  /// Key of the statement line this payment came from or was matched to.
  final String? importRef;

  /// The person chose "no details" for this payment in Pending.
  final bool detailsDismissed;

  /// Sum of refunds recorded against this payment (filled in by repositories
  /// that load it; zero otherwise).
  final int refundedPaise;
  final DateTime createdAt;
  final DateTime updatedAt;

  Tag? get primaryTag => tags.firstOrNull;
  bool get isRefund => refundOfId != null;
  bool get isPending => status == PaymentStatus.pending;
  bool get isConfirmed => status == PaymentStatus.confirmed;
  bool get isSplit => mySharePaise != amountPaise;
  bool get needsDetails =>
      isConfirmed && !isRefund && tags.isEmpty && !detailsDismissed;
}

/// A payment that still needs the person, shown in Pending.
sealed class PendingItem {
  const PendingItem(this.payment);
  final Payment payment;
}

/// "Did ₹340 to Sharma Store go through?"
class UnconfirmedPayment extends PendingItem {
  const UnconfirmedPayment(super.payment);
}

/// "Add details to ₹120 at chai stall"
class PaymentWithoutTag extends PendingItem {
  const PaymentWithoutTag(super.payment);
}

/// "Check the bill for ₹1,200 at Toit": a split bill whose items didn't add
/// up to its total, until the person fixes or accepts it.
class BillMismatch extends PendingItem {
  const BillMismatch(super.payment, this.billId);
  final int billId;
}
