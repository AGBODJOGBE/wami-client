import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/onboarding_entities.dart';
import '../../domain/usecases/onboarding_usecases.dart';

enum CodeStatus { typing, verifying, success, locked }

class CodeState extends Equatable {
  const CodeState({
    required this.ticket,
    this.code = '',
    this.status = CodeStatus.typing,
    this.error,
    this.secondsLeft = 60,
    this.result,
    this.errorCount = 0,
  });

  final OtpTicket ticket;
  final String code;
  final CodeStatus status;
  final String? error;

  /// Renvoi possible quand ce compteur arrive à 0.
  final int secondsLeft;
  final AuthResult? result;

  /// Augmente à chaque erreur : l'écran secoue les cases.
  final int errorCount;

  CodeState copyWith({
    OtpTicket? ticket,
    String? code,
    CodeStatus? status,
    String? error,
    bool clearError = false,
    int? secondsLeft,
    AuthResult? result,
    int? errorCount,
  }) =>
      CodeState(
        ticket: ticket ?? this.ticket,
        code: code ?? this.code,
        status: status ?? this.status,
        error: clearError ? null : (error ?? this.error),
        secondsLeft: secondsLeft ?? this.secondsLeft,
        result: result ?? this.result,
        errorCount: errorCount ?? this.errorCount,
      );

  @override
  List<Object?> get props => [ticket, code, status, error, secondsLeft, result, errorCount];
}

class CodeCubit extends Cubit<CodeState> {
  CodeCubit(this._verify, this._request, OtpTicket ticket) : super(CodeState(ticket: ticket, secondsLeft: ticket.resendAfter.inSeconds)) {
    _startCountdown();
  }

  final VerifyCode _verify;
  final RequestCode _request;
  Timer? _timer;

  void _startCountdown() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (state.secondsLeft <= 0) {
        t.cancel();
        return;
      }
      emit(state.copyWith(secondsLeft: state.secondsLeft - 1));
    });
  }

  /// Saisie (clavier ou remplissage automatique du SMS).
  Future<void> changed(String raw) async {
    if (state.status == CodeStatus.verifying || state.status == CodeStatus.locked) return;
    final code = raw.replaceAll(RegExp(r'\D'), '');
    final clipped = code.length > 6 ? code.substring(0, 6) : code;
    emit(state.copyWith(code: clipped, status: CodeStatus.typing, clearError: true));
    if (clipped.length == 6) await _submit();
  }

  Future<void> _submit() async {
    emit(state.copyWith(status: CodeStatus.verifying));
    final r = await _verify(state.ticket, state.code);
    r.fold(
      (f) => emit(state.copyWith(
        code: '',
        status: f is InvalidCodeFailure && f.attemptsLeft <= 0 ? CodeStatus.locked : CodeStatus.typing,
        error: f.message,
        errorCount: state.errorCount + 1,
      )),
      (res) => emit(state.copyWith(status: CodeStatus.success, result: res)),
    );
  }

  Future<void> resend() async {
    if (state.secondsLeft > 0) return;
    final r = await _request(state.ticket.phone.digits);
    r.fold(
      (f) => emit(state.copyWith(error: f.message)),
      (t) {
        emit(CodeState(ticket: t, secondsLeft: t.resendAfter.inSeconds));
        _startCountdown();
      },
    );
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
