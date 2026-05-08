import 'package:flutter_riverpod/flutter_riverpod.dart';

enum OrderStatus {
  all('All'),
  pending('Pending'),
  processing('Processing'),
  complete('Complete'),
  canceled('Canceled');

  const OrderStatus(this.displayName);
  final String displayName;
}

final orderFilterProvider = StateProvider<OrderStatus>((ref) => OrderStatus.all);
