import 'package:go_router/go_router.dart';

import 'presentation/event_ticket_page.dart';
import 'presentation/verification_page.dart';
import 'presentation/wallet_page.dart';

List<RouteBase> accountRoutes() => [
      GoRoute(path: '/billet/:eventId', builder: (context, state) => EventTicketPage(eventId: state.pathParameters['eventId']!)),
      GoRoute(path: '/portefeuille', builder: (context, state) => const WalletPage()),
      GoRoute(path: '/verification', builder: (context, state) => const VerificationPage()),
    ];
