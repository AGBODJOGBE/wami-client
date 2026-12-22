import '../../../core/error/failures.dart';
import '../../../core/utils/result.dart';
import '../../../shared/domain/payment.dart';

enum PaymentStatus { pending, succeeded, failed }

/// `POST /payments` (avec clé d'idempotence), puis suivi du statut.
/// Le client ne voit jamais les identifiants de l'agrégateur Mobile Money.
abstract interface class PaymentRepository {
  Future<Result<String>> start(PaymentRequest request, MobileMoney method, String phone);
  Future<Result<PaymentStatus>> status(String paymentId);
  Future<Result<int>> walletBalance();
}

/// Démo : le paiement est confirmé 3 s après la demande (le temps de valider
/// sur le téléphone). Un numéro qui finit par 13 est refusé.
class FakePaymentRepository implements PaymentRepository {
  final Map<String, DateTime> _started = {};
  final Map<String, bool> _ok = {};
  int _wallet = 12500;

  @override
  Future<Result<String>> start(PaymentRequest request, MobileMoney method, String phone) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (method == MobileMoney.wallet && request.total > _wallet) return const Err(InsufficientFundsFailure());
    final id = 'pay-${DateTime.now().millisecondsSinceEpoch}';
    _started[id] = DateTime.now();
    _ok[id] = !phone.replaceAll(' ', '').endsWith('13');
    if (method == MobileMoney.wallet) _wallet -= request.total;
    return Ok(id);
  }

  @override
  Future<Result<PaymentStatus>> status(String paymentId) async {
    final t = _started[paymentId];
    if (t == null) return const Err(UnavailableFailure('Paiement introuvable.'));
    if (DateTime.now().difference(t) < const Duration(seconds: 3)) return const Ok(PaymentStatus.pending);
    return Ok(_ok[paymentId]! ? PaymentStatus.succeeded : PaymentStatus.failed);
  }

  @override
  Future<Result<int>> walletBalance() async => Ok(_wallet);
}
