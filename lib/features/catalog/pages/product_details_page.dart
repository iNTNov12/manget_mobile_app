import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../core/widgets/error_widget.dart';
import '../../../core/constants/api_constants.dart';
import '../providers/graphql_catalog_provider.dart';
import '../../cart/providers/simple_graphql_cart_provider.dart';

class ProductDetailsPage extends ConsumerWidget {
  final String sku;

  const ProductDetailsPage({
    super.key,
    required this.sku,
  });

  String _getImageUrl(String? imagePath) {
    if (imagePath == null) {
      return '${ApiConstants.placeholderImageUrl}/$sku/400/500.jpg';
    }

    // Use the correct Magento media URL pattern
    final imagePaths = [
      '${ApiConstants.baseUrl}/media/catalog/product$imagePath', // Direct media path (no cache)
      '${ApiConstants.baseUrl}/media/catalog/product/cache/small/image$imagePath', // Small cached
      '${ApiConstants.baseUrl}/pub/media/catalog/product$imagePath', // Pub media path
    ];

    return imagePaths.first;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productAsync = ref.watch(graphQLProductBySkuProvider(sku));
    final theme = Theme.of(context);

    return Scaffold(
      body: productAsync.when(
        data: (product) {
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 400,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: CachedNetworkImage(
                    imageUrl: _getImageUrl(product.image),
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      color: theme.colorScheme.surface,
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: theme.colorScheme.surface,
                      child: const Icon(Icons.image_not_supported, size: 64),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: theme.textTheme.displaySmall,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'SKU: ${product.sku}',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Text(
                            '\$${product.price.toStringAsFixed(2)}',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: product.stockStatus == 'IN_STOCK'
                                  ? Colors.green.withOpacity(0.1)
                                  : Colors.red.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              product.stockStatus == 'IN_STOCK'
                                  ? 'In Stock'
                                  : 'Out of Stock',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: product.stockStatus == 'IN_STOCK'
                                    ? Colors.green
                                    : Colors.red,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Description',
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        product.description ?? 'No description available',
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 32),
                      CustomButton(
                        text: 'Add to Cart',
                        onPressed: product.stockStatus == 'IN_STOCK'
                            ? () async {
                                try {
                                  await ref
                                      .read(simpleGraphQLCartProvider.notifier)
                                      .addToCart(product.sku, 1);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Added to cart'),
                                        duration: Duration(seconds: 2),
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(e.toString()),
                                        backgroundColor:
                                            theme.colorScheme.error,
                                      ),
                                    );
                                  }
                                }
                              }
                            : () {},
                        icon: Icons.shopping_cart,
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const LoadingWidget(message: 'Loading product...'),
        error: (error, stack) => ErrorDisplayWidget(
          message: 'Error loading product "$sku":\n$error',
          onRetry: () {
            ref.invalidate(graphQLProductBySkuProvider(sku));
          },
        ),
      ),
    );
  }
}
