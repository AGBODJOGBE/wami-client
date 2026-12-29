import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/onboarding_usecases.dart';

/// État de 1.4 Identité. La déclaration 18 ans et plus et les conditions
/// sont cochées à l'étape Numéro (RG-01) et arrivent ici déjà vraies.
class ConsentState extends Equatable {
  const ConsentState({
    this.firstName = '',
    this.lastName = '',
    this.handle = '',
    this.isAdult = false,
    this.acceptsTerms = false,
    this.saving = false,
    this.done = false,
    this.error,
  });
  final String firstName;
  final String lastName;

  /// Pseudo public saisi ; vide = proposé à partir du prénom.
  final String handle;
  final bool isAdult;
  final bool acceptsTerms;
  final bool saving;
  final bool done;
  final String? error;

  // À valider : la disponibilité viendra de l'API (GET /handles/:h).
  static const _taken = {'wami', 'admin', 'support', 'kevin', 'cotonou'};

  /// Pseudo retenu : celui saisi, sinon le prénom sans accents ni espaces.
  String get effectiveHandle {
    final raw = (handle.trim().isEmpty ? firstName : handle).toLowerCase();
    const from = 'àâäéèêëîïôöùûüç';
    const to = 'aaaeeeeiioouuuc';
    final b = StringBuffer();
    for (final ch in raw.split('')) {
      final i = from.indexOf(ch);
      final v = i >= 0 ? to[i] : ch;
      if (RegExp(r'[a-z0-9._]').hasMatch(v)) b.write(v);
    }
    return b.toString();
  }

  bool get handleValid => effectiveHandle.length >= 3 && effectiveHandle.length <= 20;
  bool get handleFree => handleValid && !_taken.contains(effectiveHandle);

  bool get canContinue => firstName.trim().length >= 2 && isAdult && acceptsTerms && (handle.trim().isEmpty || handleFree);

  ConsentState copyWith({String? firstName, String? lastName, String? handle, bool? isAdult, bool? acceptsTerms, bool? saving, bool? done, String? error, bool clearError = false}) =>
      ConsentState(
        firstName: firstName ?? this.firstName,
        lastName: lastName ?? this.lastName,
        handle: handle ?? this.handle,
        isAdult: isAdult ?? this.isAdult,
        acceptsTerms: acceptsTerms ?? this.acceptsTerms,
        saving: saving ?? this.saving,
        done: done ?? this.done,
        error: clearError ? null : (error ?? this.error),
      );

  @override
  List<Object?> get props => [firstName, lastName, handle, isAdult, acceptsTerms, saving, done, error];
}

class ConsentCubit extends Cubit<ConsentState> {
  ConsentCubit(this._complete, {bool accepted = false}) : super(ConsentState(isAdult: accepted, acceptsTerms: accepted));
  final CompleteProfile _complete;

  void nameChanged(String v) => emit(state.copyWith(firstName: v, clearError: true));
  void lastNameChanged(String v) => emit(state.copyWith(lastName: v, clearError: true));
  void handleChanged(String v) => emit(state.copyWith(handle: v, clearError: true));
  void adultChanged(bool v) => emit(state.copyWith(isAdult: v, clearError: true));
  void termsChanged(bool v) => emit(state.copyWith(acceptsTerms: v, clearError: true));

  Future<void> submit() async {
    if (!state.canContinue || state.saving) return;
    emit(state.copyWith(saving: true, clearError: true));
    final r = await _complete(
      firstName: state.firstName,
      lastName: state.lastName,
      handle: state.handleValid ? state.effectiveHandle : null,
      isAdult: state.isAdult,
      acceptsTerms: state.acceptsTerms,
    );
    r.fold(
      (f) => emit(state.copyWith(saving: false, error: f.message)),
      (_) => emit(state.copyWith(saving: false, done: true)),
    );
  }
}
