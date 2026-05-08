import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/graphql/graphql_client.dart';
import '../repositories/graphql_cart_repository.dart';
import '../models/cart_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Simple GraphQL Cart Provider
final simpleGraphQLCartProvider =
    StateNotifierProvider<SimpleGraphQLCartNotifier, AsyncValue<CartModel>>(
        (ref) {
  return SimpleGraphQLCartNotifier();
});

class SimpleGraphQLCartNotifier extends StateNotifier<AsyncValue<CartModel>> {
  late GraphQLClient _client;
  late GraphQLCartRepository _repository;
  String? _cartId;

  SimpleGraphQLCartNotifier() : super(const AsyncValue.loading()) {
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _client = GraphQLClient(prefs);
      _repository = GraphQLCartRepository(_client);

      // Try to get existing cart ID from storage
      _cartId = prefs.getString('cart_id');

      if (_cartId != null) {
        await _loadCart();
      } else {
        await _createCart();
      }
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> _loadCart() async {
    if (_cartId == null) return;

    try {
      final cart = await _repository.getCart(_cartId!);
      state = AsyncValue.data(cart);
    } catch (e) {
      // If cart doesn't exist, create a new one
      await _createCart();
    }
  }

  Future<void> _createCart() async {
    try {
      _cartId = await _repository.createEmptyCart();

      // Save cart ID to storage
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('cart_id', _cartId!);

      // Create empty cart
      final cart = CartModel(
        id: int.tryParse(_cartId!) ?? 0,
        items: [],
        subtotal: 0.0,
        grandTotal: 0.0,
        itemsCount: 0,
      );
      state = AsyncValue.data(cart);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> addToCart(String sku, int qty,
      {List<Map<String, dynamic>>? selectedOptions}) async {
    if (_cartId == null) return;

    try {
      final updatedCart = await _repository.addToCart(_cartId!, sku, qty,
          selectedOptions: selectedOptions);
      state = AsyncValue.data(updatedCart);
    } catch (e) {
      // If it's an authentication error, provide a more user-friendly message
      if (e.toString().contains('401') ||
          e.toString().contains('unauthorized')) {
        throw 'Please login to add items to cart';
      }
      throw e.toString();
    }
  }

  Future<void> updateQuantity(int itemId, int qty) async {
    if (_cartId == null) return;

    try {
      final updatedCart =
          await _repository.updateCartItem(_cartId!, itemId, qty);
      state = AsyncValue.data(updatedCart);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> removeItem(int itemId) async {
    if (_cartId == null) return;

    try {
      final updatedCart = await _repository.removeFromCart(_cartId!, itemId);
      state = AsyncValue.data(updatedCart);
    } catch (e) {
      rethrow;
    }
  }

  Future<String> checkout() async {
    if (_cartId == null) throw 'No cart found';

    try {
      // Set default shipping address (using US as default country)
      await _repository.setShippingAddress(
        cartId: _cartId!,
        firstname: 'John',
        lastname: 'Doe',
        street: '123 Main Street',
        city: 'Los Angeles',
        regionId: 12, // California
        postcode: '90001',
        countryCode: 'US',
        telephone: '555-1234',
      );

      // Set billing address (same as shipping)
      await _repository.setBillingAddress(
        cartId: _cartId!,
        firstname: 'John',
        lastname: 'Doe',
        street: '123 Main Street',
        city: 'Los Angeles',
        regionId: 12, // California
        postcode: '90001',
        countryCode: 'US',
        telephone: '555-1234',
      );

      // Set shipping method (flatrate is common default)
      await _repository.setShippingMethod(
        cartId: _cartId!,
        carrierCode: 'flatrate',
        methodCode: 'flatrate',
      );

      // Place the order
      final orderId = await _repository.placeOrder(_cartId!);

      // Clear cart after successful checkout
      await _createCart();

      return orderId;
    } catch (e) {
      rethrow;
    }
  }

  Future<String> checkoutWithAddress({
    required String firstname,
    required String lastname,
    required String street,
    required String city,
    required int regionId,
    required String postcode,
    required String countryCode,
    required String telephone,
    required String paymentMethod,
    bool sameAsShipping = true,
  }) async {
    if (_cartId == null) throw 'No cart found';

    try {
      // Set shipping address
      await _repository.setShippingAddress(
        cartId: _cartId!,
        firstname: firstname,
        lastname: lastname,
        street: street,
        city: city,
        regionId: regionId,
        postcode: postcode,
        countryCode: countryCode,
        telephone: telephone,
      );

      // Set billing address
      await _repository.setBillingAddress(
        cartId: _cartId!,
        firstname: firstname,
        lastname: lastname,
        street: street,
        city: city,
        regionId: regionId,
        postcode: postcode,
        countryCode: countryCode,
        telephone: telephone,
      );

      // Set shipping method (flatrate is common default)
      await _repository.setShippingMethod(
        cartId: _cartId!,
        carrierCode: 'flatrate',
        methodCode: 'flatrate',
      );

      // Set payment method
      await _repository.setPaymentMethod(
        cartId: _cartId!,
        paymentCode: paymentMethod,
      );

      // Place the order
      final orderId = await _repository.placeOrder(_cartId!);

      // Clear cart after successful checkout
      await _createCart();

      return orderId;
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Map<String, String>>> getAvailablePaymentMethods() async {
    if (_cartId == null) return [];
    try {
      return await _repository.getAvailablePaymentMethods(_cartId!);
    } catch (e) {
      return [];
    }
  }

  void refresh() {
    if (_cartId != null) {
      _loadCart();
    } else {
      _createCart();
    }
  }
}
