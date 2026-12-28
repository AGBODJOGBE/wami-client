import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../shared/domain/catalog_repository.dart';
import '../../../shared/domain/entities.dart';

/// Onglets du Fil (cahier des charges 5.2).
enum FeedTab { forYou, friends, nearby }

extension FeedTabLabel on FeedTab {
  String get label => switch (this) { FeedTab.forYou => 'Pour toi', FeedTab.friends => 'Amis', FeedTab.nearby => 'Près de moi' };
}

class FeedState extends Equatable {
  const FeedState({
    this.loading = true,
    this.tab = FeedTab.forYou,
    this.posts = const [],
    this.pulse = const [],
    this.events = const [],
    this.saved = const {},
    this.wish,
    this.lastVisit,
    this.error,
  });

  final bool loading;
  final FeedTab tab;
  final List<Post> posts;

  /// Pouls de la ville : lieux au-delà du seuil d'affluence (RG-68).
  final List<Place> pulse;
  final List<WamiEvent> events;

  /// Publications enregistrées dans les envies (identifiants).
  final Set<String> saved;

  /// Sortie de groupe proposée (organisateur, lieu).
  final (Person, Place)? wish;

  /// Bandeau « Hier, tu étais à … » (RG-69).
  final Place? lastVisit;
  final String? error;

  FeedState copyWith({
    bool? loading,
    FeedTab? tab,
    List<Post>? posts,
    List<Place>? pulse,
    List<WamiEvent>? events,
    Set<String>? saved,
    (Person, Place)? wish,
    Place? lastVisit,
    bool dismissVisit = false,
    String? error,
    bool clearError = false,
  }) =>
      FeedState(
        loading: loading ?? this.loading,
        tab: tab ?? this.tab,
        posts: posts ?? this.posts,
        pulse: pulse ?? this.pulse,
        events: events ?? this.events,
        saved: saved ?? this.saved,
        wish: wish ?? this.wish,
        lastVisit: dismissVisit ? null : (lastVisit ?? this.lastVisit),
        error: clearError ? null : (error ?? this.error),
      );

  @override
  List<Object?> get props => [loading, tab, posts, pulse, events, saved, wish, lastVisit, error];
}

/// Fil (accueil v4) : bandeau de partage, pouls de la ville, publications
/// « ticket de sortie », sortie de groupe, agrégat d'événement.
class FeedCubit extends Cubit<FeedState> {
  FeedCubit(this._repo, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now,
        super(const FeedState());

  final CatalogRepository _repo;
  final DateTime Function() _clock;

  Future<void> load() async {
    emit(state.copyWith(loading: true, clearError: true));
    final places = await _repo.places();
    final events = await _repo.events();
    final wish = await _repo.sharedWish();
    final visit = await _repo.lastVisit();
    final posts = await _repo.feed(following: state.tab == FeedTab.friends);
    final hour = _clock().hour;
    posts.fold(
      (f) => emit(state.copyWith(loading: false, error: f.message)),
      (list) {
        final all = places.valueOrNull ?? const <Place>[];
        final pulse = [...all.where((p) => p.crowdAt(hour) != Crowd.calm)]..sort((a, b) => b.crowdLevelAt(hour).compareTo(a.crowdLevelAt(hour)));
        var ordered = list;
        if (state.tab == FeedTab.nearby) {
          final minutes = {for (final p in all) p.id: p.minutes};
          ordered = [...list]..sort((a, b) => (minutes[a.placeId] ?? 99).compareTo(minutes[b.placeId] ?? 99));
        }
        emit(state.copyWith(
          loading: false,
          posts: ordered,
          pulse: pulse,
          events: events.valueOrNull ?? const [],
          wish: wish.valueOrNull,
          lastVisit: visit.valueOrNull,
        ));
      },
    );
  }

  Future<void> setTab(FeedTab tab) async {
    if (tab == state.tab) return;
    emit(state.copyWith(tab: tab));
    await load();
  }

  Future<void> toggleLike(String postId) async {
    final r = await _repo.toggleLike(postId);
    r.fold((_) {}, (p) => emit(state.copyWith(posts: [for (final x in state.posts) x.id == p.id ? p : x])));
  }

  void toggleSave(String postId) {
    final next = {...state.saved};
    if (!next.remove(postId)) next.add(postId);
    emit(state.copyWith(saved: next));
  }

  /// Le bandeau de partage n'est proposé qu'une fois (RG-69).
  void dismissVisit() => emit(state.copyWith(dismissVisit: true));
}
