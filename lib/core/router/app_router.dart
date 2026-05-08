import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/pages/login_page.dart';
import '../../features/auth/pages/register_page.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/home/pages/home_page.dart';
import '../../features/catalog/pages/catalog_page.dart';
import '../../features/catalog/pages/product_details_page.dart';
import '../../features/cart/pages/cart_page.dart';
import '../../features/checkout/pages/checkout_page.dart';
import '../../features/checkout/pages/thank_you_page.dart';
import '../../features/favorites/pages/favorites_page.dart';
import '../../features/orders/pages/orders_page.dart';
import '../../features/profile/pages/profile_page.dart';
import '../widgets/app_shell.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final isAuthenticated = authState.isAuthenticated;
      final isLoginRoute = state.matchedLocation == '/login' ||
          state.matchedLocation == '/register';

      if (!isAuthenticated && !isLoginRoute) {
        return '/login';
      }

      if (isAuthenticated && isLoginRoute) {
        return '/';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterPage(),
      ),
      ShellRoute(
        builder: (context, state, child) {
          int currentIndex = 0;
          final location = state.matchedLocation;

          if (location.startsWith('/catalog')) {
            currentIndex = 1;
          } else if (location == '/cart') {
            currentIndex = 2;
          } else if (location == '/favorites') {
            currentIndex = 3;
          } else if (location == '/profile') {
            currentIndex = 4;
          }

          return AppShell(
            currentIndex: currentIndex,
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const HomePage(),
          ),
          GoRoute(
            path: '/catalog',
            builder: (context, state) => const CatalogPage(),
            routes: [
              GoRoute(
                path: 'product/:sku',
                builder: (context, state) {
                  final sku = state.pathParameters['sku']!;
                  return ProductDetailsPage(sku: sku);
                },
              ),
            ],
          ),
          GoRoute(
            path: '/cart',
            builder: (context, state) => const CartPage(),
          ),
          GoRoute(
            path: '/checkout',
            builder: (context, state) => const CheckoutPage(),
          ),
          GoRoute(
            path: '/thank-you',
            builder: (context, state) {
              final orderId = state.uri.queryParameters['orderId'] ?? 'Unknown';
              final orderTotal =
                  double.tryParse(state.uri.queryParameters['total'] ?? '0') ??
                      0.0;
              return ThankYouPage(
                orderId: orderId,
                orderTotal: orderTotal,
              );
            },
          ),
          GoRoute(
            path: '/orders',
            builder: (context, state) => const OrdersPage(),
          ),
          GoRoute(
            path: '/favorites',
            builder: (context, state) => const FavoritesPage(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfilePage(),
          ),
        ],
      ),
    ],
  );
});
