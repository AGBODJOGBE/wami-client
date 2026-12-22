import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'result.dart';

class LoadState<T> extends Equatable {
  const LoadState({this.loading = true, this.value, this.error});
  final bool loading;
  final T? value;
  final String? error;

  @override
  List<Object?> get props => [loading, value, error];
}

/// Cubit générique pour les écrans de détail : charge une valeur, garde
/// l'erreur lisible, et permet de la remplacer après une action (j'aime…).
class LoadCubit<T> extends Cubit<LoadState<T>> {
  LoadCubit(this._fetch) : super(LoadState<T>());
  final Future<Result<T>> Function() _fetch;

  Future<void> load() async {
    emit(LoadState<T>(value: state.value));
    final r = await _fetch();
    r.fold(
      (f) => emit(LoadState<T>(loading: false, error: f.message)),
      (v) => emit(LoadState<T>(loading: false, value: v)),
    );
  }

  void replace(T value) => emit(LoadState<T>(loading: false, value: value));
}
