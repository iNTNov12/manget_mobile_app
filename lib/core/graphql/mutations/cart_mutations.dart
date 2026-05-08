class CartMutations {
  // Create empty cart
  static const String createEmptyCart = '''
    mutation createEmptyCart {
      createEmptyCart
    }
  ''';

  // Add item to cart
  static const String addSimpleProductToCart = '''
    mutation addSimpleProductToCart(\$cartId: String!, \$sku: String!, \$quantity: Float!) {
      addSimpleProductsToCart(
        input: {
          cart_id: \$cartId
          cart_items: [
            {
              data: {
                sku: \$sku
                quantity: \$quantity
              }
            }
          ]
        }
      ) {
        cart {
          id
          items {
            id
            quantity
            product {
              name
              sku
              price {
                regularPrice {
                  amount {
                    value
                    currency
                  }
                }
              }
              thumbnail {
                url
                label
              }
            }
          }
          prices {
            grand_total {
              value
              currency
            }
            subtotal_excluding_tax {
              value
              currency
            }
          }
          total_quantity
        }
      }
    }
  ''';

  // Add configurable product to cart with selected options
  static const String addConfigurableProductToCart = '''
    mutation addConfigurableProductToCart(
      \$cartId: String!, 
      \$sku: String!, 
      \$quantity: Float!,
      \$option1Id: Int!,
      \$option1Value: String!,
      \$option2Id: Int,
      \$option2Value: String
    ) {
      addConfigurableProductsToCart(
        input: {
          cart_id: \$cartId
          cart_items: [
            {
              data: {
                sku: \$sku
                quantity: \$quantity
              }
              selected_options: [
                {id: \$option1Id, value: \$option1Value}
                {id: \$option2Id, value: \$option2Value}
              ]
            }
          ]
        }
      ) {
        cart {
          id
          items {
            id
            quantity
            product {
              name
              sku
              price {
                regularPrice {
                  amount {
                    value
                    currency
                  }
                }
              }
              thumbnail {
                url
                label
              }
            }
          }
          prices {
            grand_total {
              value
              currency
            }
            subtotal_excluding_tax {
              value
              currency
            }
          }
          total_quantity
        }
      }
    }
  ''';
  static const String getCart = '''
    query getCart(\$cartId: String!) {
      cart(cart_id: \$cartId) {
        id
        items {
          id
          quantity
          product {
            name
            sku
            price {
              regularPrice {
                amount {
                  value
                  currency
                }
              }
            }
            thumbnail {
              url
              label
            }
            small_image {
              url
              label
            }
            media_gallery_entries {
              file
              label
              position
              disabled
              types
            }
          }
        }
        prices {
          grand_total {
            value
            currency
          }
          subtotal_excluding_tax {
            value
            currency
          }
        }
        total_quantity
        email
        is_virtual
        applied_coupons {
          code
        }
      }
    }
  ''';

  // Get available payment methods for cart
  static const String getAvailablePaymentMethods = '''
    query getAvailablePaymentMethods(\$cartId: String!) {
      cart(cart_id: \$cartId) {
        available_payment_methods {
          code
          title
        }
      }
    }
  ''';

  // Update cart item quantity
  static const String updateCartItems = '''
    mutation updateCartItems(\$cartId: String!, \$itemId: Int!, \$quantity: Float!) {
      updateCartItems(
        input: {
          cart_id: \$cartId
          cart_items: [
            {
              cart_item_id: \$itemId
              quantity: \$quantity
            }
          ]
        }
      ) {
        cart {
          id
          items {
            id
            quantity
            product {
              name
              sku
              price {
                regularPrice {
                  amount { value currency }
                }
              }
              thumbnail { url label }
              small_image { url label }
            }
          }
          prices {
            grand_total {
              value
              currency
            }
            subtotal_excluding_tax {
              value
              currency
            }
          }
          total_quantity
        }
      }
    }
  ''';

  // Remove item from cart
  static const String removeItemFromCart = '''
    mutation removeItemFromCart(\$cartId: String!, \$itemId: Int!) {
      removeItemFromCart(
        input: {
          cart_id: \$cartId
          cart_item_id: \$itemId
        }
      ) {
        cart {
          id
          items {
            id
            quantity
            product {
              name
              sku
              price {
                regularPrice {
                  amount { value currency }
                }
              }
              thumbnail { url label }
              small_image { url label }
            }
          }
          prices {
            grand_total {
              value
              currency
            }
            subtotal_excluding_tax {
              value
              currency
            }
          }
          total_quantity
        }
      }
    }
  ''';

  // Set shipping address on cart
  static const String setShippingAddress = '''
    mutation setShippingAddress(\$cartId: String!, \$firstname: String!, \$lastname: String!, \$street: String!, \$city: String!, \$regionId: Int!, \$postcode: String!, \$countryCode: String!, \$telephone: String!) {
      setShippingAddressesOnCart(
        input: {
          cart_id: \$cartId
          shipping_addresses: [
            {
              address: {
                firstname: \$firstname
                lastname: \$lastname
                street: [\$street]
                city: \$city
                region_id: \$regionId
                postcode: \$postcode
                country_code: \$countryCode
                telephone: \$telephone
              }
            }
          ]
        }
      ) {
        cart {
          id
          shipping_addresses {
            firstname
            lastname
            street
            city
            region {
              code
              label
            }
            postcode
            country {
              code
              label
            }
            telephone
          }
        }
      }
    }
  ''';

  // Set billing address on cart
  static const String setBillingAddress = '''
    mutation setBillingAddress(\$cartId: String!, \$firstname: String!, \$lastname: String!, \$street: String!, \$city: String!, \$regionId: Int!, \$postcode: String!, \$countryCode: String!, \$telephone: String!) {
      setBillingAddressOnCart(
        input: {
          cart_id: \$cartId
          billing_address: {
            address: {
              firstname: \$firstname
              lastname: \$lastname
              street: [\$street]
              city: \$city
              region_id: \$regionId
              postcode: \$postcode
              country_code: \$countryCode
              telephone: \$telephone
            }
          }
        }
      ) {
        cart {
          id
          billing_address {
            firstname
            lastname
            street
            city
            region {
              code
              label
            }
            postcode
            country {
              code
              label
            }
            telephone
          }
        }
      }
    }
  ''';

  // Set shipping method on cart
  static const String setShippingMethod = '''
    mutation setShippingMethod(\$cartId: String!, \$carrierCode: String!, \$methodCode: String!) {
      setShippingMethodsOnCart(
        input: {
          cart_id: \$cartId
          shipping_methods: [
            {
              carrier_code: \$carrierCode
              method_code: \$methodCode
            }
          ]
        }
      ) {
        cart {
          id
          shipping_addresses {
            selected_shipping_method {
              carrier_code
              method_code
              carrier_title
              method_title
              amount {
                value
                currency
              }
            }
          }
        }
      }
    }
  ''';

  // Set payment method on cart
  static const String setPaymentMethod = '''
    mutation setPaymentMethod(\$cartId: String!, \$paymentCode: String!) {
      setPaymentMethodOnCart(
        input: {
          cart_id: \$cartId
          payment_method: {
            code: \$paymentCode
          }
        }
      ) {
        cart {
          id
          selected_payment_method {
            code
            title
          }
        }
      }
    }
  ''';

  // Place order
  static const String placeOrder = '''
    mutation placeOrder(\$cartId: String!) {
      placeOrder(
        input: {
          cart_id: \$cartId
        }
      ) {
        order {
          order_number
        }
      }
    }
  ''';
}
