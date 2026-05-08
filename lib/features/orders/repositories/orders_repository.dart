import '../../../core/network/dio_client.dart';
import '../../../core/constants/api_constants.dart';
import '../models/order_model.dart';

class OrdersRepository {
  final DioClient _dioClient;

  OrdersRepository(this._dioClient);

  Future<List<OrderModel>> getOrders() async {
    try {
      final response = await _dioClient.get(
        ApiConstants.searchOrders,
        queryParameters: {
          'searchCriteria[pageSize]': 50,
          'searchCriteria[sortOrders][0][field]': 'created_at',
          'searchCriteria[sortOrders][0][direction]': 'DESC',
        },
      );

      final items = response.data['items'] as List;
      return items.map((item) => OrderModel.fromJson(item)).toList();
    } catch (e) {
      throw e.toString();
    }
  }

  Future<OrderModel> getOrderById(int orderId) async {
    try {
      final response = await _dioClient.get('${ApiConstants.orders}/$orderId');
      return OrderModel.fromJson(response.data);
    } catch (e) {
      throw e.toString();
    }
  }
}
