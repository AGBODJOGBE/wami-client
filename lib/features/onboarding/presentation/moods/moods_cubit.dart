import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/onboarding_entities.dart';
import '../../domain/repositories/onboarding_repositories.dart';
import '../../domain/usecases/onboarding_usecases.dart';

class MoodsState extends Equatable {
  const MoodsState({this.all = const [], this.selected = const [], this.findFriends = false, this.saving = false, this.done = false, this.error});
  final List<Mood> all;
  final List<String> selected;
  final bool findFriends;
  final bool saving;
  final bool done;
  final String? error;

  int get missing {
    final m = SaveMoods.minimum - selected.length;
    return m < 0 ? 0 : m;
  }
  bool get ready => missing == 0;

  MoodsState copyWith({List<Mood>? all, List<String>? selected, bool? findFriends, bool? saving, bool? done, String? error, bool clearError = false}) =>
      MoodsState(
        all: all ?? this.all,
        selected: selected ?? this.selected,
        findFriends: findFriends ?? this.findFriends,
        saving: saving ?? this.saving,
        done: done ?? this.done,
        error: clearError ? null : (error ?? this.error),
      );

  @override
  List<Object?> get props => [all, selected, findFriends, saving, done, error];
}

class MoodsCubit extends Cubit<MoodsState> {
  MoodsCubit(this._repo, this._save) : super(const MoodsState());
  final ProfileRepository _repo;
  final SaveMoods _save;

  Future<void> load() async {
    final r = await _repo.moods();
    r.fold((f) => emit(state.copyWith(error: f.message)), (all) => emit(state.copyWith(all: all)));
  }

  void toggle(String id) {
    final sel = [...state.selected];
    sel.contains(id) ? sel.remove(id) : sel.add(id);
    emit(state.copyWith(selected: sel, clearError: true));
  }

  /// Préférence seulement : l'accès aux contacts sera demandé au moment de
  /// l'utiliser (écran Amis), jamais pendant l'inscription.
  void toggleFriends() => emit(state.copyWith(findFriends: !state.findFriends));

  Future<void> submit() async {
    if (!state.ready || state.saving) return;
    emit(state.copyWith(saving: true, clearError: true));
    final r = await _save(state.selected);
    r.fold((f) => emit(state.copyWith(saving: false, error: f.message)), (_) => emit(state.copyWith(saving: false, done: true)));
  }
}
