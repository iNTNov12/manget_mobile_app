class OrderQueries {
  // Get customer orders
  static const String getCustomerOrders = '''
    query getCustomerOrders(\$pageSize: Int = 20, \$currentPage: Int = 1) {
      customer {
        email
        firstname
        lastname
        orders(pageSize: \$pageSize, currentPage: \$currentPage) {
          items {
            id
            order_number
            created_at
            status
            grand_total
            total {
              subtotal {
                value
                currency
              }
              total_tax {
                value
                currency
              }
              total_shipping {
                value
                currency
              }
              grand_total {
                value
                currency
              }
            }
            items {
              id
              product_name
              product_sku
              product_sale_price {
                value
                currency
              }
              quantity_ordered
              product_url_key
            }
            shipping_address {
              firstname
              lastname
              street
              city
              region
              postcode
              country_code
              telephone
            }
            billing_address {
              firstname
              lastname
              street
              city
              region
              postcode
              country_code
              telephone
            }
            payment_methods {
              name
              type
            }
            shipping_method
          }
          page_info {
            page_size
            current_page
            total_pages
          }
          total_count
        }
      }
    }
  ''';

  // Get single order by order number
  static const String getOrderByNumber = '''
    query getOrderByNumber(\$orderNumber: String!) {
      customer {
        orders(filter: { number: { eq: \$orderNumber } }) {
          items {
            id
            order_number
            created_at
            status
            grand_total {
              value
              currency
            }
            total {
              subtotal {
                value
                currency
              }
              total_tax {
                value
                currency
              }
              total_shipping {
                value
                currency
              }
              grand_total {
                value
                currency
              }
            }
            items {
              id
              product_name
              product_sku
              product_sale_price {
                value
                currency
              }
              quantity_ordered
              product_url_key
              product_type
            }
            shipping_address {
              firstname
              lastname
              street
              city
              region
              postcode
              country_code
              telephone
            }
            billing_address {
              firstname
              lastname
              street
              city
              region
              postcode
              country_code
              telephone
            }
            payment_methods {
              name
              type
            }
            shipping_method
            carrier
            comments {
              message
              timestamp
            }
          }
        }
      }
    }
  ''';
}
