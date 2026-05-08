class CartItemModel {
  final int itemId;
  final String sku;
  final String name;
  final double price;
  final int qty;
  final String? image;

  CartItemModel({
    required this.itemId,
    required this.sku,
    required this.name,
    required this.price,
    required this.qty,
    this.image,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    String? imageUrl;
    if (json['extension_attributes'] != null) {
      final ext = json['extension_attributes'];
      if (ext['image_url'] != null) {
        imageUrl = ext['image_url'];
      }
    }

    return CartItemModel(
      itemId: json['item_id'] as int,
      sku: json['sku'] as String,
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      qty: (json['qty'] as num).toInt(),
      image: imageUrl,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'item_id': itemId,
      'sku': sku,
      'name': name,
      'price': price,
      'qty': qty,
      'image': image,
    };
  }

  double get total => price * qty;

  factory CartItemModel.fromGraphQL(Map<String, dynamic> json) {
    // Extract image URL from GraphQL product data
    String? imageUrl;
    if (json['product'] != null) {
      final product = json['product'];

      // Try thumbnail first
      if (product['thumbnail'] != null && product['thumbnail']['url'] != null) {
        imageUrl = product['thumbnail']['url'] as String?;
      }
      // Try small_image
      else if (product['small_image'] != null &&
          product['small_image']['url'] != null) {
        imageUrl = product['small_image']['url'] as String?;
      }
      // Try media_gallery_entries
      else if (product['media_gallery_entries'] != null &&
          (product['media_gallery_entries'] as List).isNotEmpty) {
        final media = product['media_gallery_entries'][0];
        if (media['file'] != null) {
          imageUrl = media['file'] as String?;
        }
      }
    }

    // Extract price from GraphQL structure
    double price = 0.0;
    if (json['product'] != null &&
        json['product']['price'] != null &&
        json['product']['price']['regularPrice'] != null &&
        json['product']['price']['regularPrice']['amount'] != null) {
      price =
          (json['product']['price']['regularPrice']['amount']['value'] as num)
              .toDouble();
    }

    return CartItemModel(
      itemId: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      sku: json['product']?['sku'] as String? ?? '',
      name: json['product']?['name'] as String? ?? '',
      price: price,
      qty: (json['quantity'] as num).toInt(),
      image: imageUrl,
    );
  }
}
