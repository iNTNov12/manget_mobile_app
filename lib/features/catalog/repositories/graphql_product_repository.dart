import '../../../core/graphql/graphql_client.dart';
import '../../../core/graphql/queries/product_queries.dart';
import '../models/product_model.dart';
import '../models/aggregation_model.dart';

class ProductResult {
  final List<ProductModel> products;
  final List<AggregationModel> aggregations;
  final int totalCount;

  const ProductResult({
    required this.products,
    required this.aggregations,
    required this.totalCount,
  });
}

class GraphQLProductRepository {
  final GraphQLClient _client;

  GraphQLProductRepository(this._client);

  /// Builds GraphQL filter block string from attribute filters map.
  /// e.g. {"size": ["91"], "color": ["49"]} → size: {in: ["91"]} color: {in: ["49"]}
  String _buildAttributeFilterBlock(Map<String, List<String>> filters) {
    if (filters.isEmpty) return '';
    return filters.entries.map((e) {
      final vals = e.value.map((v) => '"$v"').join(', ');
      return '${e.key}: { in: [$vals] }';
    }).join('\n        ');
  }

  Future<ProductResult> getProducts({
    int pageSize = 20,
    int currentPage = 1,
    String search = '',
    List<String> categoryUids = const [],
    Map<String, List<String>> attributeFilters = const {},
  }) async {
    try {
      final Map<String, dynamic> data;
      final attrBlock = _buildAttributeFilterBlock(attributeFilters);

      if (categoryUids.isNotEmpty || attributeFilters.isNotEmpty) {
        // Build dynamic query with optional category_uid + attribute filters
        final categoryBlock = categoryUids.isNotEmpty
            ? 'category_uid: { in: [${categoryUids.map((u) => '"$u"').join(', ')}] }'
            : '';
        final dynamicQuery = '''
          query getDynamicProducts(\$pageSize: Int = 20, \$currentPage: Int = 1) {
            products(
              pageSize: \$pageSize
              currentPage: \$currentPage
              filter: {
                $categoryBlock
                $attrBlock
              }
            ) {
              ${ProductQueries.productFieldsFragment}
            }
          }
        ''';
        data = await _client.query(
          dynamicQuery,
          variables: {'pageSize': pageSize, 'currentPage': currentPage},
        );
      } else {
        data = await _client.query(
          ProductQueries.getProducts,
          variables: {
            'pageSize': pageSize,
            'currentPage': currentPage,
            'search': search,
          },
        );
      }

      final productsData = data['products'];
      final products = (productsData['items'] as List)
          .map((item) => ProductModel.fromGraphQL(item))
          .toList();
      final aggregations = (productsData['aggregations'] as List? ?? [])
          .map((a) => AggregationModel.fromJson(a as Map<String, dynamic>))
          .toList();
      final totalCount = (productsData['total_count'] as num?)?.toInt() ?? 0;

      return ProductResult(
        products: products,
        aggregations: aggregations,
        totalCount: totalCount,
      );
    } catch (e) {
      throw 'Failed to load products: $e';
    }
  }

  Future<ProductModel> getProductBySku(String sku) async {
    try {
      final data = await _client.query(
        ProductQueries.getProductBySku,
        variables: {'sku': sku},
      );

      if (data == null) {
        throw 'Empty response from server';
      }

      if (data['products'] == null) {
        throw 'No products field in response: $data';
      }

      final products = data['products']['items'] as List?;
      if (products == null || products.isEmpty) {
        throw 'Product not found for SKU: $sku';
      }

      return ProductModel.fromGraphQL(products.first);
    } catch (e) {
      throw 'Failed to load product: $e';
    }
  }

  Future<List<Map<String, dynamic>>> getCategories() async {
    try {
      final data = await _client.query(ProductQueries.getCategories);
      return (data['categoryList'] as List).cast<Map<String, dynamic>>();
    } catch (e) {
      throw 'Failed to load categories: $e';
    }
  }
}
