import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/onboarding_entities.dart';
import '../../domain/usecases/onboarding_usecases.dart';

enum PhoneStatus { editing, sending, sent }

class PhoneState extends Equatable {
  const PhoneState({this.digits = '', this.status = PhoneStatus.editing, this.error, this.ticket});
  final String digits;
  final PhoneStatus status;
  final String? error;
  final OtpTicket? ticket;

  bool get isComplete => PhoneNumber.tryParse(digits) != null;

  PhoneState copyWith({String? digits, PhoneStatus? status, String? error, OtpTicket? ticket, bool clearError = false}) => PhoneState(
        digits: digits ?? this.digits,
        status: status ?? this.status,
        error: clearError ? null : (error ?? this.error),
        ticket: ticket ?? this.ticket,
      );

  @override
  List<Object?> get props => [digits, status, error, ticket];
}

class PhoneCubit extends Cubit<PhoneState> {
  PhoneCubit(this._requestCode) : super(const PhoneState());
  final RequestCode _requestCode;

  void changed(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    emit(state.copyWith(digits: digits, status: PhoneStatus.editing, clearError: true));
  }

  Future<void> submit() async {
    if (!state.isComplete || state.status == PhoneStatus.sending) return;
    emit(state.copyWith(status: PhoneStatus.sending, clearError: true));
    final r = await _requestCode(state.digits);
    r.fold(
      (f) => emit(state.copyWith(status: PhoneStatus.editing, error: f.message)),
      (ticket) => emit(state.copyWith(status: PhoneStatus.sent, ticket: ticket)),
    );
  }

  /// Après la navigation vers l'écran du code.
  void consumed() => emit(state.copyWith(status: PhoneStatus.editing));
}
