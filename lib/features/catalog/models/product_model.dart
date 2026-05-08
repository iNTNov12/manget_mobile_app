import '../../../core/utils/html_utils.dart';
import 'product_option_model.dart';

class ProductModel {
  final int id;
  final String sku;
  final String name;
  final double price;
  final double? specialPrice;
  final String? image;
  final String? description;
  final String stockStatus;
  final List<String> categories;
  final bool isConfigurable;
  final List<ProductOption> configurableOptions;
  final String? typeId;
  final double? ratingSummary;
  final int? reviewCount;

  ProductModel({
    required this.id,
    required this.sku,
    required this.name,
    required this.price,
    this.specialPrice,
    this.image,
    this.description,
    required this.stockStatus,
    this.categories = const [],
    this.isConfigurable = false,
    this.configurableOptions = const [],
    this.typeId,
    this.ratingSummary,
    this.reviewCount,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    String? imageUrl;
    if (json['media_gallery_entries'] != null &&
        (json['media_gallery_entries'] as List).isNotEmpty) {
      final media = json['media_gallery_entries'][0];
      imageUrl = media['file'];
    } else if (json['custom_attributes'] != null) {
      final attrs = json['custom_attributes'] as List;
      final imageAttr = attrs.firstWhere(
        (attr) => attr['attribute_code'] == 'image',
        orElse: () => null,
      );
      if (imageAttr != null) {
        imageUrl = imageAttr['value'];
      }
    }

    String? desc;
    if (json['custom_attributes'] != null) {
      final attrs = json['custom_attributes'] as List;
      final descAttr = attrs.firstWhere(
        (attr) => attr['attribute_code'] == 'description',
        orElse: () => null,
      );
      if (descAttr != null) {
        final rawDesc = descAttr['value'] as String?;
        desc = rawDesc != null ? HtmlUtils.removeHtmlTags(rawDesc) : null;
      }
    }

    // Handle stock status - default to IN_STOCK if not available
    String stockStatus = 'IN_STOCK';
    if (json['extension_attributes'] != null) {
      final extensionAttrs =
          json['extension_attributes'] as Map<String, dynamic>;
      if (extensionAttrs['stock_item'] != null) {
        final stockItem = extensionAttrs['stock_item'] as Map<String, dynamic>;
        stockStatus =
            stockItem['is_in_stock'] == true ? 'IN_STOCK' : 'OUT_OF_STOCK';
      }
    }

    List<String> categoryIds = [];
    if (json['custom_attributes'] != null) {
      final attrs = json['custom_attributes'] as List;
      final catAttr = attrs.firstWhere(
        (attr) => attr['attribute_code'] == 'category_ids',
        orElse: () => null,
      );
      if (catAttr != null && catAttr['value'] is List) {
        categoryIds =
            (catAttr['value'] as List).map((e) => e.toString()).toList();
      }
    }

    return ProductModel(
      id: json['id'] as int,
      sku: json['sku'] as String,
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      image: imageUrl,
      description: desc,
      stockStatus: stockStatus,
      categories: categoryIds,
      isConfigurable: json['type_id'] == 'configurable',
      typeId: json['type_id'] as String?,
      configurableOptions: _extractConfigurableOptions(json),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sku': sku,
      'name': name,
      'price': price,
      'image': image,
      'description': description,
      'stock_status': stockStatus,
      'categories': categories,
      'is_configurable': isConfigurable,
      'type_id': typeId,
      'configurable_options':
          configurableOptions.map((o) => o.toJson()).toList(),
    };
  }

  factory ProductModel.fromGraphQL(Map<String, dynamic> json) {
    // Extract image URL from GraphQL response with priority order
    String? imageUrl;

    // Try thumbnail first (usually the best quality for product cards)
    if (json['thumbnail'] != null && json['thumbnail']['url'] != null) {
      imageUrl = json['thumbnail']['url'] as String?;
    }
    // Try small_image if thumbnail is not available
    else if (json['small_image'] != null &&
        json['small_image']['url'] != null) {
      imageUrl = json['small_image']['url'] as String?;
    }
    // Try main image as fallback
    else if (json['image'] != null && json['image']['url'] != null) {
      imageUrl = json['image']['url'] as String?;
    }
    // Try media_gallery_entries as last resort
    else if (json['media_gallery_entries'] != null &&
        (json['media_gallery_entries'] as List).isNotEmpty) {
      final media = json['media_gallery_entries'][0];
      if (media['file'] != null) {
        imageUrl = media['file'] as String?;
      }
    }

    // Extract description from GraphQL and remove HTML tags
    String? desc;
    if (json['description'] != null && json['description']['html'] != null) {
      final rawDesc = json['description']['html'] as String?;
      desc = rawDesc != null ? HtmlUtils.removeHtmlTags(rawDesc) : null;
    }

    // Extract price from GraphQL structure
    double price = 0.0;
    if (json['price'] != null &&
        json['price']['regularPrice'] != null &&
        json['price']['regularPrice']['amount'] != null) {
      price =
          (json['price']['regularPrice']['amount']['value'] as num).toDouble();
    }

    // Extract special price (sale price)
    double? specialPrice;
    if (json['special_price'] != null) {
      specialPrice = (json['special_price'] as num).toDouble();
    }

    // Extract rating and reviews
    double? ratingSummary;
    if (json['rating_summary'] != null) {
      ratingSummary = (json['rating_summary'] as num).toDouble();
    }

    int? reviewCount;
    if (json['review_count'] != null) {
      reviewCount = (json['review_count'] as num).toInt();
    }

    // Extract categories
    List<String> categoryIds = [];
    if (json['categories'] != null) {
      final categories = json['categories'] as List;
      categoryIds = categories
          .map((cat) => cat['id']?.toString() ?? '')
          .where((id) => id.isNotEmpty)
          .toList();
    }

    // Validate required fields
    final id = json['id'];
    if (id == null) throw 'Missing required field: id';

    final skuValue = json['sku'];
    if (skuValue == null) throw 'Missing required field: sku';

    final nameValue = json['name'];
    if (nameValue == null) throw 'Missing required field: name';

    return ProductModel(
      id: id is int ? id : int.tryParse(id.toString()) ?? 0,
      sku: skuValue.toString(),
      name: nameValue.toString(),
      price: price,
      specialPrice: specialPrice,
      image: imageUrl,
      description: desc,
      stockStatus: json['stock_status']?.toString() ?? 'IN_STOCK',
      categories: categoryIds,
      isConfigurable: json['__typename'] == 'ConfigurableProduct' ||
          json['type_id'] == 'configurable',
      typeId: json['type_id']?.toString(),
      configurableOptions: _extractConfigurableOptionsFromGraphQL(json),
      ratingSummary: ratingSummary,
      reviewCount: reviewCount,
    );
  }

  // Helper method to extract configurable options from REST response
  static List<ProductOption> _extractConfigurableOptions(
      Map<String, dynamic> json) {
    final options = <ProductOption>[];

    if (json['extension_attributes'] != null) {
      final extAttrs = json['extension_attributes'] as Map<String, dynamic>;
      if (extAttrs['configurable_product_options'] != null) {
        final configOptions = extAttrs['configurable_product_options'] as List;
        for (final option in configOptions) {
          options.add(ProductOption.fromJson(option));
        }
      }
    }

    return options;
  }

  // Helper method to extract configurable options from GraphQL response
  static List<ProductOption> _extractConfigurableOptionsFromGraphQL(
      Map<String, dynamic> json) {
    final options = <ProductOption>[];

    if (json['configurable_options'] != null) {
      final configOptions = json['configurable_options'] as List;
      for (final option in configOptions) {
        options.add(ProductOption.fromJson(option));
      }
    }

    return options;
  }
}
