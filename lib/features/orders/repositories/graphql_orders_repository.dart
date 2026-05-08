import '../../../core/graphql/graphql_client.dart';
import '../../../core/graphql/queries/order_queries.dart';
import '../models/order_model.dart';

class GraphQLOrdersRepository {
  final GraphQLClient _client;

  GraphQLOrdersRepository(this._client);

  Future<List<OrderModel>> getOrders({
    int pageSize = 20,
    int currentPage = 1,
  }) async {
    try {
      final data = await _client.query(
        OrderQueries.getCustomerOrders,
        variables: {
          'pageSize': pageSize,
          'currentPage': currentPage,
        },
      );

      if (data['customer'] == null) {
        return [];
      }

      final customer = data['customer'];

      if (customer['orders'] == null) {
        return [];
      }

      final ordersData = customer['orders']['items'] as List;
      return ordersData.map((order) => OrderModel.fromGraphQL(order)).toList();
    } catch (e) {
      throw 'Failed to load orders: $e';
    }
  }

  Future<OrderModel> getOrderByNumber(String orderNumber) async {
    try {
      final data = await _client.query(
        OrderQueries.getOrderByNumber,
        variables: {'orderNumber': orderNumber},
      );

      final ordersData = data['customer']['orders']['items'] as List;
      if (ordersData.isEmpty) {
        throw 'Order not found';
      }

      return OrderModel.fromGraphQL(ordersData.first);
    } catch (e) {
      throw 'Failed to load order: $e';
    }
  }
}
