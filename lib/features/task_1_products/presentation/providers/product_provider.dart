import 'package:flutter/foundation.dart';

import '../../data/models/cart_item.dart';
import '../../data/models/product.dart';
import '../../data/services/product_service.dart';

class ProductProvider extends ChangeNotifier {
  ProductProvider(this._productService);

  final ProductService _productService;
  List<Product> products = [];
  bool isLoading = false;
  String? errorMessage;
  String searchQuery = '';
  String? selectedCategory;
  final Map<int, CartItem> _cartItems = {};

  List<CartItem> get cartItems => List.unmodifiable(_cartItems.values);
  int get cartItemCount =>
      _cartItems.values.fold(0, (count, item) => count + item.quantity);
  double get cartTotal => _cartItems.values.fold<double>(
        0,
        (total, item) => total + item.product.price * item.quantity,
      );

  int quantityInCart(int productId) => _cartItems[productId]?.quantity ?? 0;

  void addToCart(Product product) {
    final existingItem = _cartItems[product.id];
    if (existingItem == null) {
      _cartItems[product.id] = CartItem(product: product, quantity: 1);
    } else {
      _cartItems[product.id] = existingItem.copyWith(
        quantity: existingItem.quantity + 1,
      );
    }
    notifyListeners();
  }

  void decreaseCartQuantity(int productId) {
    final item = _cartItems[productId];
    if (item == null || item.quantity <= 1) return;

    _cartItems[productId] = item.copyWith(quantity: item.quantity - 1);
    notifyListeners();
  }

  void removeFromCart(int productId) {
    if (_cartItems.remove(productId) != null) {
      notifyListeners();
    }
  }

  List<String> get categories {
    final productCategories = products.map((product) => product.category).toSet().toList()
      ..sort();
    return productCategories;
  }

  List<Product> get filteredProducts {
    final query = searchQuery.trim().toLowerCase();
    return products.where((product) {
      final matchesTitle = product.title.toLowerCase().contains(query);
      final matchesCategory =
          selectedCategory == null || product.category == selectedCategory;
      return matchesTitle && matchesCategory;
    }).toList();
  }

  void setSearchQuery(String query) {
    if (searchQuery == query) return;
    searchQuery = query;
    notifyListeners();
  }

  void setSelectedCategory(String? category) {
    if (selectedCategory == category) return;
    selectedCategory = category;
    notifyListeners();
  }

  Future<void> fetchProducts() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      products = await _productService.fetchProducts();
    } on Exception catch (error) {
      errorMessage = error.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
