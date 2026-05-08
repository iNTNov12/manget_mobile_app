import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../core/widgets/error_widget.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../providers/orders_provider.dart';
import '../providers/order_filter_provider.dart';
import '../providers/product_image_provider.dart';
import '../models/order_model.dart';
import '../../cart/providers/simple_graphql_cart_provider.dart';

class OrdersPage extends ConsumerWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(ordersProvider);
    final selectedFilter = ref.watch(orderFilterProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Orders'),
        actions: [
          // Filter dropdown
          PopupMenuButton<OrderStatus>(
            icon: const Icon(Icons.filter_list),
            tooltip: 'Filter by status',
            onSelected: (OrderStatus status) {
              ref.read(orderFilterProvider.notifier).state = status;
            },
            itemBuilder: (BuildContext context) {
              return OrderStatus.values.map((OrderStatus status) {
                return PopupMenuItem<OrderStatus>(
                  value: status,
                  child: Row(
                    children: [
                      Icon(
                        status == selectedFilter
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(status.displayName),
                    ],
                  ),
                );
              }).toList();
            },
          ),
          IconButton(
            onPressed: () {
              ref.invalidate(ordersProvider);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Refreshing orders...'),
                  duration: Duration(seconds: 1),
                ),
              );
            },
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh Orders',
          ),
        ],
      ),
      body: ordersAsync.when(
        data: (orders) {
          if (orders.isEmpty) {
            return const EmptyStateWidget(
              message: 'No orders yet',
              icon: Icons.receipt_long_outlined,
            );
          }

          // Filter orders by selected status
          List<OrderModel> filteredOrders = orders;
          if (selectedFilter != OrderStatus.all) {
            filteredOrders = orders.where((order) {
              return order.status.toLowerCase() ==
                  selectedFilter.name.toLowerCase();
            }).toList();
          }

          if (filteredOrders.isEmpty) {
            return EmptyStateWidget(
              message: 'No ${selectedFilter.displayName.toLowerCase()} orders',
              icon: Icons.receipt_long_outlined,
            );
          }

          // Sort orders: pending orders first, then by date (newest first)
          final sortedOrders = List<OrderModel>.from(filteredOrders);
          sortedOrders.sort((a, b) {
            // Pending orders come first
            final aIsPending = a.status.toLowerCase() == 'pending';
            final bIsPending = b.status.toLowerCase() == 'pending';

            if (aIsPending && !bIsPending) return -1;
            if (!aIsPending && bIsPending) return 1;

            // If both have same status priority, sort by date (newest first)
            return b.createdAt.compareTo(a.createdAt);
          });

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(ordersProvider);
              // Wait a moment for the refresh to complete
              await Future.delayed(const Duration(milliseconds: 500));
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Orders refreshed'),
                    duration: Duration(seconds: 1),
                  ),
                );
              }
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: sortedOrders.length,
              itemBuilder: (context, index) {
                final order = sortedOrders[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Order #${order.incrementId}',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: _getStatusColor(order.status)
                                    .withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                order.status.toUpperCase(),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: _getStatusColor(order.status),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Date: ${order.formattedDate}',
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Total: \$${order.grandTotal.toStringAsFixed(2)}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${order.items.length} item(s)',
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 8),

                        // Show products in this order
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Products:',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ...order.items.take(3).map((item) => Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Row(
                                    children: [
                                      // Product image
                                      OrderItemImage(
                                        urlKey: item.urlKey,
                                        size: 40,
                                      ),
                                      const SizedBox(width: 12),

                                      // Product name and quantity
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item.name,
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(
                                                color: theme
                                                    .colorScheme.onSurface
                                                    .withOpacity(0.7),
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            Text(
                                              'x${item.qtyOrdered}',
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(
                                                color: theme
                                                    .colorScheme.onSurface
                                                    .withOpacity(0.5),
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                )),
                            if (order.items.length > 3)
                              Text(
                                '... and ${order.items.length - 3} more',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurface
                                      .withOpacity(0.7),
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                          ],
                        ),

                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: () async {
                            final confirmed = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Reorder'),
                                content: const Text(
                                    'Add all items from this order to your cart?'),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, false),
                                    child: const Text('Cancel'),
                                  ),
                                  ElevatedButton(
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    child: const Text('Reorder'),
                                  ),
                                ],
                              ),
                            );

                            if (confirmed == true && context.mounted) {
                              try {
                                for (final item in order.items) {
                                  await ref
                                      .read(simpleGraphQLCartProvider.notifier)
                                      .addToCart(
                                        item.sku,
                                        item.qtyOrdered,
                                      );
                                }
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Items added to cart'),
                                      backgroundColor: Colors.green,
                                    ),
                                  );
                                }
                              } catch (e) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(e.toString()),
                                      backgroundColor: theme.colorScheme.error,
                                    ),
                                  );
                                }
                              }
                            }
                          },
                          child: const Text('Reorder'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
        loading: () => const LoadingWidget(message: 'Loading orders...'),
        error: (error, stack) => ErrorDisplayWidget(
          message: error.toString(),
          onRetry: () {
            ref.invalidate(ordersProvider);
          },
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'processing':
        return Colors.blue;
      case 'complete':
        return Colors.green;
      case 'canceled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}

// Widget to display product image using URL key-based provider
class OrderItemImage extends ConsumerWidget {
  final String? urlKey;
  final double size;

  const OrderItemImage({
    super.key,
    required this.urlKey,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    if (urlKey == null || urlKey!.isEmpty) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: theme.colorScheme.surface,
        ),
        child: Icon(
          Icons.image,
          size: size * 0.5,
          color: theme.colorScheme.onSurface.withOpacity(0.3),
        ),
      );
    }

    final imageAsync = ref.watch(productImageByUrlKeyProvider(urlKey!));

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: theme.colorScheme.surface,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: imageAsync.when(
          data: (imageUrl) {
            if (imageUrl == null) {
              return Container(
                color: theme.colorScheme.surface,
                child: Icon(
                  Icons.image,
                  size: size * 0.5,
                  color: theme.colorScheme.onSurface.withOpacity(0.3),
                ),
              );
            }
            return Image.network(
              imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: theme.colorScheme.surface,
                  child: Icon(
                    Icons.image_not_supported,
                    size: size * 0.5,
                    color: theme.colorScheme.onSurface.withOpacity(0.3),
                  ),
                );
              },
            );
          },
          loading: () => Container(
            color: theme.colorScheme.surface,
            child: Center(
              child: SizedBox(
                width: size * 0.3,
                height: size * 0.3,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          ),
          error: (_, __) => Container(
            color: theme.colorScheme.surface,
            child: Icon(
              Icons.image_not_supported,
              size: size * 0.5,
              color: theme.colorScheme.onSurface.withOpacity(0.3),
            ),
          ),
        ),
      ),
    );
  }
}
