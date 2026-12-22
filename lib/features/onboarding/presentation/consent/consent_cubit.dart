import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/onboarding_usecases.dart';

class ConsentState extends Equatable {
  const ConsentState({this.firstName = '', this.isAdult = false, this.acceptsTerms = false, this.saving = false, this.done = false, this.error});
  final String firstName;
  final bool isAdult;
  final bool acceptsTerms;
  final bool saving;
  final bool done;
  final String? error;

  bool get canContinue => firstName.trim().length >= 2 && isAdult && acceptsTerms;

  ConsentState copyWith({String? firstName, bool? isAdult, bool? acceptsTerms, bool? saving, bool? done, String? error, bool clearError = false}) =>
      ConsentState(
        firstName: firstName ?? this.firstName,
        isAdult: isAdult ?? this.isAdult,
        acceptsTerms: acceptsTerms ?? this.acceptsTerms,
        saving: saving ?? this.saving,
        done: done ?? this.done,
        error: clearError ? null : (error ?? this.error),
      );

  @override
  List<Object?> get props => [firstName, isAdult, acceptsTerms, saving, done, error];
}

class ConsentCubit extends Cubit<ConsentState> {
  ConsentCubit(this._complete) : super(const ConsentState());
  final CompleteProfile _complete;

  void nameChanged(String v) => emit(state.copyWith(firstName: v, clearError: true));
  void adultChanged(bool v) => emit(state.copyWith(isAdult: v, clearError: true));
  void termsChanged(bool v) => emit(state.copyWith(acceptsTerms: v, clearError: true));

  Future<void> submit() async {
    if (!state.canContinue || state.saving) return;
    emit(state.copyWith(saving: true, clearError: true));
    final r = await _complete(firstName: state.firstName, isAdult: state.isAdult, acceptsTerms: state.acceptsTerms);
    r.fold(
      (f) => emit(state.copyWith(saving: false, error: f.message)),
      (_) => emit(state.copyWith(saving: false, done: true)),
    );
  }
}
