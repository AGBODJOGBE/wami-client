import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../shared/domain/catalog_repository.dart';
import '../../../shared/domain/entities.dart';

class FeedState extends Equatable {
  const FeedState({
    this.loading = true,
    this.following = false,
    this.mood = 'Ce soir',
    this.stories = const [],
    this.posts = const [],
    this.events = const [],
    this.wish,
    this.error,
  });

  final bool loading;
  final bool following;
  final String mood;
  final List<Story> stories;
  final List<Post> posts;
  final List<WamiEvent> events;
  final (Person, Place)? wish;
  final String? error;

  FeedState copyWith({bool? loading, bool? following, String? mood, List<Story>? stories, List<Post>? posts, List<WamiEvent>? events, (Person, Place)? wish, String? error, bool clearError = false}) =>
      FeedState(
        loading: loading ?? this.loading,
        following: following ?? this.following,
        mood: mood ?? this.mood,
        stories: stories ?? this.stories,
        posts: posts ?? this.posts,
        events: events ?? this.events,
        wish: wish ?? this.wish,
        error: clearError ? null : (error ?? this.error),
      );

  @override
  List<Object?> get props => [loading, following, mood, stories, posts, events, wish, error];
}

/// Fil Découvrir : stories « Ce soir », carte à la une, publications,
/// envie commune, filtres par envie et « Pour vous / Abonnements ».
class FeedCubit extends Cubit<FeedState> {
  FeedCubit(this._repo) : super(const FeedState());
  final CatalogRepository _repo;

  Future<void> load() async {
    emit(state.copyWith(loading: true, clearError: true));
    final stories = await _repo.tonight();
    final events = await _repo.events();
    final wish = await _repo.sharedWish();
    final posts = await _repo.feed(following: state.following, mood: state.mood);
    posts.fold(
      (f) => emit(state.copyWith(loading: false, error: f.message)),
      (list) => emit(state.copyWith(
        loading: false,
        posts: list,
        stories: stories.valueOrNull ?? const [],
        events: events.valueOrNull ?? const [],
        wish: wish.valueOrNull,
      )),
    );
  }

  Future<void> setFollowing(bool v) async {
    emit(state.copyWith(following: v));
    await load();
  }

  Future<void> setMood(String m) async {
    emit(state.copyWith(mood: m));
    await load();
  }

  Future<void> toggleLike(String postId) async {
    final r = await _repo.toggleLike(postId);
    r.fold((_) {}, (p) => emit(state.copyWith(posts: [for (final x in state.posts) x.id == p.id ? p : x])));
  }
}
