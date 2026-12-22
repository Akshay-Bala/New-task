import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/models/infinite_scroll_product.dart';
import '../data/services/infinite_scroll_product_service.dart';
import 'providers/infinite_scroll_product_provider.dart';

class InfiniteScrollScreen extends StatelessWidget {
  const InfiniteScrollScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) =>
          InfiniteScrollProductProvider(InfiniteScrollProductService())
            ..loadNextPage(),
      child: const _InfiniteScrollContent(),
    );
  }
}

class _InfiniteScrollContent extends StatefulWidget {
  const _InfiniteScrollContent();

  @override
  State<_InfiniteScrollContent> createState() => _InfiniteScrollContentState();
}

class _InfiniteScrollContentState extends State<_InfiniteScrollContent> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_loadMoreWhenNearEnd);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_loadMoreWhenNearEnd)
      ..dispose();
    super.dispose();
  }

  void _loadMoreWhenNearEnd() {
    if (_scrollController.position.extentAfter < 300) {
      context.read<InfiniteScrollProductProvider>().loadNextPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<InfiniteScrollProductProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Infinite Scroll')),
      body: _buildBody(provider),
    );
  }

  Widget _buildBody(InfiniteScrollProductProvider provider) {
    if (provider.products.isEmpty && provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.products.isEmpty && provider.errorMessage != null) {
      return _FirstPageError(
        message: provider.errorMessage!,
        onRetry: provider.retry,
      );
    }

    if (provider.products.isEmpty) {
      return const Center(child: Text('No products found.'));
    }

    return RefreshIndicator(
      onRefresh: provider.refresh,
      child: ListView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(12),
        itemCount: provider.products.length + 1,
        itemBuilder: (context, index) {
          if (index < provider.products.length) {
            return _ProductTile(product: provider.products[index]);
          }

          if (provider.errorMessage != null) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                children: [
                  Text(provider.errorMessage!, textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: provider.retry,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (provider.isLoading) {
            return const Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: CircularProgressIndicator()),
            );
          }

          if (!provider.hasMore) {
            return const Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: Text('You have reached the end.')),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _FirstPageError extends StatelessWidget {
  const _FirstPageError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}

class _ProductTile extends StatelessWidget {
  const _ProductTile({required this.product});

  final InfiniteScrollProduct product;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: SizedBox(
          width: 72,
          height: 72,
          child: Image.network(
            product.thumbnail,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) =>
                const Icon(Icons.image_not_supported_outlined),
          ),
        ),
        title: Text(
          product.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            '${product.category}  •  \$${product.price.toStringAsFixed(2)}\n'
            '${product.description}',
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        isThreeLine: true,
      ),
    );
  }
}
