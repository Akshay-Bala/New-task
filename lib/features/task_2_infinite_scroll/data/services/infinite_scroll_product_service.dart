import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:productcart/core/config/api.dart';

import '../models/infinite_scroll_product.dart';

class ProductPage {
  const ProductPage({required this.products, required this.total});

  final List<InfiniteScrollProduct> products;
  final int total;
}

class InfiniteScrollProductService {
  Future<ProductPage> fetchProducts({
    required int limit,
    required int skip,
  }) async {
    final uri = ApiEndpoints.dummyJsonProductsUri(
      limit: limit,
      skip: skip,
    );
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Could not load products (HTTP ${response.statusCode}).');
    }

    final responseJson = jsonDecode(response.body) as Map<String, dynamic>;
    final productsJson = responseJson['products'] as List<dynamic>;

    return ProductPage(
      products: productsJson
          .map(
            (productJson) => InfiniteScrollProduct.fromJson(
              productJson as Map<String, dynamic>,
            ),
          )
          .toList(),
      total: responseJson['total'] as int,
    );
  }
}
