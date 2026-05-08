import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/widgets/product_card.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../core/widgets/error_widget.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../providers/graphql_catalog_provider.dart';
import '../providers/categories_provider.dart';
import '../models/category_model.dart';
import '../../cart/providers/simple_graphql_cart_provider.dart';
import '../../favorites/providers/favorites_provider.dart';

class CatalogPage extends ConsumerStatefulWidget {
  const CatalogPage({super.key});

  @override
  ConsumerState<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends ConsumerState<CatalogPage> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  String? _selectedCategoryUid;
  String? _selectedSubcategoryUid;
  CategoryModel? _selectedCategory;
  CategoryModel? _selectedSubcategory;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.8) {
      ref.read(graphQLProductsProvider.notifier).loadMore();
    }
  }

  void _handleSearch(String value) {
    ref.read(graphQLProductsProvider.notifier).search(value);
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(graphQLProductsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        backgroundColor: theme.colorScheme.primary,
        elevation: 0,
        toolbarHeight: 70,
        title: Text(
          'Products',
          style: theme.textTheme.headlineSmall?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w900,
          ),
        ),
        actions: [
          Builder(builder: (context) {
            final activeFilters =
                ref.watch(graphQLProductsProvider).valueOrNull?.activeFilters ??
                    {};
            final count = activeFilters.values.fold(0, (s, v) => s + v.length);
            return Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.tune, color: Colors.white),
                  onPressed: () => _showFilterSheet(context),
                ),
                if (count > 0)
                  Positioned(
                    right: 6,
                    top: 6,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: Colors.orange,
                        shape: BoxShape.circle,
                      ),
                      child: Text('$count',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w800)),
                    ),
                  ),
              ],
            );
          }),
        ],
      ),
      body: Column(
        children: [
          // Categories Section
          _buildCategoriesSection(),

          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search products...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _handleSearch('');
                        },
                      )
                    : null,
              ),
              onSubmitted: _handleSearch,
            ),
          ),
          Expanded(
            child: productsAsync.when(
              data: (catalogState) {
                final products = catalogState.products;
                if (products.isEmpty) {
                  return EmptyStateWidget(
                    message: _selectedCategoryUid != null
                        ? 'No products in this category'
                        : 'No products found',
                    icon: Icons.inventory_2_outlined,
                    actionText:
                        _selectedCategoryUid != null ? 'Show all' : 'Refresh',
                    onAction: () {
                      if (_selectedCategoryUid != null) {
                        setState(() {
                          _selectedCategoryUid = null;
                          _selectedSubcategoryUid = null;
                          _selectedCategory = null;
                        });
                        ref
                            .read(graphQLProductsProvider.notifier)
                            .filterByCategory([]);
                      } else {
                        ref.read(graphQLProductsProvider.notifier).refresh();
                      }
                    },
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    ref.read(graphQLProductsProvider.notifier).refresh();
                  },
                  child: GridView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: MediaQuery.of(context).size.width < 600
                          ? 0.45 // Mobile
                          : 0.65, // Tablet/Desktop - taller cards
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final product = products[index];
                      final favorites = ref.watch(favoritesProvider);
                      final cartNotifier =
                          ref.read(simpleGraphQLCartProvider.notifier);

                      return ProductCard(
                        product: product,
                        parentContext: context,
                        isFavorite: favorites.any((p) => p.sku == product.sku),
                        onTap: () {
                          context.push('/catalog/product/${product.sku}');
                        },
                        onFavorite: () {
                          ref
                              .read(favoritesProvider.notifier)
                              .toggleFavorite(products[index]);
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
                      );
                    },
                  ),
                );
              },
              loading: () =>
                  const LoadingWidget(message: 'Loading products...'),
              error: (error, stack) => ErrorDisplayWidget(
                message: error.toString(),
                onRetry: () {
                  ref.read(graphQLProductsProvider.notifier).refresh();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<String> _collectAllUids(category) {
    return [
      category.uid,
      ...category.children.expand((c) => _collectAllUids(c))
    ];
  }

  void _onCategoryTap(CategoryModel category) {
    final uid = category.uid;
    final isSelected = _selectedCategoryUid == uid;
    setState(() {
      _selectedCategoryUid = isSelected ? null : uid;
      _selectedCategory = isSelected ? null : category;
      _selectedSubcategoryUid = null;
      _selectedSubcategory = null;
    });
    if (isSelected) {
      ref.read(graphQLProductsProvider.notifier).filterByCategory([]);
    } else {
      ref
          .read(graphQLProductsProvider.notifier)
          .filterByCategory(_collectAllUids(category));
    }
  }

  void _onSubcategoryTap(
      CategoryModel subcategory, CategoryModel parentCategory) {
    final uid = subcategory.uid;
    final isSelected = _selectedSubcategoryUid == uid;
    setState(() {
      _selectedSubcategoryUid = isSelected ? null : uid;
      _selectedSubcategory = isSelected ? null : subcategory;
    });
    if (isSelected) {
      ref
          .read(graphQLProductsProvider.notifier)
          .filterByCategory(_collectAllUids(parentCategory));
    } else {
      ref
          .read(graphQLProductsProvider.notifier)
          .filterByCategory(_collectAllUids(subcategory));
    }
  }

  Widget _buildSubBar({
    required List<CategoryModel> items,
    required String? selectedUid,
    required String allLabel,
    required VoidCallback onAll,
    required void Function(CategoryModel) onItem,
    required double bgOpacity,
  }) {
    final theme = Theme.of(context);
    return Container(
      height: 44,
      color: theme.colorScheme.primaryContainer.withOpacity(bgOpacity),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: items.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          if (index == 0) {
            final isAllSelected = selectedUid == null;
            return Center(
              child: ChoiceChip(
                label: Text(allLabel),
                selected: isAllSelected,
                onSelected: (_) => onAll(),
                selectedColor: theme.colorScheme.primary,
                labelStyle: TextStyle(
                  color: isAllSelected
                      ? Colors.white
                      : theme.colorScheme.onSurface,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          }
          final item = items[index - 1];
          final isSelected = selectedUid == item.uid;
          return Center(
            child: ChoiceChip(
              label: Text(item.name),
              selected: isSelected,
              onSelected: (_) => onItem(item),
              selectedColor: theme.colorScheme.primary,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : theme.colorScheme.onSurface,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCategoriesSection() {
    final categoriesAsync = ref.watch(categoriesProvider);
    final theme = Theme.of(context);

    return categoriesAsync.when(
      data: (categories) {
        if (categories.isEmpty) return const SizedBox.shrink();

        // Use stored selected category directly to avoid lookup issues
        final selectedCategory = _selectedCategory;
        final hasSubcategories =
            selectedCategory != null && selectedCategory.children.isNotEmpty;

        return Column(
          children: [
            // Main category nav bar
            Container(
              height: 50,
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                border: Border(
                  bottom: BorderSide(
                    color: theme.colorScheme.outline.withOpacity(0.2),
                    width: 1,
                  ),
                ),
              ),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 24),
                itemBuilder: (context, index) {
                  final category = categories[index];
                  final isSelected = _selectedCategoryUid == category.uid;
                  return InkWell(
                    onTap: () => _onCategoryTap(category),
                    child: Container(
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: isSelected
                                ? theme.colorScheme.primary
                                : Colors.transparent,
                            width: 2.5,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(
                            category.name,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: isSelected
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: isSelected
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.onSurface,
                            ),
                          ),
                          if (category.children.isNotEmpty)
                            Icon(
                              isSelected
                                  ? Icons.arrow_drop_up
                                  : Icons.arrow_drop_down,
                              size: 20,
                              color: isSelected
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.onSurface
                                      .withOpacity(0.6),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // Level 3 subcategory bar
            if (hasSubcategories)
              _buildSubBar(
                items: selectedCategory.children,
                selectedUid: _selectedSubcategoryUid,
                allLabel: 'All ${selectedCategory.name}',
                onAll: () {
                  setState(() {
                    _selectedSubcategoryUid = null;
                    _selectedSubcategory = null;
                  });
                  ref
                      .read(graphQLProductsProvider.notifier)
                      .filterByCategory(_collectAllUids(selectedCategory));
                },
                onItem: (sub) => _onSubcategoryTap(sub, selectedCategory),
                bgOpacity: 0.15,
              ),

            // Level 4 sub-subcategory bar (e.g. Jackets, Hoodies, Tees, Tanks)
            if (_selectedSubcategory != null &&
                _selectedSubcategory!.children.isNotEmpty)
              _buildSubBar(
                items: _selectedSubcategory!.children,
                selectedUid: null,
                allLabel: 'All ${_selectedSubcategory!.name}',
                onAll: () {
                  ref
                      .read(graphQLProductsProvider.notifier)
                      .filterByCategory(_collectAllUids(_selectedSubcategory!));
                },
                onItem: (sub) {
                  ref
                      .read(graphQLProductsProvider.notifier)
                      .filterByCategory(_collectAllUids(sub));
                },
                bgOpacity: 0.08,
              ),
          ],
        );
      },
      loading: () => Container(
        height: 50,
        padding: const EdgeInsets.all(16),
        child: const Center(
          child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2)),
        ),
      ),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  void _showFilterSheet(BuildContext context) {
    final catalogState = ref.read(graphQLProductsProvider).valueOrNull;
    final aggregations = catalogState?.aggregations ?? [];

    // Skip category_id and price aggregations (handled separately)
    final filtered = aggregations
        .where((a) =>
            a.attributeCode != 'category_id' &&
            a.attributeCode != 'category_uid' &&
            a.attributeCode != 'price')
        .toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final theme = Theme.of(context);
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.4,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            return Column(
              children: [
                // Handle bar
                Container(
                  margin: const EdgeInsets.only(top: 12, bottom: 8),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.outline.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Row(
                    children: [
                      Text('Shopping Options',
                          style: theme.textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800)),
                      const Spacer(),
                      if ((ref
                              .read(graphQLProductsProvider)
                              .valueOrNull
                              ?.activeFilters
                              .isNotEmpty) ??
                          false)
                        TextButton(
                          onPressed: () {
                            ref
                                .read(graphQLProductsProvider.notifier)
                                .clearAttributeFilters();
                            Navigator.pop(context);
                          },
                          child: const Text('Clear all'),
                        ),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Close'),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: filtered.isEmpty
                      ? const Center(
                          child: Text(
                              'No filters available for current selection'))
                      : ListView.builder(
                          controller: scrollController,
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final agg = filtered[index];
                            return _AggregationSectionWidget(aggregation: agg);
                          },
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _AggregationSectionWidget extends ConsumerStatefulWidget {
  final dynamic aggregation;
  const _AggregationSectionWidget({required this.aggregation});

  @override
  ConsumerState<_AggregationSectionWidget> createState() =>
      _AggregationSectionWidgetState();
}

class _AggregationSectionWidgetState
    extends ConsumerState<_AggregationSectionWidget> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    final agg = widget.aggregation;
    final theme = Theme.of(context);
    final activeFilters =
        ref.watch(graphQLProductsProvider).valueOrNull?.activeFilters ?? {};
    final selectedValues =
        activeFilters[agg.attributeCode as String] ?? <String>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => setState(() => _expanded = !_expanded),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Row(
              children: [
                Text(
                  (agg.label as String).toUpperCase(),
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
                if (selectedValues.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(left: 8),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${selectedValues.length}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                const Spacer(),
                Icon(
                  _expanded ? Icons.expand_less : Icons.expand_more,
                  size: 20,
                  color: theme.colorScheme.onSurface.withOpacity(0.6),
                ),
              ],
            ),
          ),
        ),
        if (_expanded)
          Padding(
            padding: const EdgeInsets.only(left: 20, right: 20, bottom: 12),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: (agg.options as List).map<Widget>((opt) {
                final isSelected = selectedValues.contains(opt.value as String);
                return FilterChip(
                  label: Text('${opt.label} (${opt.count})'),
                  selected: isSelected,
                  onSelected: (_) {
                    ref.read(graphQLProductsProvider.notifier).toggleFilter(
                        agg.attributeCode as String, opt.value as String);
                  },
                  selectedColor: theme.colorScheme.primary.withOpacity(0.15),
                  checkmarkColor: theme.colorScheme.primary,
                  side: BorderSide(
                    color: isSelected
                        ? theme.colorScheme.primary
                        : theme.colorScheme.outline.withOpacity(0.4),
                  ),
                  labelStyle: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurface,
                  ),
                );
              }).toList(),
            ),
          ),
        Divider(height: 1, color: theme.colorScheme.outline.withOpacity(0.15)),
      ],
    );
  }
}
