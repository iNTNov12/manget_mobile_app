import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../catalog/models/product_model.dart';

final favoritesProvider =
    StateNotifierProvider<FavoritesNotifier, List<ProductModel>>((ref) {
  return FavoritesNotifier();
});

class FavoritesNotifier extends StateNotifier<List<ProductModel>> {
  static const String _boxName = 'favorites_v2';
  Box<String>? _box;

  FavoritesNotifier() : super([]) {
    _init();
  }

  Future<void> _init() async {
    try {
      _box = await Hive.openBox<String>(_boxName);
      final jsonList = _box?.values.toList() ?? [];
      state = jsonList
          .map((json) => ProductModel.fromJson(jsonDecode(json)))
          .toList();
    } catch (e) {
      state = [];
    }
  }

  Future<void> toggleFavorite(ProductModel product) async {
    final exists = state.any((p) => p.sku == product.sku);
    if (exists) {
      state = state.where((p) => p.sku != product.sku).toList();
      await _box?.delete(product.sku);
    } else {
      state = [...state, product];
      await _box?.put(product.sku, jsonEncode(product.toJson()));
    }
  }

  Future<void> removeBySku(String sku) async {
    state = state.where((p) => p.sku != sku).toList();
    await _box?.delete(sku);
  }

  bool isFavorite(String sku) {
    return state.any((p) => p.sku == sku);
  }

  Future<void> clear() async {
    state = [];
    await _box?.clear();
  }

  List<ProductModel> search(String query) {
    final lowerQuery = query.toLowerCase();
    return state
        .where((p) =>
            p.name.toLowerCase().contains(lowerQuery) ||
            p.sku.toLowerCase().contains(lowerQuery))
        .toList();
  }

  void reorder(int oldIndex, int newIndex) {
    if (oldIndex < newIndex) newIndex--;
    final item = state.removeAt(oldIndex);
    state = [...state.sublist(0, newIndex), item, ...state.sublist(newIndex)];
    _persistAll();
  }

  Future<void> _persistAll() async {
    await _box?.clear();
    for (final product in state) {
      await _box?.put(product.sku, jsonEncode(product.toJson()));
    }
  }
}
