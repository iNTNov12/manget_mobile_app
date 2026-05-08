import '../../../core/network/dio_client.dart';
import '../../../core/constants/api_constants.dart';

class StockRepository {
  final DioClient _dioClient;

  StockRepository(this._dioClient);

  Future<bool> isProductInStock(String sku) async {
    try {
      final response = await _dioClient.get('${ApiConstants.productDetails}/$sku');
      final product = response.data;
      
      if (product['extension_attributes'] != null && 
          product['extension_attributes']['stock_item'] != null) {
        return product['extension_attributes']['stock_item']['is_in_stock'] == true;
      }
      
      // Default to true if stock info not available
      return true;
    } catch (e) {
      // Default to true on error to allow users to try purchasing
      return true;
    }
  }
}
