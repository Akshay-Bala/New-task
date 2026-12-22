import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:productcart/core/config/api.dart';

import '../models/product.dart';

class ProductService {
  Future<List<Product>> fetchProducts() async {
    final response = await http.get(ApiEndpoints.fakeStoreProductsUri());

    if (response.statusCode != 200) {
      throw Exception(
        'Could not load products (HTTP ${response.statusCode}).',
      );
    }

    final productsJson = jsonDecode(response.body) as List<dynamic>;
    return productsJson
        .map((productJson) => Product.fromJson(productJson as Map<String, dynamic>))
        .toList();
  }
}
