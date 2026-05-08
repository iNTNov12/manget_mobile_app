import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/graphql/graphql_client.dart';
import '../repositories/graphql_product_repository.dart';
import '../models/product_model.dart';
import '../models/aggregation_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

// State that holds both products and aggregations
class CatalogState {
  final List<ProductModel> products;
  final List<AggregationModel> aggregations;
  final Map<String, List<String>> activeFilters;

  const CatalogState({
    this.products = const [],
    this.aggregations = const [],
    this.activeFilters = const {},
  });

  CatalogState copyWith({
    List<ProductModel>? products,
    List<AggregationModel>? aggregations,
    Map<String, List<String>>? activeFilters,
  }) {
    return CatalogState(
      products: products ?? this.products,
      aggregations: aggregations ?? this.aggregations,
      activeFilters: activeFilters ?? this.activeFilters,
    );
  }
}

// GraphQL Products Provider
final graphQLProductsProvider =
    StateNotifierProvider<GraphQLProductsNotifier, AsyncValue<CatalogState>>(
        (ref) {
  return GraphQLProductsNotifier();
});

class GraphQLProductsNotifier extends StateNotifier<AsyncValue<CatalogState>> {
  List<ProductModel> _allProducts = [];
  List<AggregationModel> _aggregations = [];
  int _currentPage = 1;
  bool _hasMore = true;
  String _searchQuery = '';
  List<String> _categoryUids = [];
  Map<String, List<String>> _attributeFilters = {};
  GraphQLProductRepository? _repository;

  GraphQLProductsNotifier() : super(const AsyncValue.loading()) {
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final client = GraphQLClient(prefs);
      _repository = GraphQLProductRepository(client);
      await loadProducts();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> loadProducts({bool refresh = false}) async {
    if (_repository == null) return;

    if (refresh) {
      _currentPage = 1;
      _allProducts = [];
      _hasMore = true;
    }

    if (!_hasMore && !refresh) return;

    try {
      if (refresh) {
        state = const AsyncValue.loading();
      }

      final result = await _repository!.getProducts(
        pageSize: 20,
        currentPage: _currentPage,
        search: _searchQuery,
        categoryUids: _categoryUids,
        attributeFilters: _attributeFilters,
      );

      _allProducts.addAll(result.products);
      if (result.products.isNotEmpty) {
        _currentPage++;
      }
      _hasMore = _allProducts.length < result.totalCount;

      // Always update aggregations from latest page
      if (refresh || _aggregations.isEmpty) {
        _aggregations = result.aggregations;
      }

      state = AsyncValue.data(CatalogState(
        products: _allProducts,
        aggregations: _aggregations,
        activeFilters: Map.from(_attributeFilters),
      ));
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> loadMore() async {
    if (_hasMore && !state.isLoading) {
      await loadProducts();
    }
  }

  Future<void> search(String query) async {
    _searchQuery = query;
    await loadProducts(refresh: true);
  }

  Future<void> filterByCategory(List<String> categoryUids) async {
    _categoryUids = categoryUids;
    _searchQuery = '';
    _attributeFilters = {};
    await loadProducts(refresh: true);
  }

  Future<void> toggleFilter(String attributeCode, String value) async {
    // price uses from/to range syntax, not handled via chip toggle
    if (attributeCode == 'price') return;
    final current = List<String>.from(_attributeFilters[attributeCode] ?? []);
    if (current.contains(value)) {
      current.remove(value);
    } else {
      current.add(value);
    }
    if (current.isEmpty) {
      _attributeFilters.remove(attributeCode);
    } else {
      _attributeFilters[attributeCode] = current;
    }
    await loadProducts(refresh: true);
  }

  Future<void> clearAttributeFilters() async {
    _attributeFilters = {};
    await loadProducts(refresh: true);
  }

  Future<void> refresh() async {
    await loadProducts(refresh: true);
  }
}

// Single Product Provider
final graphQLProductBySkuProvider =
    FutureProvider.family<ProductModel, String>((ref, sku) async {
  final prefs = await SharedPreferences.getInstance();
  final client = GraphQLClient(prefs);
  final repository = GraphQLProductRepository(client);
  return repository.getProductBySku(sku);
});
