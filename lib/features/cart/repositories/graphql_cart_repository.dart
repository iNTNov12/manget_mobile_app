import '../../../core/graphql/graphql_client.dart';
import '../../../core/graphql/mutations/cart_mutations.dart';
import '../../../core/graphql/queries/product_queries.dart';
import '../models/cart_model.dart';

class GraphQLCartRepository {
  final GraphQLClient _client;

  GraphQLCartRepository(this._client);

  Future<CartModel> getCart(String cartId) async {
    try {
      final data = await _client.query(
        CartMutations.getCart,
        variables: {'cartId': cartId},
      );

      final cartData = data['cart'];
      if (cartData == null) {
        return CartModel(
          id: int.tryParse(cartId) ?? 0,
          items: [],
          subtotal: 0.0,
          grandTotal: 0.0,
          itemsCount: 0,
        );
      }

      return CartModel.fromGraphQL(cartData, cartId);
    } catch (e) {
      throw 'Failed to load cart: $e';
    }
  }

  Future<String> createEmptyCart() async {
    try {
      final data = await _client.mutate(CartMutations.createEmptyCart);
      return data['createEmptyCart'] as String;
    } catch (e) {
      throw 'Failed to create cart: $e';
    }
  }

  // Find child product SKU based on selected options
  String? _findChildSku(
      List<dynamic> variants, List<Map<String, dynamic>> selectedOptions) {
    for (final variant in variants) {
      final attributes = (variant['attributes'] as List?) ?? [];
      bool matches = true;

      // Check if this variant matches all selected options
      for (final option in selectedOptions) {
        final optionValue = option['value']?.toString() ?? '';

        // Check if any attribute in variant matches this option value
        bool optionMatched = false;
        for (final attr in attributes) {
          final attrMap = attr as Map<String, dynamic>?;
          if (attrMap == null) continue;

          final attrUid = attrMap['uid']?.toString();
          if (attrUid == optionValue) {
            optionMatched = true;
            break;
          }
        }

        if (!optionMatched) {
          matches = false;
          break;
        }
      }

      if (matches) {
        final product = variant['product'] as Map<String, dynamic>?;
        if (product != null) {
          return product['sku']?.toString();
        }
      }
    }
    return null;
  }

  Future<CartModel> addToCart(String cartId, String sku, int quantity,
      {List<Map<String, dynamic>>? selectedOptions}) async {
    try {
      // If options are provided, we need to find the child product SKU
      if (selectedOptions != null && selectedOptions.isNotEmpty) {
        // Query the configurable product to get variants
        final productData = await _client.query(
          ProductQueries.getConfigurableProductVariants,
          variables: {'sku': sku},
        );

        final products = productData['products']['items'] as List;
        if (products.isEmpty) {
          throw 'Product not found';
        }

        final configurableProduct = products.first;
        final variants = configurableProduct['variants'] as List;

        // Find matching variant
        String? childSku = _findChildSku(variants, selectedOptions);

        if (childSku == null) {
          throw 'Could not find matching product variant for selected options';
        }

        // Add the child simple product to cart
        final data = await _client.mutate(
          CartMutations.addSimpleProductToCart,
          variables: {
            'cartId': cartId,
            'sku': childSku,
            'quantity': quantity.toDouble(),
          },
        );
        final cartData = data['addSimpleProductsToCart']['cart'];
        return CartModel.fromGraphQL(cartData, cartId);
      } else {
        // Use simple product mutation for non-configurable products
        final data = await _client.mutate(
          CartMutations.addSimpleProductToCart,
          variables: {
            'cartId': cartId,
            'sku': sku,
            'quantity': quantity.toDouble(),
          },
        );
        final cartData = data['addSimpleProductsToCart']['cart'];
        return CartModel.fromGraphQL(cartData, cartId);
      }
    } catch (e) {
      throw 'Failed to add item to cart: $e';
    }
  }

