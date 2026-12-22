import 'package:flutter/material.dart';
import 'package:productcart/features/products/presentation/cart_screen.dart';
import 'package:productcart/features/products/presentation/product_screen.dart';
import 'package:productcart/features/task_2_infinite_scroll/presentation/infinite_scroll_screen.dart';
import 'package:productcart/features/task_4_weather_app/presentation/weather_app_screen.dart';
import 'package:productcart/features/task_5_authentication/presentation/providers/auth_provider.dart';
import 'package:provider/provider.dart';

class InitialScreen extends StatelessWidget {
  const InitialScreen({super.key});

  static const _options = [
    (title: 'Products Catalogue', icon: Icons.shopping_bag_outlined),
    (title: 'Infinite Scroll', icon: Icons.all_inclusive),
    (title: 'Weather', icon: Icons.cloud_outlined),
    (title: 'Categories', icon: Icons.category_outlined),
    (title: 'Cart', icon: Icons.shopping_cart_outlined),
    (title: 'Favorites', icon: Icons.favorite_border),
    (title: 'Profile', icon: Icons.person_outline),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(''),
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _options.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.2,
        ),
        itemBuilder: (context, index) {
          final option = _options[index];
          final isProductsOption = index == 0;
          final isInfiniteScrollOption = index == 1;
          final isWeatherOption = index == 2;
          final isCartOption = index == 4;
          return Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap:
                  isProductsOption ||
                      isInfiniteScrollOption ||
                      isWeatherOption ||
                      isCartOption
                  ? () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) {
                            if (isProductsOption) {
                              return const ProductScreen();
                            }
                            if (isInfiniteScrollOption) {
                              return const InfiniteScrollScreen();
                            }
                            if (isWeatherOption) {
                              return const WeatherAppScreen();
                            }
                            return const CartScreen();
                          },
                        ),
                      );
                    }
                  : null,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(option.icon, size: 36),
                  const SizedBox(height: 12),
                  Text(
                    option.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> logout(BuildContext context) async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final authProvider = context.read<AuthProvider>();
    final loggedOut = await authProvider.logout();

    if (loggedOut) {
      navigator.popUntil((route) => route.isFirst);
    } else {
      final error = authProvider.logoutError;
      messenger.showSnackBar(
        SnackBar(content: Text(error ?? 'Could not log out securely.')),
      );
    }
  }
}
