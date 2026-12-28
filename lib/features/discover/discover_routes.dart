import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../app/di.dart';
import '../../core/utils/load_cubit.dart';
import '../../core/utils/result.dart';
import '../../shared/domain/catalog_repository.dart';
import '../../shared/domain/entities.dart';
import 'presentation/event_page.dart';
import 'presentation/feed_cubit.dart';
import 'presentation/feed_page.dart';
import 'presentation/immersive_page.dart';
import 'presentation/place_page.dart';
import 'presentation/post_page.dart';

/// Onglet Fil, l'accueil (dans la coquille à onglets).
GoRoute feedTabRoute() => GoRoute(
      path: '/fil',
      builder: (context, state) => BlocProvider(create: (_) => FeedCubit(sl())..load(), child: const FeedPage()),
    );

/// Écrans de détail, affichés par-dessus les onglets.
List<RouteBase> discoverRoutes() => [
      GoRoute(
        path: '/immersif/:id',
        builder: (context, state) => ImmersivePage(startPostId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/publication/:id',
        builder: (context, state) {
          final repo = sl<CatalogRepository>();
          final id = state.pathParameters['id']!;
          return BlocProvider(create: (_) => LoadCubit<Post>(() => repo.post(id))..load(), child: const PostPage());
        },
      ),
      GoRoute(
        path: '/lieu/:id',
        builder: (context, state) {
          final repo = sl<CatalogRepository>();
          final id = state.pathParameters['id']!;
          Future<Result<PlaceDetail>> fetch() async {
            final place = await repo.place(id);
            final posts = await repo.postsAt(id);
            return place.map((p) => (p, posts.valueOrNull ?? const <Post>[]));
          }

          return BlocProvider(create: (_) => LoadCubit<PlaceDetail>(fetch)..load(), child: const PlacePage());
        },
      ),
      GoRoute(
        path: '/evenement/:id',
        builder: (context, state) {
          final repo = sl<CatalogRepository>();
          final id = state.pathParameters['id']!;
          return BlocProvider(create: (_) => LoadCubit<WamiEvent>(() => repo.event(id))..load(), child: const EventPage());
        },
      ),
    ];
