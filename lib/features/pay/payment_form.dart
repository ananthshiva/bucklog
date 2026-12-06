import 'package:material_ui/material_ui.dart';

import '../../core/data/payments_repository.dart';
import '../../core/domain/models.dart';
import '../../core/money/money.dart';
import 'domain/upi_qr.dart';

/// What the payment screen is doing.
enum PaymentFormMode {
  /// Pay with UPI: record the payment, then open a UPI app to pay in.
  pay,

  /// Record a past or cash payment: saved straight away.
  record,

  /// Edit a saved payment.
  edit,
}

enum LocationStatus { none, capturing, captured, unavailable }

/// The payment screen's state. Plain [ChangeNotifier] so it is easy to test.
class PaymentFormController extends ChangeNotifier {
  PaymentFormController({
    required this.mode,
    required DateTime now,
    UpiQr? qr,
  }) : _paidAt = now {
    if (qr != null) setQr(qr);
  }

  final PaymentFormMode mode;

  UpiQr? _qr;
  String _payeeName = '';
  String? _payeeVpa;
  String? _merchantCode;
  String _amountText = '';
  final List<int> _tagIds = [];
  int? _suggestedTagId;
  String _note = '';
  String? _photoPath;
  GeoPoint? _location;
  LocationStatus _locationStatus = LocationStatus.none;
  String? _placeLabel;
  DateTime _paidAt;
  PaymentMethod _method = PaymentMethod.upi;
  bool _userTouchedTags = false;

  /// The payment being edited.
  Payment? original;

  UpiQr? get qr => _qr;
  String get payeeName => _payeeName;
  String? get payeeVpa => _payeeVpa;
  String? get merchantCode => _merchantCode;
  String get amountText => _amountText;
  List<int> get tagIds => List.unmodifiable(_tagIds);
  int? get suggestedTagId => _suggestedTagId;
  String get note => _note;
  String? get photoPath => _photoPath;
  GeoPoint? get location => _location;
  LocationStatus get locationStatus => _locationStatus;
  String? get placeLabel => _placeLabel;
  DateTime get paidAt => _paidAt;
  PaymentMethod get method => _method;

  /// Amount fixed by the QR (dynamic QRs); the field is read-only then.
  bool get amountLocked => mode == PaymentFormMode.pay && (_qr?.hasAmount ?? false);
  int? get amountPaise => parseRupeesToPaise(_amountText);
  bool get hasValidAmount => (amountPaise ?? 0) > 0;
  bool get hasPayee => _payeeName.trim().isNotEmpty || (_payeeVpa?.isNotEmpty ?? false);
  bool get isMerchant => _qr?.isMerchant ?? (_merchantCode != null && _merchantCode != '0000');

  /// Only the amount is required to pay; the payee is required to record.
  bool get canSubmit =>
      hasValidAmount && (mode == PaymentFormMode.pay || hasPayee);

  /// Saved as the payee when paying without naming one.
  static const unnamedPayee = 'UPI payment';

  String get displayPayeeName {
    final n = _payeeName.trim();
    if (n.isNotEmpty) return n;
    return _payeeVpa ?? '';
  }

  void setQr(UpiQr qr) {
    _qr = qr;
    _payeeVpa = qr.payeeVpa;
    _payeeName = qr.payeeName ?? '';
    _merchantCode = qr.merchantCode;
    if (qr.hasAmount) _amountText = paiseToEditable(qr.amountPaise!);
    notifyListeners();
  }

  void setPayeeName(String name) {
    if (name == _payeeName) return;
    _payeeName = name;
    notifyListeners();
  }

  void setPayee(Payee p) {
    _payeeName = p.displayName;
    _payeeVpa = p.vpa;
    _merchantCode = p.merchantCode;
    notifyListeners();
  }

  void setAmountText(String text) {
    if (amountLocked || text == _amountText) return;
    _amountText = text;
    notifyListeners();
  }

