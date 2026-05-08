import '../../../core/network/dio_client.dart';
import '../../../core/constants/api_constants.dart';
import '../models/product_model.dart';
import '../models/category_model.dart';

class CatalogRepository {
  final DioClient _dioClient;

  CatalogRepository(this._dioClient);

  Future<List<ProductModel>> getProducts({
    int pageSize = 20,
    int currentPage = 1,
    String? searchTerm,
    int? categoryId,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'searchCriteria[pageSize]': pageSize,
        'searchCriteria[currentPage]': currentPage,
      };

      int filterIndex = 0;

      if (searchTerm != null && searchTerm.isNotEmpty) {
        queryParams['searchCriteria[filter_groups][$filterIndex][filters][0][field]'] = 'name';
        queryParams['searchCriteria[filter_groups][$filterIndex][filters][0][value]'] = '%$searchTerm%';
        queryParams['searchCriteria[filter_groups][$filterIndex][filters][0][condition_type]'] = 'like';
        filterIndex++;
      }

      if (categoryId != null) {
        queryParams['searchCriteria[filter_groups][$filterIndex][filters][0][field]'] = 'category_id';
        queryParams['searchCriteria[filter_groups][$filterIndex][filters][0][value]'] = categoryId;
        queryParams['searchCriteria[filter_groups][$filterIndex][filters][0][condition_type]'] = 'eq';
      }

      final response = await _dioClient.get(
        ApiConstants.products,
        queryParameters: queryParams,
      );

      final items = response.data['items'] as List;
      return items.map((item) => ProductModel.fromJson(item)).toList();
    } catch (e) {
      throw e.toString();
    }
  }

  Future<ProductModel> getProductBySku(String sku) async {
    try {
      final response = await _dioClient.get('${ApiConstants.productDetails}/$sku');
      return ProductModel.fromJson(response.data);
    } catch (e) {
      throw e.toString();
    }
  }

  Future<List<CategoryModel>> getCategories() async {
    try {
      final response = await _dioClient.get(ApiConstants.categories);
      
      if (response.data is Map && response.data['children_data'] != null) {
        final children = response.data['children_data'] as List;
        return children.map((cat) => CategoryModel.fromJson(cat)).toList();
      }
      
      return [];
    } catch (e) {
      throw e.toString();
    }
  }
}
