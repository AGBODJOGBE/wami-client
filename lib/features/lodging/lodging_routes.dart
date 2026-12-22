import 'package:go_router/go_router.dart';

import 'presentation/lodging_detail_page.dart';
import 'presentation/lodging_page.dart';

List<RouteBase> lodgingRoutes() => [
      GoRoute(path: '/hebergement', builder: (context, state) => const LodgingPage()),
      GoRoute(path: '/hebergement/:id', builder: (context, state) => LodgingDetailPage(stayId: state.pathParameters['id']!)),
    ];