  /// Applies the suggestion unless the person already chose tags.
  void suggestTag(int? tagId) {
    _suggestedTagId = tagId;
    if (tagId != null && !_userTouchedTags && _tagIds.isEmpty) _tagIds.add(tagId);
    notifyListeners();
  }

  void toggleTag(int tagId) {
    _userTouchedTags = true;
    _tagIds.contains(tagId) ? _tagIds.remove(tagId) : _tagIds.add(tagId);
    notifyListeners();
  }

  void setNote(String note) {
    _note = note;
  }

  void setPhoto(String? path) {
    _photoPath = path;
    notifyListeners();
  }

  void setLocationStatus(LocationStatus s) {
    _locationStatus = s;
    notifyListeners();
  }

  void setLocation(GeoPoint? point, {String? placeLabel}) {
    _location = point;
    _locationStatus = point == null ? LocationStatus.unavailable : LocationStatus.captured;
    if (placeLabel != null) _placeLabel = placeLabel;
    notifyListeners();
  }

  void clearLocation() {
    _location = null;
    _placeLabel = null;
    _locationStatus = LocationStatus.none;
    notifyListeners();
  }

  void setPlaceLabel(String? label) {
    _placeLabel = label == null || label.trim().isEmpty ? null : label.trim();
    notifyListeners();
  }

  void setPaidAt(DateTime t) {
    _paidAt = t;
    notifyListeners();
  }

  int? _settlesShareId;

  /// Paying someone back for a split share: prefills the amount and note,
  /// and links the payment so the share isn't counted twice.
  void setPayBack({required int shareId, required int amountPaise, required String note}) {
    _settlesShareId = shareId;
    setAmountText(paiseToEditable(amountPaise));
    setNote(note);
  }

  void setMethod(PaymentMethod m) {
    _method = m;
    notifyListeners();
  }

  /// Fills the form from a saved payment (edit mode).
  void load(Payment p) {
    original = p;
    _payeeName = p.payeeName;
    _payeeVpa = p.payeeVpa;
    _amountText = paiseToEditable(p.amountPaise);
    _tagIds
      ..clear()
      ..addAll(p.tags.map((t) => t.id));
    _userTouchedTags = true;
    _note = p.note ?? '';
    _photoPath = p.photoPath;
    _location = p.location;
    _locationStatus = p.location == null ? LocationStatus.none : LocationStatus.captured;
    _placeLabel = p.placeLabel;
    _paidAt = p.paidAt;
    _method = p.method;
    if (p.rawQr != null) {
      try {
        _qr = UpiQr.parse(p.rawQr!);
        _merchantCode = _qr!.merchantCode;
      } on UpiQrException {
        _qr = null;
      }
    }
    notifyListeners();
  }

  PaymentDraft toDraft({required PaymentStatus status, String? upiApp, String? handoff}) {
    final amount = amountPaise!;
    final o = original;
    // Keep a split's share in proportion when the amount is edited.
    int? share;
    if (o != null && o.isSplit && o.amountPaise > 0) {
      share = (amount * o.mySharePaise / o.amountPaise).round().clamp(0, amount);
    }
    return PaymentDraft(
      payeeName: displayPayeeName.isEmpty ? unnamedPayee : displayPayeeName,
      payeeVpa: _payeeVpa,
      merchantCode: _merchantCode,
      amountPaise: amount,
      mySharePaise: share,
      method: mode == PaymentFormMode.pay ? PaymentMethod.upi : _method,
      status: status,
      paidAt: _paidAt,
      tagIds: _tagIds,
      note: _note,
      location: _location,
      placeLabel: _placeLabel,
      photoPath: _photoPath,
      rawQr: _qr?.raw ?? o?.rawQr,
      upiApp: upiApp ?? o?.upiApp,
      handoffMethod: handoff,
      settlesShareId: o?.settlesShareId ?? _settlesShareId,
    );
  }
}
