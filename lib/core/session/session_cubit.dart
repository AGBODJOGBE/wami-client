import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../network/auth_interceptor.dart';
import '../storage/secure_store.dart';

enum SessionStatus { unknown, guest, signedIn }

class SessionState extends Equatable {
  const SessionState(this.status, {this.firstName});
  final SessionStatus status;
  final String? firstName;

  bool get isSignedIn => status == SessionStatus.signedIn;

  @override
  List<Object?> get props => [status, firstName];
}

/// État de connexion partagé par toute l'app.
///
/// RG-61 : sans compte, on peut tout regarder ; une action (Y aller, aimer,
/// publier, payer…) passe par `requireAccount` (voir `core/session/require_account.dart`).
class SessionCubit extends Cubit<SessionState> {
  SessionCubit(this._secure, this._auth) : super(const SessionState(SessionStatus.unknown)) {
    _auth.onSessionExpired = signOut;
  }

  final SecureStore _secure;
  final AuthInterceptor _auth;

  /// Lit le jeton au démarrage.
  Future<void> restore() async {
    final token = await _secure.readToken();
    _auth.updateToken(token);
    emit(SessionState(token == null ? SessionStatus.guest : SessionStatus.signedIn));
  }

  Future<void> signedIn(String token, {String? firstName}) async {
    await _secure.writeToken(token);
    _auth.updateToken(token);
    emit(SessionState(SessionStatus.signedIn, firstName: firstName));
  }

  void updateFirstName(String firstName) => emit(SessionState(state.status, firstName: firstName));

  Future<void> signOut() async {
    await _secure.clear();
    _auth.updateToken(null);
    emit(const SessionState(SessionStatus.guest));
  }
}
