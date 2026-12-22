import 'package:flutter/material.dart';
import 'package:productcart/core/config/colors.dart';
import 'package:productcart/core/constants/widgets/scaffold_messenger_widget.dart';
import 'package:productcart/features/task_1_products/presentation/product_screen.dart';
import 'package:productcart/features/task_2_infinite_scroll/presentation/infinite_scroll_screen.dart';
import 'package:productcart/features/task_3_debounced_search/presentation/product_search_screen.dart';
import 'package:productcart/features/task_4_weather_app/presentation/weather_app_screen.dart';
import 'package:productcart/features/task_5_authentication/presentation/authentication_page.dart';
import 'package:productcart/features/task_5_authentication/presentation/providers/auth_provider.dart';
import 'package:productcart/features/task_1_products/presentation/providers/product_provider.dart';
import 'package:provider/provider.dart';

class InitialScreen extends StatelessWidget {
  const InitialScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final authProvider = context.watch<AuthProvider>();
    final productProvider = context.watch<ProductProvider>();
    final user = authProvider.user;
    final displayName = user?.fullName.isNotEmpty == true
        ? user!.fullName
        : 'User';

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 1000
                ? 4
                : constraints.maxWidth >= 700
                ? 3
                : 2;

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // SliverPadding(
                //   padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                //   sliver: SliverToBoxAdapter(
                //     child: Center(
                //       child: ConstrainedBox(
                //         constraints: const BoxConstraints(maxWidth: 1120),
                //         child: Row(
                //           children: [
                //             // Expanded(
                //             //   child: Column(
                //             //     crossAxisAlignment: CrossAxisAlignment.start,
                //             //     children: [
                //             //       Text(
                //             //         'Welcome back',
                //             //         style: Theme.of(context)
                //             //             .textTheme
                //             //             .bodyMedium
                //             //             ?.copyWith(
                //             //               color: colorScheme.onSurfaceVariant,
                //             //             ),
                //             //       ),
                //             //       const SizedBox(height: 2),
                //             //       Text(
                //             //         displayName,
                //             //         maxLines: 1,
                //             //         overflow: TextOverflow.ellipsis,
                //             //         style: Theme.of(context)
                //             //             .textTheme
                //             //             .headlineSmall
                //             //             ?.copyWith(fontWeight: FontWeight.w800),
                //             //       ),
                //             //     ],
                //             //   ),
                //             // ),
                //             const SizedBox(width: 12),
                //             IconButton(
                //               tooltip:
                //                   'Cart (${productProvider.cartItemCount} items)',
                //               onPressed: () =>
                //                   _open(context, const CartScreen()),
                //               style: IconButton.styleFrom(
                //                 backgroundColor:
                //                     colorScheme.surfaceContainerHighest,
                //               ),
                //               icon: Badge(
                //                 isLabelVisible:
                //                     productProvider.cartItemCount > 0,
                //                 label: Text('${productProvider.cartItemCount}'),
                //                 child: const Icon(Icons.shopping_cart_outlined),
                //               ),
                //             ),
                //             const SizedBox(width: 8),
                //             CircleAvatar(
                //               radius: 22,
                //               backgroundColor: colorScheme.primaryContainer,
                //               child: Text(
                //                 _initials(displayName),
                //                 style: TextStyle(
                //                   color: colorScheme.onPrimaryContainer,
                //                   fontWeight: FontWeight.w800,
                //                 ),
                //               ),
                //             ),
                //           ],
                //         ),
                //       ),
                //     ),
                //   ),
                // ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  sliver: SliverToBoxAdapter(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1120),
                        child: _HeroCard(
                          onExplore: () =>
                              _open(context, const ProductScreen()),
                        ),
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  sliver: SliverToBoxAdapter(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1120),
                        child: Row(
                          children: [
                            Text(
                              'Explore',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const Spacer(),
                            Text(
                              '${_dashboardItems.length} services',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final item = _dashboardItems[index];
                      return _DashboardCard(
                        item: item,
                        onTap: () => _handleNavigation(context, index),
                      );
                    }, childCount: _dashboardItems.length),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: constraints.maxWidth >= 700
                          ? 1.35
                          : 1.05,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  static const _dashboardItems = [
    (
      title: 'Catalogue',
      subtitle: 'Browse products',
      icon: Icons.grid_view_rounded,
      color: AppColors.purple,
    ),
    (
      title: 'Infinite Scroll',
      subtitle: 'Discover as you scroll',
      icon: Icons.auto_awesome_mosaic_outlined,
      color: AppColors.cyan,
    ),
    (
      title: 'Debounce search',
      subtitle: 'search',
      icon: Icons.search,
      color: AppColors.brown,
    ),
    (
      title: 'Weather',
      subtitle: 'Forecast and live conditions',
      icon: Icons.cloud_rounded,
      color: AppColors.orange,
    ),
    (
      title: 'Account',
      subtitle: 'Sign in to your account',
      icon: Icons.person_outline_rounded,
      color: AppColors.pink,
    ),
  ];

  void _handleNavigation(BuildContext context, int index) {
    switch (index) {
      case 0:
        _open(context, const ProductScreen());
        break;
      case 1:
        _open(context, const InfiniteScrollScreen());
        break;
      case 2:
        _open(context, const ProductSearchScreen());
        break;
      case 3:
        _open(context, const WeatherAppScreen());
        break;
      case 4:
        _showAccountActions(context);
        break;
    }
  }

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  void _showAccountActions(BuildContext context) {
    final authProvider = context.read<AuthProvider>();
    if (!authProvider.isAuthenticated) {
      _open(context, const AuthenticationPage());
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: ListTile(
            leading: const Icon(Icons.logout_rounded),
            title: const Text('Sign out'),
            subtitle: const Text('End this session securely'),
            onTap: () async {
              Navigator.of(sheetContext).pop();
              await logout(context);
            },
          ),
        );
      },
    );
  }

  String _initials(String name) {
    final words = name.trim().split(RegExp(r'\s+'));
    if (words.isEmpty) return 'U';
    if (words.length == 1) return words.first.substring(0, 1).toUpperCase();
    return '${words.first.substring(0, 1)}${words.last.substring(0, 1)}'
        .toUpperCase();
  }

  Future<void> logout(BuildContext context) async {
    final navigator = Navigator.of(context);
    final authProvider = context.read<AuthProvider>();
    final loggedOut = await authProvider.logout();

    if (loggedOut) {
      navigator.popUntil((route) => route.isFirst);
    } else {
      AppSnackBar.show(
        context,
        type: SnackBarType.error,
        title: 'Sign out failed',
        message: authProvider.logoutError ?? 'Could not log out securely.',
      );
    }
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      constraints: const BoxConstraints(minHeight: 180),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.purpleBright, AppColors.purpleDeep],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.purpleBright.withValues(alpha: 0.22),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Shop smarter',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.white.withValues(alpha: 0.82),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Discover products\nbuilt for every day',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: AppColors.white,
                    height: 1.12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: onExplore,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.white,
                    foregroundColor: AppColors.purpleBright,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                  ),
                  child: const Text('Explore catalogue'),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.shopping_bag_rounded,
              color: AppColors.white,
              size: 38,
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardCard extends StatelessWidget {
  const _DashboardCard({required this.item, required this.onTap});

  final ({String title, String subtitle, IconData icon, Color color}) item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Material(
      color: colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: item.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(item.icon, color: item.color, size: 25),
              ),
              const Spacer(),
              Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
