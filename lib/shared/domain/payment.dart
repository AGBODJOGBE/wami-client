import 'package:equatable/equatable.dart';

/// Ce que l'écran Paiement doit encaisser, et où aller ensuite.
class PaymentRequest extends Equatable {
  const PaymentRequest({required this.title, required this.lines, required this.successRoute, this.successMessage = 'Paiement confirmé', this.purpose = 'order'});

  /// « 2 × Pass samedi 27 — WeLovEya 2026 »
  final String title;
  final List<PaymentLine> lines;

  /// Écran affiché après un paiement réussi (billet, suivi de course…).
  final String successRoute;
  final String successMessage;

  /// `order`, `ride`, `bus`, `delivery`, `booking`, `topup` (pour l'API `/payments`).
  final String purpose;

  int get total => lines.fold(0, (a, l) => a + l.amount);

  @override
  List<Object?> get props => [title, lines, successRoute, purpose];
}

class PaymentLine extends Equatable {
  const PaymentLine(this.label, this.amount);
  final String label;
  final int amount;

  @override
  List<Object?> get props => [label, amount];
}

/// Moyens de paiement Mobile Money au Bénin (agrégateur à valider).
enum MobileMoney { mtn, moov, celtiis, wallet }

extension MobileMoneyLabel on MobileMoney {
  String get label => switch (this) {
        MobileMoney.mtn => 'MTN MoMo',
        MobileMoney.moov => 'Moov Money',
        MobileMoney.celtiis => 'Celtiis Cash',
        MobileMoney.wallet => 'Portefeuille WAMI',
      };
}
