import 'dart:ui' show Color;

import 'package:equatable/equatable.dart';

/// Numéro béninois : 10 chiffres commençant par 01 (plan de numérotation 2024).
/// Préfixe +229 fixe au lancement.
class PhoneNumber extends Equatable {
  const PhoneNumber._(this.digits);

  /// `null` si le numéro n'est pas valide.
  static PhoneNumber? tryParse(String input) {
    final d = input.replaceAll(RegExp(r'\D'), '');
    if (d.length != 10 || !d.startsWith('01')) return null;
    return PhoneNumber._(d);
  }

  final String digits;

  String get e164 => '+229$digits';

  /// « 01 97 45 23 18 »
  String get display => formatDigits(digits);

  static String formatDigits(String digits) {
    final b = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && i.isEven) b.write(' ');
      b.write(digits[i]);
    }
    return b.toString();
  }

  @override
  List<Object?> get props => [digits];
}

/// Demande de code envoyée : identifiant et délai avant renvoi possible.
class OtpTicket extends Equatable {
  const OtpTicket({required this.requestId, required this.phone, this.resendAfter = const Duration(seconds: 60)});
  final String requestId;
  final PhoneNumber phone;
  final Duration resendAfter;

  @override
  List<Object?> get props => [requestId, phone, resendAfter];
}

/// Résultat d'un code juste. RG-62 : un numéro déjà inscrit va directement à Découvrir.
class AuthResult extends Equatable {
  const AuthResult({required this.accessToken, required this.isNewUser, this.firstName});
  final String accessToken;
  final bool isNewUser;
  final String? firstName;

  @override
  List<Object?> get props => [accessToken, isNewUser, firstName];
}

/// Une envie (Plage, Maquis, Concerts…) : elle oriente le fil Découvrir.
class Mood extends Equatable {
  const Mood({required this.id, required this.label, required this.color});
  final String id;
  final String label;
  final Color color;

  @override
  List<Object?> get props => [id, label, color];
}

/// Ville de l'utilisateur (choisie ou trouvée par la position).
class City extends Equatable {
  const City({required this.id, required this.name, required this.lat, required this.lng});
  final String id;
  final String name;
  final double lat;
  final double lng;

  @override
  List<Object?> get props => [id];
}

/// Version des conditions d'utilisation acceptée (enregistrée avec la date).
const currentTermsVersion = '2026-12';
