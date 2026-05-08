import 'package:flutter/material.dart';
import '../../features/catalog/models/product_model.dart';
import '../../features/catalog/models/product_option_model.dart';
import '../../features/catalog/models/product_variant_model.dart';
import '../../core/graphql/graphql_client.dart';
import '../../core/graphql/queries/product_queries.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProductOptionsBottomSheet extends StatefulWidget {
  final ProductModel product;
  final Function(
          String sku, int qty, List<Map<String, dynamic>>? selectedOptions)
      onAddToCart;

  const ProductOptionsBottomSheet({
    super.key,
    required this.product,
    required this.onAddToCart,
  });

  @override
  State<ProductOptionsBottomSheet> createState() =>
      _ProductOptionsBottomSheetState();
}

class _ProductOptionsBottomSheetState extends State<ProductOptionsBottomSheet> {
  final SelectedOptions _selectedOptions = SelectedOptions();
  int _quantity = 1;
  List<ProductVariant> _variants = [];
  bool _isLoadingVariants = false;
  String? _currentImageUrl;

  @override
  void initState() {
    super.initState();
    _currentImageUrl = widget.product.image;
    if (widget.product.isConfigurable) {
      _fetchVariants();
    }
  }

  Future<void> _fetchVariants() async {
    setState(() {
      _isLoadingVariants = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final client = GraphQLClient(prefs);

      final data = await client.query(
        ProductQueries.getConfigurableProductVariants,
        variables: {'sku': widget.product.sku},
      );

      final products = data['products']['items'] as List;
      if (products.isNotEmpty) {
        final configurableProduct = products.first;
        final variantsData = configurableProduct['variants'] as List? ?? [];

        setState(() {
          _variants = variantsData
              .map((v) => ProductVariant.fromGraphQL(v))
              .where((v) => v.sku.isNotEmpty)
              .toList();
        });
      }
    } catch (e) {
    } finally {
      setState(() {
        _isLoadingVariants = false;
      });
    }
  }

  void _updateImageForSelectedOptions() {
    // Find the selected color option UID
    String? selectedColorUid;

    for (final option in widget.product.configurableOptions) {
      if (option.label.toLowerCase().contains('color') ||
          option.label.toLowerCase().contains('colour')) {
        selectedColorUid = _selectedOptions.getOption(option.id);
        break;
      }
    }

    if (selectedColorUid != null && _variants.isNotEmpty) {
      // Find variant that matches the selected color
      for (final variant in _variants) {
        if (variant.matchesColorOption(selectedColorUid)) {
          setState(() {
            _currentImageUrl = variant.displayImageUrl ?? widget.product.image;
          });
          return;
        }
      }
    }

    // Fall back to parent product image
    setState(() {
      _currentImageUrl = widget.product.image;
    });
  }

  bool get _canAddToCart {
    if (!widget.product.isConfigurable) return true;
    return _selectedOptions.isComplete(widget.product.configurableOptions);
  }

  void _onOptionSelected(String optionId, String valueId) {
    setState(() {
      _selectedOptions.setOption(optionId, valueId);
    });
    _updateImageForSelectedOptions();
  }

  void _incrementQuantity() {
    setState(() {
      _quantity++;
    });
  }

  void _decrementQuantity() {
    if (_quantity > 1) {
      setState(() {
        _quantity--;
      });
    }
  }

  void _showImageZoom(BuildContext context, String imageUrl) {
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.zero,
          child: Stack(
            children: [
              // Zoomable image
              Center(
                child: InteractiveViewer(
                  minScale: 0.5,
                  maxScale: 4.0,
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.image_not_supported,
                        color: Colors.white,
                        size: 64),
                  ),
                ),
              ),
              // Close button
              Positioned(
                top: 40,
                right: 20,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white, size: 32),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // AppBar with back button for full screen
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 16, 8, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        'Select Options',
                        style: theme.textTheme.titleLarge,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48), // Balance the back button
                ],
              ),
            ),
          ),

          // Scrollable content
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header with product info
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        // Product image - larger for full screen
                        GestureDetector(
                          onTap: () {
                            if (_currentImageUrl != null) {
                              _showImageZoom(context, _currentImageUrl!);
                            }
                          },
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              width: 150,
                              height: 150,
                              color: theme.colorScheme.surfaceVariant,
                              child: Stack(
                                children: [
                                  _isLoadingVariants
                                      ? const Center(
                                          child: CircularProgressIndicator(
                                              strokeWidth: 2))
                                      : _currentImageUrl != null
                                          ? Image.network(
                                              _currentImageUrl!,
                                              fit: BoxFit.cover,
                                              errorBuilder: (context, error,
                                                      stackTrace) =>
                                                  const Icon(Icons
                                                      .image_not_supported),
                                            )
                                          : const Icon(
                                              Icons.image_not_supported),
                                  // Zoom indicator
                                  if (_currentImageUrl != null)
                                    Positioned(
                                      bottom: 4,
                                      left: 4,
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withOpacity(0.6),
                                          borderRadius:
                                              BorderRadius.circular(4),
                                        ),
                                        child: const Icon(
                                          Icons.zoom_in,
                                          color: Colors.white,
                                          size: 16,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),

                        // Product name and price
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.product.name,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '\$${widget.product.price.toStringAsFixed(2)}',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Divider(height: 1),

                  // Options Section
                  if (widget.product.isConfigurable &&
                      widget.product.configurableOptions.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final option
                              in widget.product.configurableOptions)
                            _buildOptionSelector(option, theme),

                          // Product Description
                          if (widget.product.description != null &&
                              widget.product.description!.isNotEmpty) ...[
                            const SizedBox(height: 20),
                            const Divider(height: 1),
                            const SizedBox(height: 16),
                            Text(
                              'Description',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              widget.product.description!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurface
                                    .withOpacity(0.8),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                  // Quantity Selector
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 16),
                    child: Row(
                      children: [
                        Text(
                          'Quantity',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceVariant
                                .withOpacity(0.5),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              IconButton(
                                onPressed: _decrementQuantity,
                                icon: const Icon(Icons.remove),
                                iconSize: 20,
                              ),
                              Text(
                                '$_quantity',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              IconButton(
                                onPressed: _incrementQuantity,
                                icon: const Icon(Icons.add),
                                iconSize: 20,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Add to Cart Button
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _canAddToCart
                            ? () {
                                // Format selected options for GraphQL
                                final List<Map<String, dynamic>>
                                    selectedOptions = [];
                                for (final option
                                    in widget.product.configurableOptions) {
                                  final valueId =
                                      _selectedOptions.getOption(option.id);
                                  if (valueId != null) {
                                    selectedOptions.add({
                                      'id': option.id,
                                      'value': valueId,
                                    });
                                  }
                                }

                                widget.onAddToCart(
                                    widget.product.sku,
                                    _quantity,
                                    selectedOptions.isNotEmpty
                                        ? selectedOptions
                                        : null);
                                Navigator.pop(context);
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.colorScheme.primary,
                          foregroundColor: theme.colorScheme.onPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          _canAddToCart
                              ? 'Add to Cart - \$${(widget.product.price * _quantity).toStringAsFixed(2)}'
                              : 'Select Options',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Safe area padding
          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }

  Widget _buildOptionSelector(ProductOption option, ThemeData theme) {
    final selectedValueId = _selectedOptions.getOption(option.id);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          option.label,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: option.values.map((value) {
            final isSelected = selectedValueId == value.id;
            final isColorOption =
                option.label.toLowerCase().contains('color') ||
                    option.label.toLowerCase().contains('colour');

            if (isColorOption && value.colorHex != null) {
              return _buildColorOption(value, isSelected, theme);
            }

            return ChoiceChip(
              label: Text(value.label),
              selected: isSelected,
              onSelected: value.inStock
                  ? (selected) {
                      if (selected) {
                        _onOptionSelected(option.id, value.id);
                      }
                    }
                  : null,
              selectedColor: theme.colorScheme.primary,
              labelStyle: TextStyle(
                color: isSelected
                    ? theme.colorScheme.onPrimary
                    : value.inStock
                        ? theme.colorScheme.onSurface
                        : theme.colorScheme.onSurfaceVariant,
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildColorOption(
      ProductOptionValue value, bool isSelected, ThemeData theme) {
    return GestureDetector(
      onTap: value.inStock
          ? () => _onOptionSelected(
                widget.product.configurableOptions
                    .firstWhere((o) => o.values.contains(value))
                    .id,
                value.id,
              )
          : null,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: _parseColor(value.colorHex!),
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected
                ? theme.colorScheme.primary
                : theme.colorScheme.outline.withOpacity(0.3),
            width: isSelected ? 3 : 1,
          ),
        ),
        child: isSelected
            ? Icon(
                Icons.check,
                color: _isLightColor(_parseColor(value.colorHex!))
                    ? Colors.black
                    : Colors.white,
                size: 20,
              )
            : null,
      ),
    );
  }

  Color _parseColor(String hexColor) {
    final hex = hexColor.replaceAll('#', '');
    return Color(int.parse('FF$hex', radix: 16));
  }

  bool _isLightColor(Color color) {
    final luminance =
        (0.299 * color.red + 0.587 * color.green + 0.114 * color.blue) / 255;
    return luminance > 0.5;
  }
}
