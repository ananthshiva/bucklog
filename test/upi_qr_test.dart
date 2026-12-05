import 'package:bucklog_upi_spike/domain/upi_qr.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parse', () {
    test('personal QR without amount', () {
      final q = UpiQr.parse(
        'upi://pay?pa=ravi%40okaxis&pn=Ravi%20Kumar&cu=INR',
      );
      expect(q.payeeVpa, 'ravi@okaxis');
      expect(q.payeeName, 'Ravi Kumar');
      expect(q.hasAmount, isFalse);
      expect(q.isMerchant, isFalse);
    });

    test('merchant QR with amount and sign', () {
      final q = UpiQr.parse(
        'upi://pay?pa=shop@ybl&pn=Sharma+Store&mc=5411&tr=ABC123&am=340.00&cu=INR&sign=xyz==',
      );
      expect(q.amountPaise, 34000);
      expect(q.merchantCode, '5411');
      expect(q.isMerchant, isTrue);
      expect(q.isSigned, isTrue);
      expect(q.payeeName, 'Sharma Store');
    });

    test('mc 0000 is personal', () {
      expect(UpiQr.parse('upi://pay?pa=a@b&mc=0000').isMerchant, isFalse);
    });

    test('upper-case keys and scheme', () {
      final q = UpiQr.parse('UPI://PAY?PA=a@b&AM=5');
      expect(q.payeeVpa, 'a@b');
      expect(q.amountPaise, 500);
    });

    test('rejects non-UPI', () {
      expect(
        () => UpiQr.parse('https://example.com'),
        throwsA(isA<UpiQrException>()),
      );
      expect(
        () => UpiQr.parse('upi://mandate?pa=a@b'),
        throwsA(isA<UpiQrException>()),
      );
      expect(
        () => UpiQr.parse('upi://pay?pn=x'),
        throwsA(isA<UpiQrException>()),
      );
    });
  });

  group('buildLink', () {
    test('QR with amount is passed unchanged', () {
      const raw = 'upi://pay?pa=shop@ybl&am=10.00&sign=abc%2B%3D&tr=1';
      expect(UpiQr.parse(raw).buildLink(amountPaise: 999), raw);
    });

    test('QR without amount gets am and cu appended', () {
      expect(
        UpiQr.parse('upi://pay?pa=a@b&pn=A').buildLink(amountPaise: 100),
        'upi://pay?pa=a@b&pn=A&am=1.00&cu=INR',
      );
    });

    test('existing cu is not duplicated', () {
      expect(
        UpiQr.parse('upi://pay?pa=a@b&cu=INR').buildLink(amountPaise: 1050),
        'upi://pay?pa=a@b&cu=INR&am=10.50',
      );
    });

    test('empty am counts as no amount', () {
      expect(
        UpiQr.parse('upi://pay?pa=a@b&am=').buildLink(amountPaise: 100),
        'upi://pay?pa=a@b&am=&am=1.00&cu=INR',
      );
    });

    test('needs an amount when QR has none', () {
      expect(
        () => UpiQr.parse('upi://pay?pa=a@b').buildLink(),
        throwsA(isA<UpiQrException>()),
      );
    });

    test('minimal variant keeping a valid mc', () {
      expect(
        UpiQr.parse('upi://pay?pa=a@b&mc=5411')
            .buildMinimalLink(amountPaise: 100, keepMc: true),
        'upi://pay?pa=a@b&mc=5411&am=1.00&cu=INR',
      );
      expect(
        UpiQr.parse('upi://pay?pa=a@b&mc=0000')
            .buildMinimalLink(amountPaise: 100, keepMc: true),
        'upi://pay?pa=a@b&am=1.00&cu=INR',
      );
    });

    test('minimal variant', () {
      expect(
        UpiQr.parse('upi://pay?pa=a@b&pn=A B&mc=5411&tr=9')
            .buildMinimalLink(amountPaise: 100),
        'upi://pay?pa=a@b&pn=A%20B&am=1.00&cu=INR',
      );
    });
  });

  test('rupee parsing', () {
    expect(parseRupeesToPaise('1'), 100);
    expect(parseRupeesToPaise('1.5'), 150);
    expect(parseRupeesToPaise('1.05'), 105);
    expect(parseRupeesToPaise('1.'), 100);
    expect(parseRupeesToPaise('abc'), isNull);
    expect(parseRupeesToPaise('1.234'), isNull);
    expect(formatPaise(5), '0.05');
  });
}
