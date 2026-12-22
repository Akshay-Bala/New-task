import 'package:flutter/foundation.dart';

import '../../data/models/infinite_scroll_product.dart';
import '../../data/services/infinite_scroll_product_service.dart';

class InfiniteScrollProductProvider extends ChangeNotifier {
  InfiniteScrollProductProvider(this._productService);

  static const int pageSize = 20;

  final InfiniteScrollProductService _productService;

  final List<InfiniteScrollProduct> products = [];
  int _total = 0;
  int _requestGeneration = 0;
  bool _retryFirstPage = false;
  bool isLoading = false;
  bool hasMore = true;
  String? errorMessage;

  Future<void> loadNextPage() async {
    if (isLoading || !hasMore) return;

    await _loadPage(skip: products.length, replaceProducts: false);
  }

  Future<void> retry() {
    return _retryFirstPage ? refresh() : loadNextPage();
  }

  Future<void> refresh() {
    return _loadPage(skip: 0, replaceProducts: true);
  }

  Future<void> _loadPage({
    required int skip,
    required bool replaceProducts,
  }) async {
    isLoading = true;
    errorMessage = null;
    final requestGeneration = ++_requestGeneration;
    notifyListeners();

    try {
      final page = await _productService.fetchProducts(
        limit: pageSize,
        skip: skip,
      );
      if (requestGeneration != _requestGeneration) return;

      if (replaceProducts) {
        products
          ..clear()
          ..addAll(page.products);
      } else {
        products.addAll(page.products);
      }
      _total = page.total;
      hasMore = page.products.isNotEmpty && products.length < _total;
      _retryFirstPage = false;
    } on Exception catch (error) {
      if (requestGeneration != _requestGeneration) return;
      errorMessage = error.toString();
      _retryFirstPage = replaceProducts;
    } finally {
      if (requestGeneration == _requestGeneration) {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _requestGeneration++;
    super.dispose();
  }
}
