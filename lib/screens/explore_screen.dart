import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:pos_mobile/helpers/product_card.dart';
import 'package:pos_mobile/models/category.dart';
import 'package:pos_mobile/models/home_product.dart';
import 'package:pos_mobile/models/product.dart';
import 'package:pos_mobile/models/product_response.dart';
import 'package:pos_mobile/services/api_service.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Category> _categories = [];
  List<Product> _products = [];

  int? _selectedCategoryId;

  bool _loading = true;
  String? _error;

  bool get _showProductResults =>
      _searchController.text.trim().isNotEmpty || _selectedCategoryId != null;

  @override
  void initState() {
    super.initState();
    _loadExploreData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadExploreData() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        ApiService.getCategories(),
        ApiService.getProducts(
          search: _searchController.text.trim(),
          categoryId: _selectedCategoryId,
        ),
      ]);

      final categories = results[0] as List<Category>;
      final productResponse = results[1] as ProductResponse;

      if (!mounted) return;

      setState(() {
        _categories = categories;
        _products = productResponse.products;
        _loading = false;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Unable to load products and categories';
      });
      debugPrint('EXPLORE ERROR: $error');
    }
  }

  Future<void> _openCategory(Category category) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryProductsScreen(category: category),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,

        leading: _showProductResults
            ? IconButton(
                onPressed: () {
                  _searchController.clear();

                  setState(() {
                    _selectedCategoryId = null;
                  });

                  _loadExploreData();
                },
                icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black),
              )
            : null,

        title: Text(
          _showProductResults ? 'Products' : 'Find Products',
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadExploreData,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Row(
              children: [
                Expanded(
                  child: CupertinoSearchTextField(
                    controller: _searchController,
                    backgroundColor: const Color.fromRGBO(242, 243, 242, 1),
                    padding: const EdgeInsets.all(16),
                    prefixInsets: const EdgeInsets.only(left: 16),
                    prefixIcon: const Icon(
                      CupertinoIcons.search,
                      size: 22,
                      color: Colors.black,
                    ),
                    placeholder: 'Search products',
                    placeholderStyle: const TextStyle(
                      color: Colors.black54,
                      fontSize: 16,
                    ),
                    style: const TextStyle(color: Colors.black, fontSize: 16),
                    cursorColor: Colors.black,
                    itemColor: Colors.black54,
                    // onChanged: (_) => setState(() {
                    //   // _loadExploreData();
                    // }),
                    onSubmitted: (_) {
                      _loadExploreData();
                    },

                    onSuffixTap: () {
                      _searchController.clear();
                      setState(() {
                        // _selectedCategoryId = null;
                      });
                      _loadExploreData();
                    },
                  ),
                ),

                const SizedBox(width: 8),

                IconButton(
                  tooltip: 'Filter by category',
                  onPressed: _loading || _error != null
                      ? null
                      : _showCategoryFilter,
                  icon: const Icon(Icons.tune_rounded, color: Colors.black),
                ),
              ],
            ),
            const SizedBox(height: 28),
            if (_loading)
              const Padding(
                padding: EdgeInsets.only(top: 80),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              _MessageState(message: _error!, onRetry: _loadExploreData)
            else if (_searchController.text.trim().isNotEmpty ||
                _selectedCategoryId != null)
              _buildProductResults()
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Shop by Category',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildCategoryGrid(),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showCategoryFilter() async {
    final selectedId = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: Colors.white,
      builder: (context) {
        int? pendingCategoryId = _selectedCategoryId;
        return StatefulBuilder(
          builder: (context, setModalState) => SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Filter by category',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  Flexible(
                    child: RadioTheme(
                      data: RadioThemeData(
                        fillColor: WidgetStateProperty.all(Colors.green),
                      ),
                      child: ListView(
                        shrinkWrap: true,
                        children: [
                          RadioListTile<int?>(
                            value: null,
                            groupValue: pendingCategoryId,
                            title: const Text('All categories'),
                            onChanged: (value) =>
                                setModalState(() => pendingCategoryId = value),
                          ),

                          for (final category in _categories)
                            RadioListTile<int?>(
                              value: category.id,
                              groupValue: pendingCategoryId,
                              title: Text(category.title),
                              onChanged: (value) => setModalState(
                                () => pendingCategoryId = value,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                      ),
                      onPressed: () =>
                          Navigator.pop(context, pendingCategoryId ?? -1),
                      child: const Text(
                        'Apply filter',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (selectedId == null || !mounted) return;
    setState(() {
      _selectedCategoryId = selectedId < 0 ? null : selectedId;
    });
    await _loadExploreData();
  }

  Widget _buildProductResults() {
    final selectedCategory = _categories
        .where((category) => category.id == _selectedCategoryId)
        .firstOrNull;

    if (_products.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 80),
        child: Center(child: Text('No products found')),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (selectedCategory != null) ...[
          Text(
            selectedCategory.title,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
        ],
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _products.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.58,
          ),
          itemBuilder: (_, index) {
            final product = _products[index];
            return ProductCard(
              key: ValueKey(product.id),
              product: product,
              width: 170,
            );
          },
        ),
      ],
    );
  }

  Widget _buildCategoryGrid() {
    final categories = _categories;
    if (categories.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 80),
        child: Center(child: Text('No categories found')),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: categories.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        childAspectRatio: 0.9,
      ),
      itemBuilder: (_, index) {
        final category = categories[index];
        return _ExploreCategoryCard(
          key: ValueKey(category.id),
          category: category,
          color: _categoryColors[index % _categoryColors.length],
          borderColor:
              _categoryBorderColors[index % _categoryBorderColors.length],
          // onTap: () => _openCategory(category),
          // IMPORTANT
          onTap: () async {
            setState(() {
              _selectedCategoryId = category.id;
            });
            await _loadExploreData();
          },
        );
      },
    );
  }
}

const _categoryColors = [
  Color(0xFFE8F5E9),
  Color(0xFFFFF3E0),
  Color(0xFFE3F2FD),
  Color(0xFFFCE4EC),
];

const _categoryBorderColors = [
  Color.fromRGBO(83, 177, 117, 0.7),
  Color.fromRGBO(248, 164, 76, 0.7),
  Color.fromRGBO(183, 223, 245, 0.7),
  Color.fromRGBO(247, 165, 147, 0.7),
];

class _ExploreCategoryCard extends StatelessWidget {
  final Category category;
  final Color color;
  final Color borderColor;
  final VoidCallback onTap;

  const _ExploreCategoryCard({
    super.key,
    required this.category,
    required this.color,
    required this.borderColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: borderColor, // border color
          width: 1,
        ),
      ),
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(child: _CategoryImagePreview(image: category.image)),
                const SizedBox(height: 8),
                Text(
                  category.title,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryImagePreview extends StatelessWidget {
  final String image;

  const _CategoryImagePreview({required this.image});

  @override
  Widget build(BuildContext context) {
    if (image.isEmpty) {
      return const Icon(
        Icons.category_outlined,
        size: 72,
        color: Colors.black26,
      );
    }

    final source = ApiService.imageUrl(image);
    // debugPrint('EXPLORE CATEGORY IMAGE URL: $source');

    Widget fallback(
      BuildContext context,
      Object error,
      StackTrace? stackTrace,
    ) {
      return Tooltip(
        message: 'Image failed to load:\n$source',
        child: const Icon(
          Icons.broken_image_outlined,
          size: 72,
          color: Colors.black26,
        ),
      );
    }

    return source.startsWith('http')
        ? Image.network(
            key: ValueKey(source),
            source,
            fit: BoxFit.contain,
            webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
            errorBuilder: fallback,
          )
        : Image.asset(source, fit: BoxFit.contain, errorBuilder: fallback);
  }
}

class CategoryProductsScreen extends StatefulWidget {
  final Category category;

  const CategoryProductsScreen({super.key, required this.category});

  @override
  State<CategoryProductsScreen> createState() => _CategoryProductsScreenState();
}

//category prodoct shop by category
class _CategoryProductsScreenState extends State<CategoryProductsScreen> {
  late Future<ProductResponse> _products;

  @override
  void initState() {
    super.initState();
    _products = ApiService.getProducts(categoryId: widget.category.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(widget.category.title),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: FutureBuilder<ProductResponse>(
        future: _products,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _MessageState(
              message: 'Unable to load products',
              onRetry: () => setState(
                () => _products = ApiService.getProducts(
                  categoryId: widget.category.id,
                ),
              ),
            );
          }
          final products = snapshot.data!.products
              .where((product) => product.isActive)
              .toList();
          if (products.isEmpty) {
            return const Center(child: Text('No products in this category'));
          }
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: products.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.58,
            ),
            itemBuilder: (_, index) => ProductCard(
              key: ValueKey(products[index].id),
              product: products[index],
              width: 170,
            ),
          );
        },
      ),
    );
  }
}

class _MessageState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _MessageState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 80),
      child: Column(
        children: [
          Text(message),
          const SizedBox(height: 12),
          TextButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    );
  }
}
