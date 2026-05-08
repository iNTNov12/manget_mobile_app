import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../core/widgets/error_widget.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../features/favorites/providers/favorites_provider.dart';
import '../../catalog/models/product_model.dart';
import '../providers/simple_graphql_cart_provider.dart';

class CartPage extends ConsumerStatefulWidget {
  const CartPage({super.key});

  @override
  ConsumerState<CartPage> createState() => _CartPageState();
}

class _CartPageState extends ConsumerState<CartPage> {
  final Set<int> _selectedItems = {};
  bool _isSelectionMode = false;

  void _toggleSelection(int itemId) {
    setState(() {
      if (_selectedItems.contains(itemId)) {
        _selectedItems.remove(itemId);
      } else {
        _selectedItems.add(itemId);
      }
      if (_selectedItems.isEmpty) {
        _isSelectionMode = false;
      }
    });
  }

  void _selectAll(List<int> itemIds) {
    setState(() {
      _selectedItems.addAll(itemIds);
    });
  }

  void _clearSelection() {
    setState(() {
      _selectedItems.clear();
      _isSelectionMode = false;
    });
  }

  Future<void> _removeSelected() async {
    final cartNotifier = ref.read(simpleGraphQLCartProvider.notifier);
    for (final itemId in _selectedItems) {
      await cartNotifier.removeItem(itemId);
    }
    _clearSelection();
  }

  Future<void> _moveSelectedToFavorites(List<ProductModel> products) async {
    final favoritesNotifier = ref.read(favoritesProvider.notifier);
    for (final product in products) {
      if (!_selectedItems
          .any((id) => products.indexWhere((p) => p.id == id) >= 0)) continue;
      await favoritesNotifier.toggleFavorite(product);
    }
    _clearSelection();
  }

  @override
  Widget build(BuildContext context) {
    final cartAsync = ref.watch(simpleGraphQLCartProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: _isSelectionMode
            ? Text('${_selectedItems.length} selected')
            : const Text('Shopping Cart'),
        leading: _isSelectionMode
            ? IconButton(
                icon: const Icon(Icons.close),
                onPressed: _clearSelection,
              )
            : null,
        actions: [
          if (_isSelectionMode) ...[
            TextButton(
              onPressed: _removeSelected,
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ] else if (cartAsync.hasValue && cartAsync.value!.items.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.select_all),
              onPressed: () {
                setState(() {
                  _isSelectionMode = true;
                  _selectAll(
                      cartAsync.value!.items.map((i) => i.itemId).toList());
                });
              },
            ),
        ],
      ),
      body: cartAsync.when(
        data: (cart) {
          if (cart.isEmpty) {
            return const EmptyStateWidget(
              message: 'Your cart is empty',
              icon: Icons.shopping_cart_outlined,
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: cart.items.length,
                  itemBuilder: (context, index) {
                    final item = cart.items[index];
                    final isSelected = _selectedItems.contains(item.itemId);

                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: InkWell(
                        onTap: _isSelectionMode
                            ? () => _toggleSelection(item.itemId)
                            : () =>
                                context.push('/catalog/product/${item.sku}'),
                        onLongPress: () {
                          setState(() {
                            _isSelectionMode = true;
                            _toggleSelection(item.itemId);
                          });
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              if (_isSelectionMode)
                                Padding(
                                  padding: const EdgeInsets.only(right: 12),
                                  child: Checkbox(
                                    value: isSelected,
                                    onChanged: (_) =>
                                        _toggleSelection(item.itemId),
                                  ),
                                ),
                              Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  color: theme.colorScheme.surface,
                                ),
                                child: item.image != null
                                    ? ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: CachedNetworkImage(
                                          imageUrl: item.image!,
                                          fit: BoxFit.cover,
                                          placeholder: (context, url) =>
                                              const Center(
                                            child: CircularProgressIndicator(),
                                          ),
                                          errorWidget: (context, url, error) =>
                                              const Icon(Icons.image),
                                        ),
                                      )
                                    : const Icon(Icons.image, size: 32),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.name,
                                      style: theme.textTheme.titleMedium,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'SKU: ${item.sku}',
                                      style: theme.textTheme.bodySmall,
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Text(
                                          '\$${item.total.toStringAsFixed(2)}',
                                          style: theme.textTheme.titleMedium
                                              ?.copyWith(
                                            color: theme.colorScheme.primary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          '(\$${item.price.toStringAsFixed(2)} each)',
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: theme
                                                .colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              if (!_isSelectionMode)
                                Column(
                                  children: [
                                    Row(
                                      children: [
                                        IconButton(
                                          icon: const Icon(
                                              Icons.remove_circle_outline),
                                          onPressed: () async {
                                            if (item.qty > 1) {
                                              await ref
                                                  .read(
                                                      simpleGraphQLCartProvider
                                                          .notifier)
                                                  .updateQuantity(item.itemId,
                                                      item.qty - 1);
                                            }
                                          },
                                          iconSize: 20,
                                        ),
                                        Text(
                                          '${item.qty}',
                                          style: theme.textTheme.titleMedium,
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                              Icons.add_circle_outline),
                                          onPressed: () async {
                                            await ref
                                                .read(simpleGraphQLCartProvider
                                                    .notifier)
                                                .updateQuantity(
                                                    item.itemId, item.qty + 1);
                                          },
                                          iconSize: 20,
                                        ),
                                      ],
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline),
                                      onPressed: () async {
                                        await ref
                                            .read(simpleGraphQLCartProvider
                                                .notifier)
                                            .removeItem(item.itemId);
                                      },
                                      color: theme.colorScheme.error,
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              if (!_isSelectionMode)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, -5),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Subtotal',
                              style: theme.textTheme.titleMedium,
                            ),
                            Text(
                              '\$${cart.subtotal.toStringAsFixed(2)}',
                              style: theme.textTheme.titleMedium,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '\$${cart.grandTotal.toStringAsFixed(2)}',
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        CustomButton(
                          text: 'Proceed to Checkout',
                          onPressed: () {
                            context.push('/checkout');
                          },
                          icon: Icons.shopping_bag,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
        loading: () => const LoadingWidget(message: 'Loading cart...'),
        error: (error, stack) => ErrorDisplayWidget(
          message: error.toString(),
          onRetry: () {
            ref.read(simpleGraphQLCartProvider.notifier).refresh();
          },
        ),
      ),
    );
  }
}
