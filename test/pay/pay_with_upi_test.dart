import 'package:bucklog/features/pay/payment_form.dart';
import 'package:bucklog/core/domain/models.dart';
import 'package:bucklog/services/upi/payment_handoff.dart';
import 'package:bucklog/services/upi/upi_apps.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakePlatform extends UpiPlatform {
  final opened = <String>[];

  @override
  Future<UpiLaunchResult> openApp(String package) async {
    opened.add(package);
    return const UpiReturned();
  }

  @override
  Future<UpiLaunchResult> launchLink(String link, {String? package}) =>
      throw StateError('Pay with UPI must not send links');
}

const _gpay = UpiApp(
  package: 'com.google.android.apps.nbu.paisa.user',
  label: 'Google Pay',
);

void main() {
  group('Pay with UPI form', () {
    test('only the amount is required to pay', () {
      final f = PaymentFormController(
        mode: PaymentFormMode.pay,
        now: DateTime(2026, 12, 6),
      );
      expect(f.canSubmit, isFalse);
      f.setAmountText('120');
      expect(f.canSubmit, isTrue);
    });

    test('an unnamed payment is saved as "UPI payment"', () {
      final f = PaymentFormController(
        mode: PaymentFormMode.pay,
        now: DateTime(2026, 12, 6),
      )..setAmountText('120');
      expect(
        f.toDraft(status: PaymentStatus.pending).payeeName,
        PaymentFormController.unnamedPayee,
      );
      f.setPayeeName('Chai stall');
      expect(f.toDraft(status: PaymentStatus.pending).payeeName, 'Chai stall');
    });

    test('recording a past payment still needs a payee', () {
      final f = PaymentFormController(
        mode: PaymentFormMode.record,
        now: DateTime(2026, 12, 6),
      )..setAmountText('120');
      expect(f.canSubmit, isFalse);
    });
  });

  group('handoff', () {
    test('every payment opens the UPI app, never a link', () async {
      final platform = _FakePlatform();
      String? copied;
      const request = HandoffRequest(amountPaise: 12050, app: _gpay);
      final handoff = HandoffPolicy(platform).primaryFor(request);
      expect(handoff.method, HandoffMethod.openApp);
      final h = OpenAppHandoff(platform, copy: (t) async => copied = t);
      expect(await h.start(request), isA<UpiReturned>());
      expect(platform.opened, [_gpay.package]);
      expect(copied, '120.50');
    });

    test('copies the UPI ID when there is one', () async {
      String? copied;
      final h = OpenAppHandoff(_FakePlatform(), copy: (t) async => copied = t);
      await h.start(
        const HandoffRequest(
          payeeVpa: 'shop@ybl',
          amountPaise: 100,
          app: _gpay,
        ),
      );
      expect(copied, 'shop@ybl');
    });

    test('needs an app to open', () async {
      final r = await OpenAppHandoff(_FakePlatform())
          .start(const HandoffRequest(amountPaise: 100, app: null));
      expect(r, isA<UpiLaunchFailed>());
    });

    test('hint names the app and amount', () {
      expect(
        OpenAppHandoff.hint(
          const HandoffRequest(amountPaise: 12000, app: _gpay),
        ),
        'Scan and pay ₹120 in GPay (amount copied), then come back.',
      );
    });
  });
}
