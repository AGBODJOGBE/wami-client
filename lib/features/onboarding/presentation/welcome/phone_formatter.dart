import 'package:flutter/services.dart';

import '../../domain/entities/onboarding_entities.dart';

/// Garde 10 chiffres au plus et les groupe par deux : « 01 97 45 23 18 ».
class BeninPhoneFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 10) digits = digits.substring(0, 10);
    final text = PhoneNumber.formatDigits(digits);
    return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
  }
}
