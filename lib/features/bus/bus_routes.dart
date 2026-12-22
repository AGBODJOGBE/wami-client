import 'package:go_router/go_router.dart';

import 'domain/bus.dart';
import 'presentation/bus_checkout_page.dart';
import 'presentation/bus_radar_page.dart';
import 'presentation/bus_search_page.dart';
import 'presentation/bus_seat_page.dart';
import 'presentation/bus_ticket_page.dart';

List<RouteBase> busRoutes() => [
      GoRoute(path: '/bus', builder: (context, state) => const BusSearchPage()),
      GoRoute(path: '/bus/places/:tripId', builder: (context, state) => BusSeatPage(tripId: state.pathParameters['tripId']!)),
      GoRoute(
        path: '/bus/paiement',
        redirect: (context, state) => state.extra is BusHold ? null : '/bus',
        builder: (context, state) => BusCheckoutPage(hold: state.extra! as BusHold),
      ),
      GoRoute(path: '/bus/billet/:id', builder: (context, state) => BusTicketPage(ticketId: state.pathParameters['id']!)),
      GoRoute(path: '/bus/radar/:tripId', builder: (context, state) => BusRadarPage(tripId: state.pathParameters['tripId']!)),
    ];
