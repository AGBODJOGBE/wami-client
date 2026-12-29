import 'package:go_router/go_router.dart';

import 'domain/lodging.dart';
import 'presentation/booking_confirmed_page.dart';
import 'presentation/lodging_detail_page.dart';
import 'presentation/lodging_page.dart';
import 'presentation/stays_map_page.dart';

List<RouteBase> lodgingRoutes() => [
      GoRoute(path: '/hebergement', builder: (context, state) => const LodgingPage()),
      // Avant `/hebergement/:id`, pour que « carte » ne soit pas pris pour un identifiant.
      GoRoute(
        path: '/hebergement/carte',
        builder: (context, state) => StaysMapPage(
          kind: state.uri.queryParameters['type'] == 'appartement' ? StayKind.apartment : StayKind.hotel,
          city: state.uri.queryParameters['ville'] ?? 'Cotonou',
        ),
      ),
      GoRoute(path: '/hebergement/:id', builder: (context, state) => LodgingDetailPage(stayId: state.pathParameters['id']!)),
      GoRoute(
        path: '/reservation/:stayId',
        builder: (context, state) {
          final q = state.uri.queryParameters;
          final ms = int.tryParse(q['du'] ?? '');
          return BookingConfirmedPage(
            stayId: state.pathParameters['stayId']!,
            arrival: ms == null ? DateTime.now().add(const Duration(days: 3)) : DateTime.fromMillisecondsSinceEpoch(ms),
            nights: int.tryParse(q['nuits'] ?? '') ?? 1,
          );
        },
      ),
    ];
