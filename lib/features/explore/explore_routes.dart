import 'package:go_router/go_router.dart';

import 'presentation/map_page.dart';
import 'presentation/notifications_page.dart';
import 'presentation/propose_place_page.dart';
import 'presentation/search_page.dart';

GoRoute mapTabRoute() => GoRoute(path: '/carte', builder: (context, state) => const MapPage());

List<RouteBase> exploreRoutes() => [
      GoRoute(path: '/recherche', builder: (context, state) => const SearchPage()),
      GoRoute(path: '/notifications', builder: (context, state) => const NotificationsPage()),
      GoRoute(path: '/proposer-lieu', builder: (context, state) => const ProposePlacePage()),
    ];
