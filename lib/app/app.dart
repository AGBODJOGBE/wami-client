import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import '../core/session/session_cubit.dart';
import '../core/theme/theme_cubit.dart';
import '../core/theme/wami_theme.dart';
import 'di.dart';
import 'router.dart';

class WamiApp extends StatefulWidget {
  const WamiApp({super.key, this.initialLocation});

  /// Pour les tests : écran de départ forcé.
  final String? initialLocation;

  @override
  State<WamiApp> createState() => _WamiAppState();
}

class _WamiAppState extends State<WamiApp> {
  late final GoRouter _router = buildRouter(initialLocation: widget.initialLocation);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>.value(value: sl<ThemeCubit>()),
        BlocProvider<SessionCubit>.value(value: sl<SessionCubit>()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, theme) => MaterialApp.router(
          title: 'WAMI',
          debugShowCheckedModeBanner: false,
          routerConfig: _router,
          theme: WamiTheme.light(platform: theme.platformOverride),
          darkTheme: WamiTheme.dark(platform: theme.platformOverride),
          themeMode: theme.resolved,
          locale: const Locale('fr', 'FR'),
          supportedLocales: const [Locale('fr', 'FR'), Locale('fr')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          // Icônes de la barre d'état lisibles sur fond clair comme sombre.
          builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
            value: Theme.of(context).brightness == Brightness.dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
            child: child ?? const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}
