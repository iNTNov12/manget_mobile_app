import '../../../core/network/dio_client.dart';
import '../../../core/constants/api_constants.dart';
import '../models/cart_model.dart';

class CartRepository {
  final DioClient _dioClient;

  CartRepository(this._dioClient);

  Future<CartModel> getCart() async {
    try {
      final response = await _dioClient.get(ApiConstants.getCart);
      return CartModel.fromJson(response.data);
    } catch (e) {
      throw e.toString();
    }
  }

  Future<CartModel> createCart() async {
    try {
      final response = await _dioClient.post(ApiConstants.createCart);
      final cartId = response.data;
      return CartModel(
        id: cartId,
        items: [],
        subtotal: 0,
        grandTotal: 0,
        itemsCount: 0,
      );
    } catch (e) {
      throw e.toString();
    }
  }

  Future<CartModel> addToCart(String sku, int qty) async {
    try {
      await _dioClient.post(
        ApiConstants.cartItems,
        data: {
          'cartItem': {
            'sku': sku,
            'qty': qty,
            'quote_id': 'mine',
          }
        },
      );

      // Return updated cart after adding item
      return await getCart();
    } catch (e) {
      throw e.toString();
    }
  }

  Future<void> updateCartItem(int itemId, int qty) async {
    try {
      await _dioClient.put(
        '${ApiConstants.cartItems}/$itemId',
        data: {
          'cartItem': {
            'item_id': itemId,
            'qty': qty,
            'quote_id': 'mine',
          }
        },
      );
    } catch (e) {
      throw e.toString();
    }
  }

  Future<void> removeFromCart(int itemId) async {
    try {
      await _dioClient.delete('${ApiConstants.cartItems}/$itemId');
    } catch (e) {
      throw e.toString();
    }
  }

  Future<String> placeOrder() async {
    try {
      final response = await _dioClient.put(ApiConstants.placeOrder);
      return response.data.toString();
    } catch (e) {
      throw e.toString();
    }
  }
}
