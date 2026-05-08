class CategoryQueries {
  // Get all categories with hierarchy
  static const String getCategories = '''
    query getCategories {
      categoryList {
        id
        uid
        name
        url_path
        url_key
        level
        position
        product_count
        children_count
        children {
          id
          uid
          name
          url_path
          url_key
          level
          position
          product_count
          children_count
          children {
            id
            uid
            name
            url_path
            url_key
            level
            position
            product_count
            children_count
            children {
              id
              uid
              name
              url_path
              url_key
              level
              position
              product_count
              children_count
            }
          }
        }
      }
    }
  ''';

  // Get category by ID
  static const String getCategoryById = '''
    query getCategoryById(\$id: String!) {
      category(id: \$id) {
        id
        uid
        name
        url_path
        url_key
        level
        position
        product_count
        children_count
        description
        image
        children {
          id
          uid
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
