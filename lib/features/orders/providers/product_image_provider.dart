import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_provider.dart';

final productImageByUrlKeyProvider =
    FutureProvider.family<String?, String>((ref, urlKey) async {
  final client = ref.watch(graphQLClientProvider);

  try {
    final data = await client.query('''
      query getProductImageByUrlKey(\$urlKey: String!) {
        products(filter: { url_key: { eq: \$urlKey } }) {
          items {
            thumbnail {
              url
            }
            small_image {
              url
            }
            image {
              url
            }
          }
        }
      }
    ''', variables: {'urlKey': urlKey});

    final products = data['products']['items'] as List;
    if (products.isEmpty) return null;

    final product = products[0];

    // Try thumbnail first
    if (product['thumbnail'] != null && product['thumbnail']['url'] != null) {
      return product['thumbnail']['url'] as String;
    }
    // Try small_image
    if (product['small_image'] != null &&
        product['small_image']['url'] != null) {
      return product['small_image']['url'] as String;
    }
    // Try main image
    if (product['image'] != null && product['image']['url'] != null) {
      return product['image']['url'] as String;
    }

    return null;
  } catch (e) {
    return null;
  }
});
