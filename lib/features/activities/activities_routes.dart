import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../app/di.dart';
import 'presentation/activities_cubit.dart';
import 'presentation/activities_page.dart';

/// Onglet Activités (dans la coquille à onglets).
GoRoute activitiesTabRoute() => GoRoute(
      path: '/activites',
      builder: (context, state) => BlocProvider(create: (_) => ActivitiesCubit(sl())..load(), child: const ActivitiesPage()),
    );
