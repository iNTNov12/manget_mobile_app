import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/widgets/product_card.dart';
import '../../../core/widgets/hero_banner.dart';
import '../../../core/widgets/modern_search_bar.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../core/widgets/error_widget.dart';
import '../../catalog/providers/graphql_catalog_provider.dart';
import '../../cart/providers/simple_graphql_cart_provider.dart';
import '../../favorites/providers/favorites_provider.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(graphQLProductsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        backgroundColor: theme.colorScheme.primary,
        elevation: 0,
        toolbarHeight: 70,
        title: Row(
          children: [
            Text(
              'Shop',
              style: theme.textTheme.headlineSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w900,
              ),
            ),
            const Spacer(),
            IconButton(
              icon:
                  const Icon(Icons.notifications_outlined, color: Colors.white),
              onPressed: () {},
            ),
          ],
        ),
      ),
      body: productsAsync.when(
        data: (catalogState) {
          final products = catalogState.products;
          return RefreshIndicator(
            onRefresh: () async {
              ref.read(graphQLProductsProvider.notifier).refresh();
            },
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                // Search Bar Section
                Container(
                  color: theme.colorScheme.primary,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                  child: ModernSearchBar(
                    hintText: 'Search for products...',
                    onTap: () {
                      context.push('/catalog');
                    },
                  ),
                ),

                const SizedBox(height: 16),

                // Hero Banner
                HeroBanner(
                  title: 'Special Offers',
                  subtitle: '#BestDeals',
                  imageUrl: 'https://picsum.photos/seed/shop-hero/800/400.jpg',
                  onTap: () {
                    context.push('/catalog');
                  },
                ),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'Deals for you',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: MediaQuery.of(context).size.width < 600
                          ? 0.45 // Mobile
                          : 0.65, // Tablet/Desktop - taller cards
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: products.length > 6 ? 6 : products.length,
                    itemBuilder: (context, index) {
                      final product = products[index];
                      final favorites = ref.watch(favoritesProvider);
                      final cartNotifier =
                          ref.read(simpleGraphQLCartProvider.notifier);

                      return ProductCard(
                        product: product,
                        parentContext: context,
                        onTap: () {
                          context.push('/catalog/product/${product.sku}');
                        },
                        onFavorite: () {
                          ref
                              .read(favoritesProvider.notifier)
                              .toggleFavorite(product);
                        },
                        onAddToCart: (sku, qty, selectedOptions) async {
                          try {
                            await cartNotifier.addToCart(sku, qty,
                                selectedOptions: selectedOptions);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content:
                                      Text('${product.name} added to cart!'),
                                  backgroundColor: Colors.green,
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Failed to add to cart: $e'),
                                  backgroundColor: Colors.red,
                                  duration: const Duration(seconds: 3),
                                  action: e.toString().contains('login')
                                      ? SnackBarAction(
                                          label: 'Login',
                                          onPressed: () =>
                                              context.push('/login'),
                                        )
                                      : null,
                                ),
                              );
                            }
                          }
                        },
                        isFavorite: favorites.any((p) => p.sku == product.sku),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: OutlinedButton(
                    onPressed: () {
                      context.push('/catalog');
                    },
                    child: const Text('View All Products'),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const LoadingWidget(message: 'Loading products...'),
        error: (error, stack) => ErrorDisplayWidget(
          message: error.toString(),
          onRetry: () {
            ref.read(graphQLProductsProvider.notifier).refresh();
          },
        ),
      ),
    );
  }
}
