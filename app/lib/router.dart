import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'features/auth/auth_provider.dart';
import 'features/auth/login_screen.dart';
import 'features/customers/customer_form_screen.dart';
import 'features/customers/customers_screen.dart';
import 'features/home/home_screen.dart';
import 'features/inventory/inventory_form_screen.dart';
import 'features/inventory/inventory_screen.dart';
import 'features/labor/labor_form_screen.dart';
import 'features/labor/labor_screen.dart';
import 'features/quotes/public_quote_screen.dart';
import 'features/service_orders/service_order_details_screen.dart';
import 'features/service_orders/service_order_form_screen.dart';
import 'features/service_orders/service_order_item_form_screen.dart';
import 'features/service_orders/service_orders_screen.dart';
import 'features/vehicles/vehicle_form_screen.dart';
import 'features/vehicles/vehicles_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/login',
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/quote/:token',
        builder: (context, state) {
          final token = state.pathParameters['token']!;
          return PublicQuoteScreen(token: token);
        },
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/customers',
        builder: (context, state) => const CustomersScreen(),
      ),
      GoRoute(
        path: '/customers/new',
        builder: (context, state) => const CustomerFormScreen(),
      ),
      GoRoute(
        path: '/vehicles',
        builder: (context, state) => const VehiclesScreen(),
      ),
      GoRoute(
        path: '/vehicles/new',
        builder: (context, state) => const VehicleFormScreen(),
      ),
      GoRoute(
        path: '/inventory',
        builder: (context, state) => const InventoryScreen(),
      ),
      GoRoute(
        path: '/inventory/new',
        builder: (context, state) => const InventoryFormScreen(),
      ),
      GoRoute(
        path: '/labor',
        builder: (context, state) => const LaborScreen(),
      ),
      GoRoute(
        path: '/labor/new',
        builder: (context, state) => const LaborFormScreen(),
      ),
      GoRoute(
        path: '/service-orders',
        builder: (context, state) => const ServiceOrdersScreen(),
      ),
      GoRoute(
        path: '/service-orders/new',
        builder: (context, state) => const ServiceOrderFormScreen(),
      ),
      GoRoute(
        path: '/service-orders/:id/add-item',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return ServiceOrderItemFormScreen(orderId: id);
        },
      ),
      GoRoute(
        path: '/service-orders/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return ServiceOrderDetailsScreen(orderId: id);
        },
      ),
    ],
    redirect: (context, state) {
      if (state.uri.path.startsWith('/quote/')) {
        return null;
      }

      final authState = ref.read(authProvider);
      final isLoggedIn = authState.status == AuthStatus.authenticated;
      final isLoginRoute = state.matchedLocation == '/login';

      if (isLoggedIn && isLoginRoute) {
        return '/home';
      }

      if (!isLoggedIn && !isLoginRoute) {
        return '/login';
      }

      return null;
    },
  );

  ref.listen<AuthState>(authProvider, (_, __) {
    router.refresh();
  });

  return router;
});
