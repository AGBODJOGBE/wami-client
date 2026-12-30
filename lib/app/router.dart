import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../core/adaptive/tab_shell.dart';
import '../core/session/session_cubit.dart';
import '../core/storage/key_value_store.dart';
import '../features/dev_gallery/presentation/gallery_page.dart';
import '../features/discover/discover_routes.dart';
import '../features/explore/explore_routes.dart';
import '../features/mobility/mobility_routes.dart';
import '../features/account/account_routes.dart';
import '../features/activities/activities_routes.dart';
import '../features/bus/bus_routes.dart';
import '../features/community/community_routes.dart';
import '../features/delivery/delivery_routes.dart';
import '../features/lodging/lodging_routes.dart';
import '../features/onboarding/presentation/code/code_cubit.dart';
import '../features/onboarding/presentation/code/code_page.dart';
import '../features/onboarding/presentation/consent/consent_cubit.dart';
import '../features/onboarding/presentation/consent/identity_page.dart';
import '../features/onboarding/presentation/intro/intro_page.dart';
import '../features/onboarding/presentation/location/location_cubit.dart';
import '../features/onboarding/presentation/location/location_page.dart';
import '../features/onboarding/presentation/moods/moods_cubit.dart';
import '../features/onboarding/presentation/moods/moods_page.dart';
import '../features/onboarding/presentation/start/start_page.dart';
import '../features/onboarding/presentation/welcome/phone_cubit.dart';
import '../features/onboarding/presentation/welcome/welcome_page.dart';
import '../features/onboarding/presentation/widgets/onboarding_args.dart';
import '../features/settings/presentation/settings_page.dart';
import 'di.dart';

/// Écran de départ :
/// - premier lancement → intro animée ;
/// - ensuite → le Fil si une session existe, sinon Bienvenue.
String launchLocation() {
  if (sl<KeyValueStore>().getBool(StoreKeys.introSeen) != true) return '/intro';
  return sl<SessionCubit>().state.isSignedIn ? '/fil' : '/bienvenue';
}

/// Fondu (sortie de l'intro) : la transition par défaut de chaque système
/// s'applique partout ailleurs.
CustomTransitionPage<void> _fade(GoRouterState state, Widget child) => CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 400),
      transitionsBuilder: (context, a, _, child) => FadeTransition(opacity: a, child: child),
    );

GoRouter buildRouter({String? initialLocation}) {
  return GoRouter(
    initialLocation: initialLocation ?? launchLocation(),
    routes: [
      GoRoute(
        path: '/intro',
        builder: (context, state) => IntroPage(
          onDone: () async {
            await sl<KeyValueStore>().setBool(StoreKeys.introSeen, true);
            if (context.mounted) context.go(sl<SessionCubit>().state.isSignedIn ? '/fil' : '/bienvenue');
          },
        ),
      ),
      GoRoute(path: '/bienvenue', pageBuilder: (context, state) => _fade(state, const StartPage())),
      GoRoute(
        path: '/numero',
        builder: (context, state) => BlocProvider(create: (_) => PhoneCubit(sl()), child: const WelcomePage()),
      ),
      // RG-61 : connexion demandée au milieu d'une action, en fenêtre plein écran.
      GoRoute(
        path: '/connexion',
        pageBuilder: (context, state) => MaterialPage<void>(
          key: state.pageKey,
          fullscreenDialog: true,
          child: BlocProvider(create: (_) => PhoneCubit(sl()), child: WelcomePage(returnTo: state.extra as String? ?? '/fil')),
        ),
      ),
      GoRoute(
        path: '/code',
        redirect: (context, state) => state.extra is CodeArgs ? null : '/numero',
        builder: (context, state) {
          final args = state.extra! as CodeArgs;
          return BlocProvider(
            create: (_) => CodeCubit(sl(), sl(), args.ticket),
            child: CodePage(returnTo: args.returnTo),
          );
        },
      ),
      GoRoute(
        path: '/identite',
        builder: (context, state) => BlocProvider(
          // Âge et conditions acceptés à l'étape Numéro (RG-01).
          create: (_) => ConsentCubit(sl(), accepted: true),
          child: IdentityPage(returnTo: state.extra as String?),
        ),
      ),
      GoRoute(path: '/consentement', redirect: (context, state) => '/identite'),
      GoRoute(
        path: '/envies',
        builder: (context, state) => BlocProvider(create: (_) => MoodsCubit(sl(), sl())..load(), child: const MoodsPage()),
      ),
      GoRoute(
        path: '/autorisations',
        builder: (context, state) => BlocProvider(create: (_) => LocationCubit(sl(), sl()), child: const LocationPage()),
      ),
      GoRoute(path: '/localisation', redirect: (context, state) => '/autorisations'),
      // Anciennes adresses (v2), gardées pour les liens et notifications déjà envoyés.
      GoRoute(path: '/decouvrir', redirect: (context, state) => '/fil'),
      GoRoute(path: '/sorties', redirect: (context, state) => '/activites'),
      GoRoute(path: '/reglages', builder: (context, state) => const SettingsPage()),
      GoRoute(path: '/galerie', builder: (context, state) => const GalleryPage()),
      ...discoverRoutes(),
      ...exploreRoutes(),
      ...mobilityRoutes(),
      ...busRoutes(),
      ...deliveryRoutes(),
      ...lodgingRoutes(),
      ...communityRoutes(),
      ...accountRoutes(),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => WamiTabShell(shell: shell, onMove: () => shell.goBranch(WamiTabShell.moveBranch)),
        branches: [
          StatefulShellBranch(routes: [feedTabRoute()]),
          StatefulShellBranch(routes: [mapTabRoute()]),
          StatefulShellBranch(routes: [activitiesTabRoute()]),
          StatefulShellBranch(routes: [profileTabRoute()]),
          StatefulShellBranch(routes: [partirTabRoute()]),
        ],
      ),
    ],
  );
}
