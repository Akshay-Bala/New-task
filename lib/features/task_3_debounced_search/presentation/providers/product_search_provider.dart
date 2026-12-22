import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/models/search_product.dart';
import '../../data/services/product_search_service.dart';

class ProductSearchProvider extends ChangeNotifier {
  ProductSearchProvider(this._searchService);

  static const debounceDuration = Duration(milliseconds: 500);
  static const recentSearchLimit = 5;

  final ProductSearchService _searchService;
  final List<SearchProduct> products = [];
  final List<String> recentSearches = [];

  Timer? _debounceTimer;
  Completer<void>? _requestAborter;
  int _requestGeneration = 0;
  String _query = '';
  bool isLoading = false;
  String? errorMessage;

  String get query => _query;

  void updateQuery(String query) {
    _cancelActiveRequest();
    _query = query;
    _debounceTimer?.cancel();
    final requestGeneration = ++_requestGeneration;
    final normalizedQuery = query.trim();

    products.clear();
    errorMessage = null;
    isLoading = normalizedQuery.isNotEmpty;
    notifyListeners();

    if (normalizedQuery.isEmpty) return;

    _debounceTimer = Timer(debounceDuration, () {
      unawaited(_search(normalizedQuery, requestGeneration));
    });
  }

  void retry() {
    if (_query.trim().isNotEmpty) {
      updateQuery(_query);
    }
  }

  void clearRecentSearches() {
    recentSearches.clear();
    notifyListeners();
  }

  Future<void> _search(String query, int requestGeneration) async {
    final aborter = Completer<void>();
    _requestAborter = aborter;
    _rememberSearch(query);

    try {
      final results = await _searchService.searchProducts(
        query,
        abortTrigger: aborter.future,
      );
      if (requestGeneration != _requestGeneration) return;
      products
        ..clear()
        ..addAll(results);
    } on Exception catch (error) {
      if (requestGeneration != _requestGeneration) return;
      errorMessage = error.toString();
    } finally {
      if (requestGeneration == _requestGeneration) {
        _requestAborter = null;
        isLoading = false;
        notifyListeners();
      }
    }
  }

  void _rememberSearch(String query) {
    recentSearches.removeWhere(
      (recentSearch) => recentSearch.toLowerCase() == query.toLowerCase(),
    );
    recentSearches.insert(0, query);
    if (recentSearches.length > recentSearchLimit) {
      recentSearches.removeLast();
    }
  }

  void _cancelActiveRequest() {
    final aborter = _requestAborter;
    if (aborter != null && !aborter.isCompleted) {
      aborter.complete();
    }
    _requestAborter = null;
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _cancelActiveRequest();
    _requestGeneration++;
    super.dispose();
  }
}
