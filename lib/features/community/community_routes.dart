import 'package:go_router/go_router.dart';

import 'presentation/business_page.dart';
import 'presentation/conversation_page.dart';
import 'presentation/messages_page.dart';
import 'presentation/other_profile_page.dart';
import 'presentation/profile_page.dart';
import 'presentation/report_page.dart';

GoRoute profileTabRoute() => GoRoute(path: '/profil', builder: (context, state) => const ProfilePage());

List<RouteBase> communityRoutes() => [
      GoRoute(path: '/u/:id', builder: (context, state) => OtherProfilePage(personId: state.pathParameters['id']!)),
      GoRoute(path: '/etablissement/:id', builder: (context, state) => BusinessPage(businessId: state.pathParameters['id']!)),
      GoRoute(path: '/messages', builder: (context, state) => const MessagesPage()),
      GoRoute(path: '/messages/:id', builder: (context, state) => ConversationPage(conversationId: state.pathParameters['id']!)),
      GoRoute(path: '/signaler', builder: (context, state) => ReportPage(subject: state.extra as String? ?? 'contenu')),
    ];
