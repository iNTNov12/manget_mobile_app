class OrderModel {
  final int id;
  final String incrementId;
  final String status;
  final double grandTotal;
  final String createdAt;
  final List<OrderItemModel> items;

  OrderModel({
    required this.id,
    required this.incrementId,
    required this.status,
    required this.grandTotal,
    required this.createdAt,
    required this.items,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    List<OrderItemModel> itemsList = [];
    if (json['items'] != null) {
      itemsList = (json['items'] as List)
          .map((item) => OrderItemModel.fromJson(item))
          .toList();
    }

    return OrderModel(
      id: json['entity_id'] as int,
      incrementId: json['increment_id'] as String,
      status: json['status'] as String,
      grandTotal: (json['grand_total'] as num).toDouble(),
      createdAt: json['created_at'] as String,
      items: itemsList,
    );
  }

  factory OrderModel.fromGraphQL(Map<String, dynamic> json) {
    List<OrderItemModel> itemsList = [];
    if (json['items'] != null) {
      itemsList = (json['items'] as List)
          .map((item) => OrderItemModel.fromGraphQL(item))
          .toList();
    }

    // Extract grand total from GraphQL structure
    double grandTotal = 0.0;
    if (json['grand_total'] != null) {
      // grand_total is now a Float directly, not an object
      grandTotal = (json['grand_total'] as num).toDouble();
    } else if (json['total'] != null && json['total']['grand_total'] != null) {
      grandTotal = (json['total']['grand_total']['value'] as num).toDouble();
    }

    return OrderModel(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      incrementId: json['order_number'] as String? ?? '',
      status: json['status'] as String? ?? 'pending',
      grandTotal: grandTotal,
      createdAt: json['created_at'] as String? ?? '',
      items: itemsList,
    );
  }

  String get formattedDate {
    try {
      final date = DateTime.parse(createdAt);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return createdAt;
    }
  }
}

class OrderItemModel {
  final String sku;
  final String name;
  final double price;
  final int qtyOrdered;
  final String? imageUrl;
  final String? urlKey;

  OrderItemModel({
    required this.sku,
    required this.name,
    required this.price,
    required this.qtyOrdered,
    this.imageUrl,
    this.urlKey,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      sku: json['sku'] as String,
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      qtyOrdered: (json['qty_ordered'] as num).toInt(),
      imageUrl: json['image_url'] as String?,
    );
  }

  factory OrderItemModel.fromGraphQL(Map<String, dynamic> json) {
    double price = 0.0;
    if (json['product_sale_price'] != null &&
        json['product_sale_price']['value'] != null) {
      price = (json['product_sale_price']['value'] as num).toDouble();
    }

    // Get urlKey for fetching product image later
    final urlKey = json['product_url_key'] as String?;

    return OrderItemModel(
      sku: json['product_sku'] as String? ?? '',
      name: json['product_name'] as String? ?? '',
      price: price,
      qtyOrdered: (json['quantity_ordered'] as num?)?.toInt() ?? 0,
      imageUrl: null, // Will be fetched separately using urlKey
      urlKey: urlKey,
    );
  }
}
