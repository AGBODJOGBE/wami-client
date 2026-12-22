import 'package:flutter_test/flutter_test.dart';
import 'package:wami_client/core/utils/format.dart';
import 'package:wami_client/shared/domain/payment.dart';

void main() {
  test('montants en F CFA avec espace insécable fine', () {
    expect(Fmt.fcfa(800), '800 F');
    expect(Fmt.fcfa(12500), '12\u202F500 F');
    expect(Fmt.fcfa(1250000), '1\u202F250\u202F000 F');
  });

  test('durées', () {
    expect(Fmt.minutes(9), '9 min');
    expect(Fmt.minutes(75), '1 h 15');
  });

  test('total d’un paiement', () {
    const r = PaymentRequest(title: 'Test', lines: [PaymentLine('A', 5000), PaymentLine('B', 3000)], successRoute: '/');
    expect(r.total, 8000);
  });
}
