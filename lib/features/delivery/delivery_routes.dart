import 'package:go_router/go_router.dart';

import 'presentation/delivery_page.dart';
import 'presentation/delivery_tracking_page.dart';
import 'presentation/menu_page.dart';

List<RouteBase> deliveryRoutes() => [
      GoRoute(path: '/livraison', builder: (context, state) => DeliveryPage(meals: state.uri.queryParameters['mode'] == 'repas')),
      GoRoute(path: '/menu/:id', builder: (context, state) => MenuPage(restaurantId: state.pathParameters['id']!)),
      GoRoute(path: '/livraison/suivi/:id', builder: (context, state) => DeliveryTrackingPage(orderId: state.pathParameters['id']!)),
    ];
