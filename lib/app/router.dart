import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../core/adaptive/dialogs.dart';
import '../core/adaptive/tab_shell.dart';
import '../core/session/session_cubit.dart';
import '../core/storage/key_value_store.dart';
import '../features/dev_gallery/presentation/gallery_page.dart';
import '../features/discover/presentation/discover_page.dart';
import '../features/onboarding/presentation/code/code_cubit.dart';
import '../features/onboarding/presentation/code/code_page.dart';
import '../features/onboarding/presentation/consent/consent_cubit.dart';
import '../features/onboarding/presentation/consent/consent_page.dart';
import '../features/onboarding/presentation/intro/intro_page.dart';
import '../features/onboarding/presentation/location/location_cubit.dart';
import '../features/onboarding/presentation/location/location_page.dart';
import '../features/onboarding/presentation/moods/moods_cubit.dart';
import '../features/onboarding/presentation/moods/moods_page.dart';
import '../features/onboarding/presentation/welcome/phone_cubit.dart';
import '../features/onboarding/presentation/welcome/welcome_page.dart';
import '../features/onboarding/presentation/widgets/onboarding_args.dart';
import '../features/settings/presentation/settings_page.dart';
import 'di.dart';

/// Écran de départ :
/// - premier lancement → intro animée ;
/// - ensuite → Découvrir si une session existe, sinon Bienvenue.
String launchLocation() {
  if (sl<KeyValueStore>().getBool(StoreKeys.introSeen) != true) return '/intro';
  return sl<SessionCubit>().state.isSignedIn ? '/decouvrir' : '/bienvenue';
}

/// Fondu (sortie de l'intro) : la transition par défaut de chaque système
/// s'applique partout ailleurs.
CustomTransitionPage<void> _fade(GoRouterState state, Widget child) => CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 400),
      transitionsBuilder: (context, a, _, child) => FadeTransition(opacity: a, child: child),
    );

Future<void> _openMove(BuildContext context) async {
  final choice = await showWamiActionSheet<String>(
    context,
    title: 'Où allez-vous ?',
    actions: const [
      WamiDialogAction(label: 'Course', value: 'lot 4', isDefault: true),
      WamiDialogAction(label: 'Sortie planifiée', value: 'lot 4'),
      WamiDialogAction(label: 'Bus Bénin', value: 'lot 5'),
      WamiDialogAction(label: 'Livraison', value: 'lot 5'),
      WamiDialogAction(label: 'Hébergement', value: 'lot 5'),
    ],
  );
  if (choice != null && context.mounted) showWamiToast(context, 'Arrive au $choice.');
}

GoRouter buildRouter({String? initialLocation}) {
  return GoRouter(
    initialLocation: initialLocation ?? launchLocation(),
    routes: [
      GoRoute(
        path: '/intro',
        builder: (context, state) => IntroPage(
          onDone: () async {
            await sl<KeyValueStore>().setBool(StoreKeys.introSeen, true);
            if (context.mounted) context.go(sl<SessionCubit>().state.isSignedIn ? '/decouvrir' : '/bienvenue');
          },
        ),
      ),
      GoRoute(
        path: '/bienvenue',
        pageBuilder: (context, state) => _fade(
          state,
          BlocProvider(create: (_) => PhoneCubit(sl()), child: const WelcomePage()),
        ),
      ),
      // RG-61 : connexion demandée au milieu d'une action, en fenêtre plein écran.
      GoRoute(
        path: '/connexion',
        pageBuilder: (context, state) => MaterialPage<void>(
          key: state.pageKey,
          fullscreenDialog: true,
          child: BlocProvider(create: (_) => PhoneCubit(sl()), child: WelcomePage(returnTo: state.extra as String? ?? '/decouvrir')),
        ),
      ),
      GoRoute(
        path: '/code',
        redirect: (context, state) => state.extra is CodeArgs ? null : '/bienvenue',
        builder: (context, state) {
          final args = state.extra! as CodeArgs;
          return BlocProvider(
            create: (_) => CodeCubit(sl(), sl(), args.ticket),
            child: CodePage(returnTo: args.returnTo),
          );
        },
      ),
      GoRoute(
        path: '/consentement',
        builder: (context, state) => BlocProvider(
          create: (_) => ConsentCubit(sl()),
          child: ConsentPage(returnTo: state.extra as String?),
        ),
      ),
      GoRoute(
        path: '/envies',
        builder: (context, state) => BlocProvider(create: (_) => MoodsCubit(sl(), sl())..load(), child: const MoodsPage()),
      ),
      GoRoute(
        path: '/localisation',
        builder: (context, state) => BlocProvider(create: (_) => LocationCubit(sl(), sl()), child: const LocationPage()),
      ),
      GoRoute(path: '/reglages', builder: (context, state) => const SettingsPage()),
      GoRoute(path: '/galerie', builder: (context, state) => const GalleryPage()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => WamiTabShell(shell: shell, onMove: () => _openMove(context)),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: '/decouvrir', builder: (context, state) => const DiscoverPage())]),
          StatefulShellBranch(routes: [GoRoute(path: '/carte', builder: (context, state) => const ComingSoonTab(title: 'Carte', lot: 'lot 3'))]),
          StatefulShellBranch(routes: [GoRoute(path: '/sorties', builder: (context, state) => const ComingSoonTab(title: 'Mes sorties', lot: 'lot 7'))]),
          StatefulShellBranch(routes: [GoRoute(path: '/profil', builder: (context, state) => const ProfilePreviewTab())]),
        ],
      ),
    ],
  );
}
