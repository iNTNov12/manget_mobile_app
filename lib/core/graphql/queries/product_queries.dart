class ProductQueries {
  // Reusable product fields block for use in dynamic queries
  static const String productFieldsFragment = '''
        items {
          __typename
          id
          sku
          name
          price {
            regularPrice {
              amount {
                value
                currency
              }
            }
          }
          special_price
          description { html }
          short_description { html }
          stock_status
          rating_summary
          review_count
          media_gallery_entries {
            id label position disabled file types
            content { base64_encoded_data type name }
          }
          thumbnail { url label position disabled }
          small_image { url label position disabled }
          image { url label position disabled }
          categories { id name url_path }
          ... on ConfigurableProduct {
            configurable_options {
              id label
              values { uid label swatch_data { value } }
            }
          }
        }
        total_count
        page_info { page_size current_page total_pages }
        aggregations {
          attribute_code label count
          options { label value count }
        }
  ''';

  // Get all products (no category filter)
  static const String getProducts = '''
    query getProducts(\$pageSize: Int = 20, \$currentPage: Int = 1, \$search: String = "") {
      products(
        pageSize: \$pageSize
        currentPage: \$currentPage
        filter: {
          name: {
            match: \$search
          }
        }
      ) {
        items {
          __typename
          id
          sku
          name
          price {
            regularPrice {
              amount {
                value
                currency
              }
            }
          }
          special_price
          description {
            html
          }
          short_description {
            html
          }
          stock_status
          rating_summary
          review_count
          media_gallery_entries {
            id
            label
            position
            disabled
            file
            types
            content {
              base64_encoded_data
              type
              name
            }
          }
          thumbnail {
            url
            label
            position
            disabled
          }
          small_image {
            url
            label
            position
            disabled
          }
          image {
            url
            label
            position
            disabled
          }
          categories {
            id
            name
            url_path
          }
          ... on ConfigurableProduct {
            configurable_options {
              id
              label
              values {
                uid
                label
                swatch_data {
                  value
                }
              }
            }
          }
        }
        total_count
        page_info {
          page_size
          current_page
          total_pages
        }
        aggregations {
          attribute_code
          label
          count
          options {
            label
            value
            count
          }
        }
      }
    }
  ''';

  // Get products filtered by category UIDs (pass parent + all children UIDs)
  static const String getProductsByCategory = '''
    query getProductsByCategory(\$pageSize: Int = 20, \$currentPage: Int = 1, \$categoryUids: [String]!) {
      products(
        pageSize: \$pageSize
        currentPage: \$currentPage
        filter: {
          category_uid: {
            in: \$categoryUids
          }
        }
      ) {
        items {
          __typename
          id
          sku
          name
          price {
            regularPrice {
              amount {
                value
                currency
              }
            }
          }
          special_price
          description {
            html
          }
          short_description {
            html
          }
          stock_status
          rating_summary
          review_count
          media_gallery_entries {
            id
            label
            position
            disabled
            file
            types
            content {
              base64_encoded_data
              type
              name
            }
          }
          thumbnail {
            url
            label
            position
            disabled
          }
          small_image {
            url
            label
            position
            disabled
          }
          image {
            url
            label
            position
            disabled
          }
          categories {
            id
            name
            url_path
          }
          ... on ConfigurableProduct {
            configurable_options {
              id
              label
              values {
                uid
                label
                swatch_data {
                  value
                }
              }
            }
          }
        }
        total_count
        page_info {
          page_size
          current_page
          total_pages
        }
        aggregations {
          attribute_code
          label
          count
          options {
            label
            value
            count
          }
        }
      }
    }
  ''';

  // Get configurable product variants (child products)
  static const String getConfigurableProductVariants = '''
    query getConfigurableProductVariants(\$sku: String!) {
      products(filter: { sku: { eq: \$sku } }) {
        items {
          ... on ConfigurableProduct {
            sku
            variants {
              product {
                sku
                name
                thumbnail {
                  url
                  label
                }
                small_image {
                  url
                  label
                }
                image {
                  url
                  label
                }
                media_gallery_entries {
                  id
                  file
                  label
                }
              }
              attributes {
                uid
                label
                code
                value_index
              }
            }
          }
        }
      }
    }
  ''';

  // Get single product by SKU
  static const String getProductBySku = '''
    query getProductBySku(\$sku: String!) {
      products(
        filter: {
          sku: {
            eq: \$sku
          }
        }
      ) {
        items {
          __typename
          id
          sku
          name
          price {
            regularPrice {
              amount {
                value
                currency
              }
            }
          }
          special_price
          description {
            html
          }
          short_description {
            html
          }
          stock_status
          rating_summary
          review_count
          media_gallery_entries {
            id
            label
            position
            disabled
            file
            types
            content {
              base64_encoded_data
              type
              name
            }
          }
          thumbnail {
            url
            label
            position
            disabled
          }
          small_image {
            url
            label
            position
            disabled
          }
          image {
            url
            label
            position
            disabled
          }
          categories {
            id
            name
            url_path
          }
          ... on ConfigurableProduct {
            configurable_options {
              id
              label
              values {
                uid
                label
                swatch_data {
                  value
                }
              }
            }
          }
        }
      }
    }
  ''';

  // Get categories
  static const String getCategories = '''
    query getCategories {
      categoryList {
        id
        name
        url_path
        url_key
        level
        position
        product_count
        children {
          id
          name
          url_path
          url_key
          level
          position
          product_count
        }
      }
    }
  ''';
}
