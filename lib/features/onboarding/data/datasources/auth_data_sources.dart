import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/onboarding_entities.dart';

abstract interface class AuthDataSource {
  Future<OtpTicket> requestCode(PhoneNumber phone);
  Future<AuthResult> verifyCode(OtpTicket ticket, String code);
  Future<void> updateMe(Map<String, Object?> fields);
}

/// Appels réels (cahier des charges, section 12.2).
class AuthRemoteDataSource implements AuthDataSource {
  AuthRemoteDataSource(this._api);
  final ApiClient _api;

  @override
  Future<OtpTicket> requestCode(PhoneNumber phone) async {
    final json = await _api.post('/auth/otp/request', body: {'phone': phone.e164});
    return OtpTicket(
      requestId: json['request_id'] as String,
      phone: phone,
      resendAfter: Duration(seconds: (json['resend_after'] as num?)?.toInt() ?? 60),
    );
  }

  @override
  Future<AuthResult> verifyCode(OtpTicket ticket, String code) async {
    final json = await _api.post('/auth/otp/verify', body: {'request_id': ticket.requestId, 'code': code});
    final user = json['user'] as Map<String, dynamic>?;
    return AuthResult(
      accessToken: json['access_token'] as String,
      isNewUser: json['is_new_user'] as bool? ?? true,
      firstName: user?['first_name'] as String?,
    );
  }

  @override
  Future<void> updateMe(Map<String, Object?> fields) => _api.patch('/me', body: fields);
}

/// Serveur simulé pour développer sans backend.
///
/// - Code juste : 482913. Cinq essais, puis blocage.
/// - Un numéro qui finit par 00 est « déjà inscrit » (RG-62).
/// - Un numéro qui finit par 99 est « suspendu ».
class AuthFakeDataSource implements AuthDataSource {
  AuthFakeDataSource({this.latency = const Duration(milliseconds: 700)});
  final Duration latency;
  static const demoCode = '482913';
  final Map<String, int> _attempts = {};
  final Map<String, Object?> me = {};

  @override
  Future<OtpTicket> requestCode(PhoneNumber phone) async {
    await Future<void>.delayed(latency * 2);
    if (phone.digits.endsWith('99')) throw const BusinessRuleException('suspended');
    _attempts[phone.digits] = 0;
    return OtpTicket(requestId: 'req-${phone.digits}', phone: phone);
  }

  @override
  Future<AuthResult> verifyCode(OtpTicket ticket, String code) async {
    await Future<void>.delayed(latency * 2);
    final used = (_attempts[ticket.phone.digits] ?? 0) + 1;
    _attempts[ticket.phone.digits] = used;
    if (code != demoCode) throw BusinessRuleException('invalid_code', '${5 - used}');
    final existing = ticket.phone.digits.endsWith('00');
    return AuthResult(accessToken: 'fake-token-${ticket.phone.digits}', isNewUser: !existing, firstName: existing ? 'Afi' : null);
  }

  @override
  Future<void> updateMe(Map<String, Object?> fields) async {
    await Future<void>.delayed(latency);
    me.addAll(fields);
  }
}
