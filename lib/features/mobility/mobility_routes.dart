import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../shared/domain/payment.dart';
import '../payment/presentation/payment_page.dart';
import 'domain/mobility.dart';
import 'presentation/arrival_page.dart';
import 'presentation/go_page.dart';
import 'presentation/group_page.dart';
import 'presentation/invitation_page.dart';
import 'presentation/matching_page.dart';
import 'presentation/meeting_point_page.dart';
import 'presentation/move_page.dart';
import 'presentation/outing_page.dart';
import 'presentation/redo_outing_page.dart';
import 'presentation/ride_page.dart';
import 'presentation/share_page.dart';
import 'presentation/split_fare_page.dart';

/// Écrans ouverts par-dessus les onglets. Les écrans qui ont besoin d'un
/// objet (course, paiement) reviennent au Fil s'il manque (relance de l'app).
List<RouteBase> mobilityRoutes() => [
      GoRoute(
        path: '/partir',
        pageBuilder: (context, state) => MaterialPage<void>(key: state.pageKey, fullscreenDialog: true, child: const MovePage()),
      ),
      // Ancien nom (v2) : les liens déjà partagés restent valables.
      GoRoute(path: '/bouger', redirect: (context, state) => '/partir'),
      GoRoute(path: '/y-aller/:placeId', builder: (context, state) => GoPage(placeId: state.pathParameters['placeId']!)),
      GoRoute(
        path: '/recherche-chauffeur',
        redirect: (context, state) => state.extra is RideDraft ? null : '/fil',
        builder: (context, state) => MatchingPage(draft: state.extra! as RideDraft),
      ),
      GoRoute(
        path: '/course',
        redirect: (context, state) => state.extra is Ride ? null : '/fil',
        builder: (context, state) => RidePage(ride: state.extra! as Ride),
      ),
      GoRoute(
        path: '/arrivee',
        redirect: (context, state) => state.extra is Ride ? null : '/fil',
        builder: (context, state) => ArrivalPage(ride: state.extra! as Ride),
      ),
      GoRoute(
        path: '/partager',
        pageBuilder: (context, state) => MaterialPage<void>(
          key: state.pageKey,
          fullscreenDialog: true,
          child: SharePage(placeId: state.uri.queryParameters['lieu']),
        ),
      ),
      GoRoute(path: '/sortie', builder: (context, state) => const OutingPage()),
      GoRoute(path: '/refaire/:postId', builder: (context, state) => RedoOutingPage(postId: state.pathParameters['postId']!)),
      GoRoute(path: '/groupe', builder: (context, state) => GroupPage(placeId: state.extra as String?)),
      GoRoute(path: '/invitation/:id', builder: (context, state) => InvitationPage(inviteId: state.pathParameters['id']!)),
      GoRoute(path: '/rendez-vous/:id', builder: (context, state) => MeetingPointPage(groupId: state.pathParameters['id']!)),
      GoRoute(path: '/partage-frais/:id', builder: (context, state) => SplitFarePage(groupId: state.pathParameters['id']!)),
      GoRoute(
        path: '/paiement',
        redirect: (context, state) => state.extra is PaymentRequest ? null : '/fil',
        builder: (context, state) => PaymentPage(request: state.extra! as PaymentRequest),
      ),
    ];
