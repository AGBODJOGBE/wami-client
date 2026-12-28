import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/activity.dart';

class ActivitiesState extends Equatable {
  const ActivitiesState({this.loading = true, this.all = const [], this.filter, this.query = '', this.error});
  final bool loading;
  final List<Activity> all;

  /// null = Tout.
  final ActivityStatus? filter;
  final String query;
  final String? error;

  int count(ActivityStatus? s) => s == null ? all.length : all.where((a) => a.status == s).length;

  List<Activity> get visible {
    final q = query.trim().toLowerCase();
    return [
      for (final a in all)
        if ((filter == null || a.status == filter) &&
            (q.isEmpty || '${a.reference} ${a.subtitle} ${a.from.$2} ${a.to.$2}'.toLowerCase().contains(q)))
          a,
    ];
  }

  ActivitiesState copyWith({bool? loading, List<Activity>? all, ActivityStatus? Function()? filter, String? query, String? Function()? error}) => ActivitiesState(
        loading: loading ?? this.loading,
        all: all ?? this.all,
        filter: filter != null ? filter() : this.filter,
        query: query ?? this.query,
        error: error != null ? error() : this.error,
      );

  @override
  List<Object?> get props => [loading, all, filter, query, error];
}

/// 10.1 Mes activités : recherche et filtres par état.
class ActivitiesCubit extends Cubit<ActivitiesState> {
  ActivitiesCubit(this._repo) : super(const ActivitiesState());
  final ActivityRepository _repo;

  Future<void> load() async {
    emit(state.copyWith(loading: true, error: () => null));
    final r = await _repo.activities();
    r.fold(
      (f) => emit(state.copyWith(loading: false, error: () => f.message)),
      (list) => emit(state.copyWith(loading: false, all: list)),
    );
  }

  void setFilter(ActivityStatus? s) => emit(state.copyWith(filter: () => s));
  void search(String q) => emit(state.copyWith(query: q));
}
