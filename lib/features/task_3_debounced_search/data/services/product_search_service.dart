import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:productcart/core/config/api.dart';

import '../models/search_product.dart';

class ProductSearchService {
  Future<List<SearchProduct>> searchProducts(
    String query, {
    required Future<void> abortTrigger,
  }) async {
    final uri = ApiEndpoints.dummyJsonProductSearchUri(query);
    final client = http.Client();

    try {
      final request = http.AbortableRequest(
        'GET',
        uri,
        abortTrigger: abortTrigger,
      );
      final streamedResponse = await client.send(request);
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode != 200) {
        throw Exception(
          'Could not search products (HTTP ${response.statusCode}).',
        );
      }

      final responseJson = jsonDecode(response.body) as Map<String, dynamic>;
      final productsJson = responseJson['products'] as List<dynamic>;

      return productsJson
          .map(
            (productJson) => SearchProduct.fromJson(
              productJson as Map<String, dynamic>,
            ),
          )
          .toList();
    } finally {
      client.close();
    }
  }
}