// import 'package:flutter/material.dart';
// import 'package:flutter_test/flutter_test.dart';
// import 'package:productcart/features/task_1_products/data/models/product.dart';
// import 'package:productcart/features/task_1_products/data/services/product_service.dart';
// import 'package:productcart/features/task_1_products/presentation/product_screen.dart';
// import 'package:productcart/features/task_1_products/presentation/providers/product_provider.dart';
// import 'package:provider/provider.dart';

// class FakeProductService extends ProductService {
//   @override
//   Future<List<Product>> fetchProducts() async {
//     return const [
//       Product(
//         id: 1,
//         title: 'Blue Shirt',
//         price: 12.99,
//         image: 'https://example.com/product.png',
//         category: 'clothing',
//       ),
//       Product(
//         id: 2,
//         title: 'Blue Phone',
//         price: 99.99,
//         image: 'https://example.com/phone.png',
//         category: 'electronics',
//       ),
//       Product(
//         id: 3,
//         title: 'Red Shirt',
//         price: 15.99,
//         image: 'https://example.com/shirt.png',
//         category: 'clothing',
//       ),
//     ];
//   }
// }

// void main() {
//   test('cart quantity and totals update when items change', () async {
//     final provider = ProductProvider(FakeProductService());
//     await provider.fetchProducts();
//     final shirt = provider.products.first;

//     provider.addToCart(shirt);
//     provider.addToCart(shirt);
//     expect(provider.cartItemCount, 2);
//     expect(provider.cartTotal, 25.98);

//     provider.decreaseCartQuantity(shirt.id);
//     expect(provider.cartItemCount, 1);
//     expect(provider.cartTotal, 12.99);

//     provider.removeFromCart(shirt.id);
//     expect(provider.cartItemCount, 0);
//     expect(provider.cartTotal, 0);
//     expect(provider.cartItems, isEmpty);
//   });

//   testWidgets('displays product image, title, and price', (
//     WidgetTester tester,
//   ) async {
//     final provider = ProductProvider(FakeProductService());
//     await provider.fetchProducts();

//     await tester.pumpWidget(
//       ChangeNotifierProvider<ProductProvider>.value(
//         value: provider,
//         child: const MaterialApp(home: ProductScreen()),
//       ),
//     );

//     expect(find.text('Blue Shirt'), findsOneWidget);
//     expect(find.text('\$12.99'), findsOneWidget);
//     expect(find.byType(Image), findsOneWidget);
//   });

//   testWidgets('combines title search with category filter', (
//     WidgetTester tester,
//   ) async {
//     final provider = ProductProvider(FakeProductService());
//     await provider.fetchProducts();

//     await tester.pumpWidget(
//       ChangeNotifierProvider<ProductProvider>.value(
//         value: provider,
//         child: const MaterialApp(home: ProductScreen()),
//       ),
//     );

//     await tester.enterText(find.byType(TextField), 'blue');
//     await tester.pump();
//     expect(find.text('Blue Shirt'), findsOneWidget);
//     expect(find.text('Blue Phone'), findsOneWidget);

//     await tester.tap(find.byType(DropdownButton<String>));
//     await tester.pump();
//     await tester.pump(const Duration(milliseconds: 300));
//     await tester.tap(find.text('electronics').last);
//     await tester.pump();

//     expect(find.text('Blue Phone'), findsOneWidget);
//     expect(find.text('Blue Shirt'), findsNothing);
//   });
// }
