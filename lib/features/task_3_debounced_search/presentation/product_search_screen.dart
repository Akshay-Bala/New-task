import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/models/search_product.dart';
import '../data/services/product_search_service.dart';
import 'providers/product_search_provider.dart';

class ProductSearchScreen extends StatelessWidget {
  const ProductSearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ProductSearchProvider(ProductSearchService()),
      child: const _ProductSearchContent(),
    );
  }
}

class _ProductSearchContent extends StatefulWidget {
  const _ProductSearchContent();

  @override
  State<_ProductSearchContent> createState() => _ProductSearchContentState();
}

class _ProductSearchContentState extends State<_ProductSearchContent> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductSearchProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Search Products')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: provider.updateQuery,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search products',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _searchController.clear();
                          provider.updateQuery('');
                        },
                        icon: const Icon(Icons.clear),
                      ),
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(child: _buildResults(provider)),
        ],
      ),
    );
  }

  Widget _buildResults(ProductSearchProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(provider.errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: provider.retry,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (provider.products.isEmpty) {
      if (provider.query.trim().isNotEmpty) {
        return Center(
          child: Text(
            'No results for "${provider.query}". Try a different search.',
            textAlign: TextAlign.center,
          ),
        );
      }

      return _buildRecentSearches(provider);
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      itemCount: provider.products.length,
      itemBuilder: (context, index) {
        return _SearchProductTile(product: provider.products[index]);
      },
    );
  }

  Widget _buildRecentSearches(ProductSearchProvider provider) {
    if (provider.recentSearches.isEmpty) {
      return const Center(child: Text('Enter a product name to search.'));
    }

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent searches',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              TextButton(
                onPressed: provider.clearRecentSearches,
                child: const Text('Clear'),
              ),
            ],
          ),
        ),
        ...provider.recentSearches.map(
          (query) => ListTile(
            leading: const Icon(Icons.history),
            title: Text(query),
            onTap: () => _selectRecentSearch(query),
          ),
        ),
      ],
    );
  }

  void _selectRecentSearch(String query) {
    _searchController.value = TextEditingValue(
      text: query,
      selection: TextSelection.collapsed(offset: query.length),
    );
    context.read<ProductSearchProvider>().updateQuery(query);
  }
}

class _SearchProductTile extends StatelessWidget {
  const _SearchProductTile({required this.product});

  final SearchProduct product;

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