  Future<List<Map<String, String>>> getAvailablePaymentMethods(
      String cartId) async {
    try {
      final data = await _client.query(
        CartMutations.getAvailablePaymentMethods,
        variables: {'cartId': cartId},
      );
      final methods = data['cart']['available_payment_methods'] as List? ?? [];
      return methods
          .map((m) =>
              {'code': m['code'] as String, 'title': m['title'] as String})
          .toList();
    } catch (e) {
      throw 'Failed to load payment methods: $e';
    }
  }

  Future<CartModel> updateCartItem(
      String cartId, int itemId, int quantity) async {
    try {
      final data = await _client.mutate(
        CartMutations.updateCartItems,
        variables: {
          'cartId': cartId,
          'itemId': itemId,
          'quantity': quantity.toDouble(),
        },
      );

      final cartData = data['updateCartItems']['cart'];
      return CartModel.fromGraphQL(cartData, cartId);
    } catch (e) {
      throw 'Failed to update cart item: $e';
    }
  }

  Future<CartModel> removeFromCart(String cartId, int itemId) async {
    try {
      final data = await _client.mutate(
        CartMutations.removeItemFromCart,
        variables: {
          'cartId': cartId,
          'itemId': itemId,
        },
      );

      final cartData = data['removeItemFromCart']['cart'];
      return CartModel.fromGraphQL(cartData, cartId);
    } catch (e) {
      throw 'Failed to remove item from cart: $e';
    }
  }

  Future<void> setShippingAddress({
    required String cartId,
    required String firstname,
    required String lastname,
    required String street,
    required String city,
    required int regionId,
    required String postcode,
    required String countryCode,
    required String telephone,
  }) async {
    try {
      await _client.mutate(
        CartMutations.setShippingAddress,
        variables: {
          'cartId': cartId,
          'firstname': firstname,
          'lastname': lastname,
          'street': street,
          'city': city,
          'regionId': regionId,
          'postcode': postcode,
          'countryCode': countryCode,
          'telephone': telephone,
        },
      );
    } catch (e) {
      throw 'Failed to set shipping address: $e';
    }
  }

  Future<void> setBillingAddress({
    required String cartId,
    required String firstname,
    required String lastname,
    required String street,
    required String city,
    required int regionId,
    required String postcode,
    required String countryCode,
    required String telephone,
  }) async {
    try {
      await _client.mutate(
        CartMutations.setBillingAddress,
        variables: {
          'cartId': cartId,
          'firstname': firstname,
          'lastname': lastname,
          'street': street,
          'city': city,
          'regionId': regionId,
          'postcode': postcode,
          'countryCode': countryCode,
          'telephone': telephone,
        },
      );
    } catch (e) {
      throw 'Failed to set billing address: $e';
    }
  }

  Future<void> setShippingMethod({
    required String cartId,
    required String carrierCode,
    required String methodCode,
  }) async {
    try {
      await _client.mutate(
        CartMutations.setShippingMethod,
        variables: {
          'cartId': cartId,
          'carrierCode': carrierCode,
          'methodCode': methodCode,
        },
      );
    } catch (e) {
      throw 'Failed to set shipping method: $e';
    }
  }

  Future<void> setPaymentMethod({
    required String cartId,
    required String paymentCode,
  }) async {
    try {
      await _client.mutate(
        CartMutations.setPaymentMethod,
        variables: {
          'cartId': cartId,
          'paymentCode': paymentCode,
        },
      );
    } catch (e) {
      throw 'Failed to set payment method: $e';
    }
  }

  Future<String> placeOrder(String cartId) async {
    try {
      final data = await _client.mutate(
        CartMutations.placeOrder,
        variables: {'cartId': cartId},
      );

      if (data['placeOrder'] == null) {
        throw 'Failed to place order: No order data returned';
      }

      final orderId = data['placeOrder']['order']['order_number'] as String;
      return orderId;
    } catch (e) {
      throw 'Failed to place order: $e';
    }
  }
}
