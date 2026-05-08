class AuthQueries {
  // Get current customer information
  static const String getCustomer = '''
    query getCustomer {
      customer {
        id
        firstname
        lastname
        email
        addresses {
          id
          firstname
          lastname
          street
          city
          region {
            region_code
            region
          }
          postcode
          country_code
          telephone
          default_shipping
          default_billing
        }
      }
    }
  ''';

  // Check if customer is logged in
  static const String isCustomerLoggedIn = '''
    query isCustomerLoggedIn {
      customer {
        id
        email
      }
    }
  ''';
}
