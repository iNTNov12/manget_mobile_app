class ProductVariant {
  final String sku;
  final String name;
  final String? thumbnailUrl;
  final String? smallImageUrl;
  final String? imageUrl;
  final List<Map<String, dynamic>> attributes;

  ProductVariant({
    required this.sku,
    required this.name,
    this.thumbnailUrl,
    this.smallImageUrl,
    this.imageUrl,
    required this.attributes,
  });

  factory ProductVariant.fromGraphQL(Map<String, dynamic> json) {
    final product = json['product'] as Map<String, dynamic>?;
    if (product == null) {
      return ProductVariant(
        sku: '',
        name: '',
        attributes: [],
      );
    }

    // Extract image URL with priority order
    String? imageUrl;
    if (product['thumbnail'] != null && product['thumbnail']['url'] != null) {
      imageUrl = product['thumbnail']['url'] as String?;
    } else if (product['small_image'] != null &&
        product['small_image']['url'] != null) {
      imageUrl = product['small_image']['url'] as String?;
    } else if (product['image'] != null && product['image']['url'] != null) {
      imageUrl = product['image']['url'] as String?;
    } else if (product['media_gallery_entries'] != null &&
        (product['media_gallery_entries'] as List).isNotEmpty) {
      final media = (product['media_gallery_entries'] as List).first;
      if (media['file'] != null) {
        imageUrl = media['file'] as String?;
      }
    }

    // Extract attributes
    final attributes = <Map<String, dynamic>>[];
    if (json['attributes'] != null) {
      final attrs = json['attributes'] as List;
      for (final attr in attrs) {
        if (attr is Map<String, dynamic>) {
          attributes.add(attr);
        }
      }
    }

    return ProductVariant(
      sku: product['sku']?.toString() ?? '',
      name: product['name']?.toString() ?? '',
      thumbnailUrl: product['thumbnail']?['url']?.toString(),
      smallImageUrl: product['small_image']?['url']?.toString(),
      imageUrl: imageUrl,
      attributes: attributes,
    );
  }

  // Get image URL with fallback priority
  String? get displayImageUrl => thumbnailUrl ?? smallImageUrl ?? imageUrl;

  // Check if this variant matches the selected color option
  bool matchesColorOption(String colorOptionUid) {
    for (final attr in attributes) {
      final uid = attr['uid']?.toString();
      if (uid == colorOptionUid) {
        return true;
      }
    }
    return false;
  }
}
