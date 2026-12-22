import 'package:flutter/material.dart';
import 'package:productcart/core/config/colors.dart';
import 'package:productcart/features/task_1_products/data/services/product_service.dart';
import 'package:productcart/features/task_1_products/presentation/providers/product_provider.dart';
import 'package:productcart/features/task_5_authentication/data/services/auth_service.dart';
import 'package:productcart/features/task_5_authentication/presentation/auth_gate.dart';
import 'package:productcart/features/task_5_authentication/data/services/secure_token_storage.dart';
import 'package:productcart/features/task_5_authentication/presentation/providers/auth_provider.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) =>
              AuthProvider(AuthService(), SecureTokenStorage())..initialize(),
        ),
        ChangeNotifierProvider(
          create: (_) => ProductProvider(ProductService())..fetchProducts(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Products',
      theme: ThemeData(
        colorScheme: AppColors.colorScheme,
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}
