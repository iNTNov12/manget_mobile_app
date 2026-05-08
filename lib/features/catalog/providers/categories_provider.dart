import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/graphql/queries/category_queries.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/category_model.dart';

// Provider to fetch all categories from Magento
final categoriesProvider = FutureProvider<List<CategoryModel>>((ref) async {
  final client = ref.watch(graphQLClientProvider);

  try {
    final data = await client.query(CategoryQueries.getCategories);

    if (data['categoryList'] == null) {
      return [];
    }

    final items = data['categoryList'] as List;

    // categoryList returns the root category with children = main categories
    final List<CategoryModel> mainCategories = [];
    for (final item in items) {
      final root = CategoryModel.fromGraphQL(item);
      mainCategories.addAll(root.children);
    }

    mainCategories.sort((a, b) => (a.position ?? 0).compareTo(b.position ?? 0));

    const excluded = {"What's New", 'Sale'};
    return mainCategories.where((c) => !excluded.contains(c.name)).toList();
  } catch (e) {
    rethrow;
  }
});

// Provider to fetch a specific category by ID
final categoryByIdProvider =
    FutureProvider.family<CategoryModel?, String>((ref, categoryId) async {
  final client = ref.watch(graphQLClientProvider);

  try {
    final data = await client.query(
      CategoryQueries.getCategoryById,
      variables: {'id': categoryId},
    );

    if (data['category'] == null) {
      return null;
    }

    return CategoryModel.fromGraphQL(data['category']);
  } catch (e) {
    return null;
  }
});
