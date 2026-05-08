import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/order_model.dart';
import '../repositories/graphql_orders_repository.dart';
import '../../auth/providers/auth_provider.dart';

final ordersRepositoryProvider = Provider<GraphQLOrdersRepository>((ref) {
  final client = ref.watch(graphQLClientProvider);
  return GraphQLOrdersRepository(client);
});

final ordersProvider = FutureProvider<List<OrderModel>>((ref) async {
  final repository = ref.watch(ordersRepositoryProvider);
  return repository.getOrders();
});

final orderDetailsProvider =
    FutureProvider.family<OrderModel, String>((ref, orderNumber) async {
  final repository = ref.watch(ordersRepositoryProvider);
  return repository.getOrderByNumber(orderNumber);
});
