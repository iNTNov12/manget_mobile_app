import 'cart_item_model.dart';

class CartModel {
  final int id;
  final List<CartItemModel> items;
  final double subtotal;
  final double grandTotal;
  final int itemsCount;

  CartModel({
    required this.id,
    required this.items,
    required this.subtotal,
    required this.grandTotal,
    required this.itemsCount,
  });

  factory CartModel.fromJson(Map<String, dynamic> json) {
    List<CartItemModel> itemsList = [];
    if (json['items'] != null) {
      itemsList = (json['items'] as List)
          .map((item) => CartItemModel.fromJson(item))
          .toList();
    }

    // Calculate totals from items if API doesn't return them
    final calculatedSubtotal =
        itemsList.fold<double>(0.0, (sum, item) => sum + item.total);
    final calculatedItemsCount =
        itemsList.fold<int>(0, (sum, item) => sum + item.qty);

    return CartModel(
      id: json['id'] as int,
      items: itemsList,
      subtotal: (json['subtotal'] ?? calculatedSubtotal).toDouble(),
      grandTotal: (json['grand_total'] ?? calculatedSubtotal).toDouble(),
      itemsCount: json['items_count'] ?? calculatedItemsCount,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'items': items.map((item) => item.toJson()).toList(),
      'subtotal': subtotal,
      'grand_total': grandTotal,
      'items_count': itemsCount,
    };
  }

  bool get isEmpty => items.isEmpty;

  factory CartModel.fromGraphQL(Map<String, dynamic> json, String cartId) {
    List<CartItemModel> itemsList = [];
    if (json['items'] != null) {
      itemsList = (json['items'] as List)
          .map((item) => CartItemModel.fromGraphQL(item))
          .toList();
    }

    // Extract totals from GraphQL response
    double subtotal = 0.0;
    double grandTotal = 0.0;
    int itemsCount = 0;

    if (json['prices'] != null) {
      final prices = json['prices'];
      if (prices['subtotal_excluding_tax'] != null) {
        subtotal =
            (prices['subtotal_excluding_tax']['value'] as num).toDouble();
      }
      if (prices['grand_total'] != null) {
        grandTotal = (prices['grand_total']['value'] as num).toDouble();
      }
    }

    if (json['total_quantity'] != null) {
      itemsCount = (json['total_quantity'] as num).toInt();
    } else {
      // Calculate from items if total_quantity is not available
      itemsCount = itemsList.fold<int>(0, (sum, item) => sum + item.qty);
    }

    return CartModel(
      id: int.tryParse(cartId) ?? 0,
      items: itemsList,
      subtotal: subtotal,
      grandTotal: grandTotal,
      itemsCount: itemsCount,
    );
  }

  @override
  String toString() {
    return 'CartModel(id: $id, itemsCount: $itemsCount, subtotal: $subtotal, grandTotal: $grandTotal, items: ${items.length})';
  }
}
