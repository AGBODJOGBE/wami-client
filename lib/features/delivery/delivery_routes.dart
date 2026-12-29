import 'package:go_router/go_router.dart';

import 'presentation/cart_page.dart';
import 'presentation/delivery_page.dart';
import 'presentation/delivery_tracking_page.dart';
import 'presentation/meals_page.dart';
import 'presentation/menu_page.dart';

List<RouteBase> deliveryRoutes() => [
      GoRoute(
        path: '/livraison',
        // Ancienne entrée des repas (v2) : /livraison?mode=repas.
        redirect: (context, state) => state.uri.queryParameters['mode'] == 'repas' ? '/repas' : null,
        builder: (context, state) => const DeliveryPage(),
      ),
      GoRoute(path: '/repas', builder: (context, state) => const MealsPage()),
      GoRoute(path: '/menu/:id', builder: (context, state) => MenuPage(restaurantId: state.pathParameters['id']!)),
      GoRoute(
        path: '/panier',
        redirect: (context, state) => state.extra is CartArgs ? null : '/repas',
        builder: (context, state) => CartPage(args: state.extra! as CartArgs),
      ),
      GoRoute(path: '/livraison/suivi/:id', builder: (context, state) => DeliveryTrackingPage(orderId: state.pathParameters['id']!)),
    ];
